import PhotosUI
import SwiftUI
import UIKit
import UserNotifications

struct AccountView: View {
    @Environment(AuthenticationStore.self) private var authStore
    @Environment(AppearanceStore.self) private var appearanceStore
    @Environment(AppLocaleStore.self) private var localeStore
    @State private var profile = ProfileStore()
    @State private var showDeleteAccount = false
    @State private var showSignOut = false

    var body: some View {
        @Bindable var appearanceStore = appearanceStore

        NavigationStack {
            FuelFitFlutterScreen {
                Text("Profile")
                    .font(.system(size: 31, weight: .heavy))
                    .foregroundStyle(.primary)
                    .accessibilityAddTraits(.isHeader)
                profileHeader
                summaryStrip
                profileSection("Account") {
                    profileRow("Settings", symbol: "gearshape") { SettingsCenterView() }
                    profileRow("Friends", symbol: "person.2") { FriendsView() }
                    profileRow("Personal Details", symbol: "person.text.rectangle") { PersonalDetailsView(profile: profile) }
                    profileRow("Preferences", symbol: "slider.horizontal.3") { PreferencesView(appearance: $appearanceStore.preference) }
                    profileRow("Region & Language", symbol: "globe") { RegionLanguageView() }
                }
                profileSection("Goals & Tracking") {
                    profileRow("Edit Nutrition Goals", symbol: "target") { NutritionGoalsView(profile: profile) }
                    profileRow("Tracking Reminders", symbol: "bell") { TrackingRemindersView() }
                    profileRow("Weight History", symbol: "chart.line.uptrend.xyaxis") { WeightHistoryView(profile: profile) }
                    profileRow("BMI Overview", symbol: "figure.stand") { BMIOverviewView(profile: profile) }
                }
                profileSection("Reports") {
                    profileRow("Export PDF Summary Report", symbol: "doc.richtext") { PDFExportView(profile: profile) }
                }
                profileSection("Support & Legal") {
                    Link(destination: URL(string: "mailto:obiorahdave@gmail.com")!) { menuRowLabel("Support Email", symbol: "envelope") }
                    profileRow("Terms and Conditions", symbol: "doc.text") { LegalView(title: "Terms and Conditions") }
                    profileRow("Privacy Policy", symbol: "hand.raised") { LegalView(title: "Privacy Policy") }
                }
                accountActions
            }
            .toolbar(.hidden, for: .navigationBar)
            .alert("Sign out of FuelFit?", isPresented: $showSignOut) {
                Button("Cancel", role: .cancel) { }
                Button("Sign out", role: .destructive) { Task { await authStore.signOut() } }
            } message: {
                Text("Your saved data will remain available when you sign in again.")
            }
            .alert("Delete account?", isPresented: $showDeleteAccount) {
                Button("Cancel", role: .cancel) { }
                Button("Delete account", role: .destructive) {
                    Task {
                        await authStore.deleteAccount()
                        if authStore.errorMessage == nil {
                            profile.clearLocalData()
                        }
                    }
                }
            } message: {
                Text("This permanently deletes your FuelFit account using the secure Supabase server endpoint.")
            }
        }
    }

    private var profileHeader: some View {
        NavigationLink { PersonalDetailsView(profile: profile) } label: {
            FuelFitGlassCard {
                HStack(spacing: 16) {
                    avatar
                    VStack(alignment: .leading, spacing: 5) {
                        Text(profile.displayName)
                            .font(.headline.weight(.bold))
                            .foregroundStyle(.primary)
                        Text(profile.username.isEmpty ? "Add your name and username" : "@\(profile.username)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(profile.goal == "Not set" ? "Finish profile setup" : profile.goal)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(FuelFitTheme.accent)
                        Text(localeStore.selectedRegion.title)
                            .font(.caption2.weight(.medium))
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.tertiary)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Open profile setup")
    }

    private var summaryStrip: some View {
        HStack(spacing: 10) {
            metricTile("Weight", value: profile.currentWeightKilograms.map(localizedWeight) ?? "--")
            metricTile("Calories", value: "\(profile.nutritionGoals.calories)")
            metricTile("Entries", value: "\(profile.nutritionEntries.count)")
        }
    }

    private func metricTile(_ title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            Text(value)
                .font(.headline.monospacedDigit())
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity, minHeight: 58, alignment: .leading)
        .padding(12)
        .background(FuelFitTheme.surface, in: FuelFitTheme.compactShape)
        .overlay { FuelFitTheme.compactShape.stroke(FuelFitTheme.flutterDivider, lineWidth: 1) }
    }

    private func profileSection<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 4)
            FuelFitGlassCard(padding: 12) {
                VStack(spacing: 0) {
                    content()
                }
            }
        }
    }

    private func profileRow<Destination: View>(_ title: String, symbol: String, @ViewBuilder destination: () -> Destination) -> some View {
        NavigationLink(destination: destination) {
            menuRowLabel(title, symbol: symbol)
        }
        .buttonStyle(.plain)
        .frame(minHeight: 44)
    }

    private func menuRowLabel(_ title: String, symbol: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.primary)
                .frame(width: 30, height: 30)
                .background(.primary.opacity(0.08), in: Circle())
            Text(title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.primary)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .contentShape(Rectangle())
    }

    private var accountActions: some View {
        VStack(spacing: 10) {
            Button("Sign out", systemImage: "rectangle.portrait.and.arrow.right") { showSignOut = true }
                .buttonStyle(FuelFitPrimaryPillButtonStyle(isProminent: false))
                .frame(maxWidth: .infinity, minHeight: 48)
                .disabled(authStore.isWorking)
            Button("Delete Account", systemImage: "person.crop.circle.badge.minus", role: .destructive) { showDeleteAccount = true }
                .buttonStyle(.bordered)
                .frame(maxWidth: .infinity, minHeight: 48)
        }
    }

    @ViewBuilder private var avatar: some View {
        if let data = profile.avatarData, let image = UIImage(data: data) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 60, height: 60)
                .clipShape(Circle())
                .accessibilityHidden(true)
        } else {
            Text(profile.displayName.prefix(2).uppercased())
                .font(.headline)
                .foregroundStyle(.white)
                .frame(width: 60, height: 60)
                .background(FuelFitTheme.accent, in: Circle())
                .accessibilityHidden(true)
        }
    }

    private func localizedWeight(_ kilograms: Double) -> String {
        if localeStore.selectedRegion.usesImperialBodyDefaults {
            let pounds = kilograms * 2.2046226218
            return "\(pounds.formatted(.number.precision(.fractionLength(1)).locale(localeStore.locale))) lb"
        }
        return "\(kilograms.formatted(.number.precision(.fractionLength(1)).locale(localeStore.locale))) kg"
    }
}

private struct PersonalDetailsView: View {
    @Bindable var profile: ProfileStore
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var cropImage: CropCandidate?

    var body: some View {
        Form {
            Section("Profile photo") {
                HStack(spacing: 16) {
                    avatarPreview
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        Label("Choose and crop photo", systemImage: "photo")
                    }
                    .onChange(of: selectedPhoto) { _, item in
                        Task {
                            guard let data = try? await item?.loadTransferable(type: Data.self), let image = UIImage(data: data) else { return }
                            cropImage = CropCandidate(image: image)
                        }
                    }
                }
            }
            Section("Identity") {
                TextField("First name", text: $profile.firstName)
                    .textContentType(.givenName)
                TextField("Last name", text: $profile.lastName)
                    .textContentType(.familyName)
                TextField("Username", text: $profile.username)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }
            Section("Body & plan") {
                Picker("Gender", selection: $profile.gender) {
                    ForEach(["Not set", "Male", "Female", "Other"], id: \.self) { Text($0) }
                }
                Picker("Goal", selection: $profile.goal) {
                    ForEach(["Not set", "Lose weight", "Maintain", "Gain weight"], id: \.self) { Text($0) }
                }
                TextField("Height", text: $profile.height)
                    .keyboardType(.decimalPad)
                TextField("Weight", text: $profile.weight)
                    .keyboardType(.decimalPad)
                Picker("Activity level", selection: $profile.activityLevel) {
                    ForEach(["Not set", "Sedentary", "Low active", "Active", "Very active"], id: \.self) { Text($0) }
                }
            }
        }
        .navigationTitle("Personal Details")
        .sheet(item: $cropImage) { candidate in
            AvatarCropView(image: candidate.image) { data in
                profile.avatarData = data
                profile.save()
                cropImage = nil
            }
        }
        .onDisappear { profile.save() }
    }

    @ViewBuilder private var avatarPreview: some View {
        if let data = profile.avatarData, let image = UIImage(data: data) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 68, height: 68)
                .clipShape(Circle())
        } else {
            Image(systemName: "person.crop.circle.fill")
                .font(.system(size: 68))
                .foregroundStyle(.secondary)
        }
    }
}

private struct CropCandidate: Identifiable {
    let id = UUID()
    let image: UIImage
}

private struct AvatarCropView: View {
    let image: UIImage
    let onUse: (Data) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Spacer()
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 260, height: 260)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(.white.opacity(0.9), lineWidth: 2))
                    .shadow(radius: 18, y: 8)
                    .accessibilityLabel("Selected profile photo crop preview")
                Text("FuelFit will crop this to a centered square for your circular profile photo.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                Spacer()
                Button("Use Cropped Photo", systemImage: "checkmark") {
                    guard let data = image.centerSquareJPEGData() else { return }
                    onUse(data)
                }
                .buttonStyle(.borderedProminent)
                .tint(.primary)
                .controlSize(.large)
                .clipShape(Capsule())
            }
            .padding(24)
            .navigationTitle("Crop Photo")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

private struct NutritionGoalsView: View {
    @Bindable var profile: ProfileStore
    @State private var draft = NutritionGoals()
    @State private var showingAddEntry = false

    var body: some View {
        Form {
            Section("Daily goals") {
                Stepper("Calories: \(draft.calories)", value: $draft.calories, in: 1000...6000, step: 50)
                Stepper("Protein: \(draft.proteinGrams)g", value: $draft.proteinGrams, in: 40...350, step: 5)
                Stepper("Carbs: \(draft.carbsGrams)g", value: $draft.carbsGrams, in: 40...600, step: 5)
                Stepper("Fat: \(draft.fatGrams)g", value: $draft.fatGrams, in: 20...220, step: 5)
            }
            Section("Nutrition records") {
                if profile.nutritionEntries.isEmpty {
                    ContentUnavailableView("No nutrition records", systemImage: "fork.knife", description: Text("Add a food-summary record to include it in progress and PDF exports."))
                } else {
                    ForEach(profile.nutritionEntries) { entry in
                        NutritionEntryRow(entry: entry)
                    }
                    .onDelete { profile.removeNutritionEntries(at: $0) }
                }
                Button("Add nutrition record", systemImage: "plus") { showingAddEntry = true }
            }
        }
        .navigationTitle("Nutrition Goals")
        .onAppear { draft = profile.nutritionGoals }
        .onDisappear {
            profile.nutritionGoals = draft
            profile.save()
        }
        .sheet(isPresented: $showingAddEntry) { AddNutritionEntryView(profile: profile) }
    }
}

private struct NutritionEntryRow: View {
    let entry: NutritionEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text(entry.date, format: .dateTime.month().day().year())
                    .font(.headline)
                Spacer()
                Text("\(entry.calories) kcal")
                    .font(.subheadline.weight(.semibold))
                    .monospacedDigit()
            }
            Text("P \(entry.proteinGrams)g  C \(entry.carbsGrams)g  F \(entry.fatGrams)g")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            if !entry.note.isEmpty {
                Text(entry.note)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

private struct AddNutritionEntryView: View {
    @Bindable var profile: ProfileStore
    @Environment(\.dismiss) private var dismiss
    @State private var date = Date.now
    @State private var calories = 500
    @State private var protein = 30
    @State private var carbs = 45
    @State private var fat = 16
    @State private var note = ""

    var body: some View {
        NavigationStack {
            Form {
                DatePicker("Date", selection: $date, displayedComponents: .date)
                Stepper("Calories: \(calories)", value: $calories, in: 0...6000, step: 25)
                Stepper("Protein: \(protein)g", value: $protein, in: 0...350, step: 5)
                Stepper("Carbs: \(carbs)g", value: $carbs, in: 0...600, step: 5)
                Stepper("Fat: \(fat)g", value: $fat, in: 0...220, step: 5)
                TextField("Note", text: $note, axis: .vertical)
            }
            .navigationTitle("Add Nutrition")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        profile.addNutritionEntry(calories: calories, protein: protein, carbs: carbs, fat: fat, date: date, note: note)
                        dismiss()
                    }
                }
            }
        }
    }
}

private struct WeightHistoryView: View {
    @Bindable var profile: ProfileStore
    @State private var showingAddWeight = false

    var body: some View {
        List {
            Section {
                if let current = profile.currentWeightKilograms {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("\(current.formatted(.number.precision(.fractionLength(1)))) kg")
                            .font(.system(size: 44, weight: .bold, design: .rounded))
                            .monospacedDigit()
                        Text("Current recorded weight")
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 8)
                }
            }
            Section("History") {
                if profile.weightEntries.isEmpty {
                    ContentUnavailableView("No weight history", systemImage: "scalemass", description: Text("Add a weight entry to start tracking your trend."))
                } else {
                    ForEach(profile.weightEntries) { entry in
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(entry.date, format: .dateTime.month().day().year())
                                    .font(.headline)
                                if !entry.note.isEmpty {
                                    Text(entry.note)
                                        .font(.footnote)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            Spacer()
                            Text("\(entry.kilograms.formatted(.number.precision(.fractionLength(1)))) kg")
                                .font(.headline.monospacedDigit())
                        }
                    }
                    .onDelete { profile.removeWeightEntries(at: $0) }
                }
            }
        }
        .navigationTitle("Weight History")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Add", systemImage: "plus") { showingAddWeight = true }
            }
        }
        .sheet(isPresented: $showingAddWeight) { AddWeightEntryView(profile: profile) }
    }
}

private struct AddWeightEntryView: View {
    @Bindable var profile: ProfileStore
    @Environment(\.dismiss) private var dismiss
    @State private var kilograms = 75.0
    @State private var date = Date.now
    @State private var note = ""

    var body: some View {
        NavigationStack {
            Form {
                DatePicker("Date", selection: $date, displayedComponents: .date)
                Stepper("Weight: \(kilograms.formatted(.number.precision(.fractionLength(1)))) kg", value: $kilograms, in: 30...300, step: 0.1)
                TextField("Note", text: $note, axis: .vertical)
            }
            .navigationTitle("Add Weight")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        profile.addWeightEntry(kilograms: kilograms, date: date, note: note)
                        dismiss()
                    }
                }
            }
        }
    }
}

private struct PreferencesView: View {
    @Binding var appearance: AppearanceStore.Preference
    @AppStorage("badgeCelebrations") private var badgeCelebrations = true
    @AppStorage("liveActivity") private var liveActivity = false
    @AppStorage("addBurnedCalories") private var addBurnedCalories = true
    @AppStorage("rolloverCalories") private var rolloverCalories = false
    @AppStorage("autoAdjustMacros") private var autoAdjustMacros = true

    var body: some View {
        Form {
            Section("Appearance") {
                Picker("Appearance", selection: $appearance) {
                    Text("System").tag(AppearanceStore.Preference.system)
                    Text("Light").tag(AppearanceStore.Preference.light)
                    Text("Dark").tag(AppearanceStore.Preference.dark)
                }
            }
            Section("Settings") {
                Toggle("Badge celebrations", isOn: $badgeCelebrations)
                Toggle("Live activity", isOn: $liveActivity)
                Toggle("Add burned calories", isOn: $addBurnedCalories)
                Toggle("Rollover calories", isOn: $rolloverCalories)
                Toggle("Auto adjust macros", isOn: $autoAdjustMacros)
            }
        }
        .navigationTitle("Preferences")
    }
}

private struct TrackingRemindersView: View {
    @AppStorage("reminderEnabled") private var enabled = false
    @AppStorage("reminderTime") private var time = Date.now
    @State private var notificationStatus = "Not checked"

    var body: some View {
        Form {
            Section {
                Toggle("Daily tracking reminder", isOn: $enabled)
                    .onChange(of: enabled) { _, value in
                        Task { await updateReminder(enabled: value) }
                    }
                LabeledContent("Notification access", value: notificationStatus)
            }
            if enabled {
                Section("Time") {
                    DatePicker("Reminder time", selection: $time, displayedComponents: .hourAndMinute)
                        .onChange(of: time) { _, _ in
                            Task { await scheduleReminder() }
                        }
                    Text("FuelFit will ask iOS for notification permission before scheduling reminders.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle("Tracking Reminders")
        .task { await refreshAuthorizationStatus() }
    }

    private func updateReminder(enabled: Bool) async {
        if enabled {
            let granted = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
            await refreshAuthorizationStatus()
            if granted == true {
                await scheduleReminder()
            } else {
                self.enabled = false
            }
        } else {
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["dailyTrackingReminder"])
            await refreshAuthorizationStatus()
        }
    }

    private func scheduleReminder() async {
        let content = UNMutableNotificationContent()
        content.title = "Log your FuelFit day"
        content.body = "Add your meals, water, and workouts to keep your streak going."
        content.sound = .default

        let components = Calendar.current.dateComponents([.hour, .minute], from: time)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(identifier: "dailyTrackingReminder", content: content, trigger: trigger)
        try? await UNUserNotificationCenter.current().add(request)
    }

    private func refreshAuthorizationStatus() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            notificationStatus = "Allowed"
        case .denied:
            notificationStatus = "Denied"
        case .notDetermined:
            notificationStatus = "Not requested"
        @unknown default:
            notificationStatus = "Unknown"
        }
    }
}

private struct RegionLanguageView: View {
    @Environment(AppLocaleStore.self) private var localeStore

    var body: some View {
        @Bindable var localeStore = localeStore

        List {
            Section {
                ForEach(FuelFitRegion.allCases) { region in
                    Button { localeStore.selectedRegion = region } label: {
                        FuelFitCardRow(
                            title: region.title,
                            subtitle: region.subtitle,
                            symbol: "globe.europe.africa",
                            isSelected: localeStore.selectedRegion == region
                        )
                    }
                    .buttonStyle(.plain)
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                }
            }
            Section("Regional defaults") {
                LabeledContent("Language", value: "English")
                LabeledContent("Locale", value: localeStore.selectedRegion.localeIdentifier)
                LabeledContent("Currency", value: localeStore.selectedRegion.currencyCode)
                LabeledContent("Body units", value: "\(localeStore.selectedRegion.heightUnitLabel), \(localeStore.selectedRegion.weightUnitLabel)")
                Text(localeStore.selectedRegion.foodSourceHint)
                    .foregroundStyle(.secondary)
            }
            Section("Food examples") {
                ForEach(localeStore.selectedRegion.regionalExamples, id: \.self) { food in
                    Label(food, systemImage: "fork.knife")
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Region & Language")
    }
}

private struct BMIOverviewView: View {
    let profile: ProfileStore

    private var bmi: Double? {
        let height = Double(profile.height.filter { $0.isNumber || $0 == "." }) ?? 0
        let weight = profile.currentWeightKilograms ?? 0
        guard height > 0, weight > 0 else { return nil }
        let metres = height > 3 ? height / 100 : height
        return weight / (metres * metres)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                if let bmi {
                    FuelFitGlassCard {
                        VStack(spacing: 16) {
                            Text(String(format: "%.1f", bmi))
                                .font(.system(size: 64, weight: .bold))
                                .monospacedDigit()
                            Text(bmi < 18.5 ? "Below the usual range" : bmi < 25 ? "Within the usual range" : bmi < 30 ? "Above the usual range" : "High range")
                                .font(.title3.bold())
                            Text("BMI is a screening measure, not medical advice. Use it as one signal alongside how you feel, your goals, and professional guidance.")
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                    }
                } else {
                    ContentUnavailableView("BMI overview", systemImage: "figure.stand", description: Text("Enter height in cm and weight in kg in Personal Details to calculate BMI."))
                }
            }
            .padding(16)
        }
        .background(FuelFitTheme.flutterCanvas)
        .navigationTitle("BMI")
    }
}

private struct LegalView: View {
    let title: String

    var body: some View {
        ContentUnavailableView(title, systemImage: "doc.text", description: Text("The final legal content will be supplied before release."))
            .navigationTitle(title)
    }
}

private extension UIImage {
    func centerSquareJPEGData() -> Data? {
        let side = min(size.width, size.height)
        let origin = CGPoint(x: (size.width - side) / 2, y: (size.height - side) / 2)
        let cropRect = CGRect(origin: origin, size: CGSize(width: side, height: side))
        guard let cgImage = cgImage?.cropping(to: cropRect) else { return jpegData(compressionQuality: 0.88) }
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 512, height: 512))
        let image = renderer.image { _ in
            UIImage(cgImage: cgImage, scale: scale, orientation: imageOrientation)
                .draw(in: CGRect(x: 0, y: 0, width: 512, height: 512))
        }
        return image.jpegData(compressionQuality: 0.88)
    }
}
