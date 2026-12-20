import SwiftUI
import UniformTypeIdentifiers

enum FuelFitLinks {
    static let physicalActivityCompendium = URL(string: "https://sites.google.com/site/compendiumofphysicalactivities/home")!
    static let privacyPolicyEn = URL(string: "https://www.iubenda.com/privacy-policy/53501884")!
    static let privacyPolicyDe = URL(string: "https://www.iubenda.com/privacy-policy/53922100")!
    static let sourceCode = URL(string: "https://github.com/open-nutrition-tracker/open_nutri_tracker")!
    static let support = URL(string: "mailto:obiorahdave@gmail.com")!
}

struct SettingsCenterView: View {
    @Environment(AppModel.self) private var appModel
    @Environment(AppearanceStore.self) private var appearanceStore
    @Environment(AppLocaleStore.self) private var localeStore
    @State private var exportStatus: ExportImportStatus = .idle
    @State private var exportURL: URL?
    @State private var importStatus: ExportImportStatus = .idle
    @State private var showingImporter = false
    @State private var showingCalculations = false
    @State private var showingDeleteAll = false
    @State private var showingDisclaimer = false
    @State private var diagnosticsEnabled = DiagnosticsService.isEnabled

    var body: some View {
        @Bindable var appearanceStore = appearanceStore
        @Bindable var localeStore = localeStore

        List {
            Section("Appearance") {
                Picker("App theme", selection: $appearanceStore.preference) {
                    ForEach(AppearanceStore.Preference.allCases) { preference in
                        Text(preference.title).tag(preference)
                    }
                }
                Button("Calculation settings", systemImage: "function") {
                    showingCalculations = true
                }
            }

            Section("Region & Units") {
                Picker("Region", selection: $localeStore.selectedRegion) {
                    ForEach(FuelFitRegion.allCases) { region in
                        Text(region.title).tag(region)
                    }
                }
                LabeledContent("Language", value: "English")
                LabeledContent("Currency", value: localeStore.selectedRegion.currencyCode)
                LabeledContent("Body units", value: "\(localeStore.selectedRegion.heightUnitLabel), \(localeStore.selectedRegion.weightUnitLabel)")
                Text(localeStore.selectedRegion.foodSourceHint)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Section("Export / Import") {
                Button("Export data", systemImage: "square.and.arrow.up") {
                    exportData()
                }
                Button("Import data", systemImage: "tray.and.arrow.down") {
                    showingImporter = true
                }
                statusRow(exportStatus)
                statusRow(importStatus)
                if let exportURL {
                    ShareLink(item: exportURL) {
                        Label("Share \(FuelFitExportImportService.exportZipFileName)", systemImage: "doc.zipper")
                    }
                }
            }

            Section("Privacy & Legal") {
                Toggle("Share anonymous diagnostics", isOn: $diagnosticsEnabled)
                    .onChange(of: diagnosticsEnabled) { _, value in
                        DiagnosticsService.isEnabled = value
                        appModel.updatePrivacy(sendAnonymousData: value)
                    }
                Button("Terms and disclaimer", systemImage: "doc.text") {
                    showingDisclaimer = true
                }
                Link("Privacy Policy", destination: FuelFitLinks.privacyPolicyEn)
                Link("Privacy Policy — German", destination: FuelFitLinks.privacyPolicyDe)
                Link("Physical Activity Compendium", destination: FuelFitLinks.physicalActivityCompendium)
                Link("Source Code", destination: FuelFitLinks.sourceCode)
                Link("Support Email", destination: FuelFitLinks.support)
            }

            Section("Diagnostics") {
                DiagnosticsRow(title: "Pending sync events", value: "\(appModel.snapshot.pendingSyncEvents.count)")
                DiagnosticsRow(title: "Local intakes", value: "\(appModel.snapshot.intakes.count)")
                DiagnosticsRow(title: "Activities", value: "\(appModel.snapshot.activities.count)")
                DiagnosticsRow(title: "Tracked days", value: "\(appModel.snapshot.trackedDays.count)")
                DiagnosticsRow(title: "HealthKit", value: appModel.healthState.authorization.rawValue)
                Button("Capture test diagnostic", systemImage: "waveform.path.ecg") {
                    DiagnosticsService.breadcrumb("User captured a test diagnostic from Settings.")
                    exportStatus = .success("Diagnostic breadcrumb captured.")
                }
            }

            Section("Danger Zone") {
                Button("Delete all tracking data", systemImage: "trash", role: .destructive) {
                    showingDeleteAll = true
                }
            }

            Section {
                AppVersionBanner()
                NavigationLink("iOS release gate") {
                    ReleaseGateView()
                }
            }
        }
        .navigationTitle("Settings")
        .sheet(isPresented: $showingCalculations) {
            CalculationSettingsSheet()
        }
        .alert("Delete all tracking data?", isPresented: $showingDeleteAll) {
            Button("Cancel", role: .cancel) { }
            Button("Delete all", role: .destructive) {
                appModel.deleteAllTrackingData()
                FuelFitHaptics.success()
            }
        } message: {
            Text("This removes local meals, activities, tracked days, water, and run sessions. Account data is not deleted.")
        }
        .alert("Disclaimer", isPresented: $showingDisclaimer) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("FuelFit provides nutrition and activity estimates for general wellness. It is not medical advice. Verify food labels and consult a qualified professional for health decisions.")
        }
        .fileImporter(isPresented: $showingImporter, allowedContentTypes: [.zip, .data]) { result in
            importData(result)
        }
    }

    @ViewBuilder private func statusRow(_ status: ExportImportStatus) -> some View {
        switch status {
        case .idle:
            EmptyView()
        case .loading(let message):
            HStack {
                ProgressView()
                Text(message)
            }
        case .success(let message):
            Label(message, systemImage: "checkmark.circle.fill")
                .foregroundStyle(FuelFitTheme.accent)
        case .failure(let message):
            Label(message, systemImage: "exclamationmark.triangle.fill")
                .foregroundStyle(.red)
        }
    }

    private func exportData() {
        exportStatus = .loading("Creating export archive...")
        do {
            exportURL = try FuelFitExportImportService.export(snapshot: appModel.snapshot)
            exportStatus = .success("Export is ready.")
            DiagnosticsService.breadcrumb("Export archive created.")
        } catch {
            exportStatus = .failure(error.localizedDescription)
            DiagnosticsService.capture(error, context: "Export data")
        }
    }

    private func importData(_ result: Result<URL, Error>) {
        importStatus = .loading("Validating archive...")
        do {
            let selectedURL = try result.get()
            let hasAccess = selectedURL.startAccessingSecurityScopedResource()
            defer {
                if hasAccess { selectedURL.stopAccessingSecurityScopedResource() }
            }
            let imported = try FuelFitExportImportService.importArchive(from: selectedURL)
            appModel.replaceImportedData(intakes: imported.intakes, activities: imported.activities, trackedDays: imported.trackedDays)
            importStatus = .success("Import complete.")
            DiagnosticsService.breadcrumb("Import archive completed.")
        } catch {
            importStatus = .failure(error.localizedDescription)
            DiagnosticsService.capture(error, context: "Import data")
        }
    }
}

private struct CalculationSettingsSheet: View {
    @Environment(AppModel.self) private var appModel
    @Environment(\.dismiss) private var dismiss
    @State private var kcalAdjustment: Double
    @State private var carbs: Double
    @State private var protein: Double
    @State private var fat: Double

    init() {
        _kcalAdjustment = State(initialValue: 0)
        _carbs = State(initialValue: 60)
        _protein = State(initialValue: 15)
        _fat = State(initialValue: 25)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("TDEE") {
                    Text("FuelFit uses the Flutter-matched TDEE pipeline: BMR, PAL/activity level, activity calories, then user adjustment.")
                    Slider(value: $kcalAdjustment, in: -1000...1000, step: 10) {
                        Text("Daily kcal adjustment")
                    }
                    Text("Daily kcal adjustment: \(Int(kcalAdjustment)) kcal")
                        .font(.subheadline.monospacedDigit())
                }
                Section("Macro distribution") {
                    macroSlider("Carbs", value: $carbs)
                    macroSlider("Protein", value: $protein)
                    macroSlider("Fat", value: $fat)
                    Text("Total: \(Int((carbs + protein + fat).rounded()))%")
                        .foregroundStyle((carbs + protein + fat).rounded() == 100 ? FuelFitTheme.accent : .red)
                }
                Section {
                    Button("Reset") {
                        kcalAdjustment = 0
                        carbs = 60
                        protein = 15
                        fat = 25
                    }
                }
            }
            .navigationTitle("Calculations")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("OK") {
                        normalizeMacros()
                        appModel.updateCalculationSettings(kcalAdjustment: kcalAdjustment, carbsPct: carbs, proteinPct: protein, fatPct: fat)
                        dismiss()
                    }
                }
            }
            .onAppear {
                kcalAdjustment = appModel.snapshot.config.userKcalAdjustment ?? 0
                carbs = (appModel.snapshot.config.userCarbGoalPct ?? 0.60) * 100
                protein = (appModel.snapshot.config.userProteinGoalPct ?? 0.15) * 100
                fat = (appModel.snapshot.config.userFatGoalPct ?? 0.25) * 100
            }
        }
    }

    private func macroSlider(_ title: String, value: Binding<Double>) -> some View {
        VStack(alignment: .leading) {
            HStack {
                Text(title)
                Spacer()
                Text("\(Int(value.wrappedValue.rounded()))%")
                    .monospacedDigit()
            }
            Slider(value: value, in: 5...90, step: 1)
        }
    }

    private func normalizeMacros() {
        let total = max(1, carbs + protein + fat)
        carbs = (carbs / total * 100).rounded()
        protein = (protein / total * 100).rounded()
        fat = 100 - carbs - protein
        if fat < 5 {
            fat = 5
            carbs = 60
            protein = 35
        }
    }
}

private struct DiagnosticsRow: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title)
            Spacer()
            Text(value)
                .font(.subheadline.monospacedDigit())
                .foregroundStyle(.secondary)
        }
    }
}

private struct AppVersionBanner: View {
    private var version: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
    }

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "leaf.circle.fill")
                .font(.title2)
                .foregroundStyle(FuelFitTheme.accent)
            VStack(alignment: .leading) {
                Text("FuelFit")
                    .font(.headline)
                Text("App version \(version)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 8)
    }
}

struct ReleaseGateView: View {
    private let gates: [(String, String, ReleaseGateStatus)] = [
        ("App Icon", "Flutter AppIcon asset set copied into native Assets.xcassets; verify rendered sizes in Xcode.", .needsXcode),
        ("Launch Screen", "Verify native launch screen on iPhone and iPad.", .needsXcode),
        ("Signing", "Select Apple Team and validate bundle ID com.davidobi.fuelfit.", .needsXcode),
        ("Capabilities", "HealthKit, camera, background location and associated auth callbacks.", .needsXcode),
        ("Liquid Glass", "Run Instruments on iOS 26 and avoid glass on every row.", .needsXcode),
        ("Accessibility", "VoiceOver, Dynamic Type largest size, Reduce Motion, keyboard, safe areas.", .needsXcode),
        ("Regression", "Compare against Flutter Android screens on device.", .needsXcode),
        ("TestFlight", "Archive, upload, beta test, and App Store checks.", .needsXcode)
    ]

    var body: some View {
        List {
            Section("Release gate") {
                ForEach(Array(gates.enumerated()), id: \.offset) { _, gate in
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: gate.2.symbol)
                            .foregroundStyle(gate.2.color)
                            .frame(width: 28)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(gate.0)
                                .font(.headline)
                            Text(gate.1)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .navigationTitle("iOS Release Gate")
    }
}

private enum ReleaseGateStatus {
    case needsXcode
    case needsAsset

    var symbol: String {
        switch self {
        case .needsXcode: return "macwindow"
        case .needsAsset: return "photo"
        }
    }

    var color: Color {
        switch self {
        case .needsXcode: return .orange
        case .needsAsset: return FuelFitTheme.accent
        }
    }
}

private extension AppearanceStore.Preference {
    var title: String {
        switch self {
        case .system: return "System"
        case .light: return "Light"
        case .dark: return "Dark"
        }
    }
}
