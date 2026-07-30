import Foundation
import SwiftUI

/// Visual native rebuild of Flutter's locked IntroductionScreen flow.
struct FlutterMatchedOnboardingView: View {
    @Environment(AppModel.self) private var appModel
    @Environment(AuthenticationStore.self) private var authStore
    @Environment(AppLocaleStore.self) private var localeStore
    @State private var page = 0
    @State private var gender: String?
    @State private var acceptsDataCollection = false
    @State private var language = "English"
    @State private var birthday = Date(timeIntervalSince1970: 946684800)
    @State private var metric = false
    @State private var feet = 5; @State private var inches = 6; @State private var pounds = 120
    @State private var centimeters = 170; @State private var kilograms = 60
    @State private var workouts: String?; @State private var activity: String?; @State private var goal: String?
    @State private var targetWeight = 120; @State private var pace: String? = "Recommended"
    @State private var paceRate = 1.0
    @State private var showLanguage = false; @State private var showSignIn = false
    @State private var loadingProgress = 0
    @State private var calories = 1_950; @State private var carbs = 195; @State private var protein = 146; @State private var fats = 65
    @State private var editingMacro: Macro?

    private var pages: [String] { goal == "Maintain" ? ["intro","gender","birthday","body","workouts","activity","goal","generate","loading","overview","save"] : ["intro","gender","birthday","body","workouts","activity","goal","target","pace","generate","loading","overview","save"] }
    private var current: String { pages[page] }

    var body: some View {
        ZStack {
            FuelFitTheme.flutterCanvas.ignoresSafeArea()
            VStack(spacing: 0) {
                chrome
                TabView(selection: $page) {
                    ForEach(Array(pages.enumerated()), id: \.element) { index, item in
                        pageContent(item)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .tag(index)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .tabViewStyle(.page(indexDisplayMode: .never))
                .scrollDisabled(true)
                footer
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .sheet(isPresented: $showLanguage) { languageSheet }
        .sheet(isPresented: $showSignIn) { SignInView(onAuthenticated: saveDraftAndFinish) }
        .sheet(item: $editingMacro) { macro in macroEditor(macro) }
        .onChange(of: authStore.state) { _, state in
            if current == "save", case .signedIn = state { saveDraftAndFinish() }
        }
        .task(id: current) {
            guard current == "loading" else { return }
            loadingProgress = 0
            for value in 0...100 {
                guard !Task.isCancelled, current == "loading" else { return }
                loadingProgress = value
                try? await Task.sleep(for: .milliseconds(50))
            }
            guard !Task.isCancelled, current == "loading", page < pages.count - 1 else { return }
            withAnimation { page += 1 }
        }
    }

    private var chrome: some View {
        HStack {
            if page > 0 { Button(action: { page -= 1 }) { Image(systemName: "arrow.left").frame(width: 44, height: 44).background(.primary.opacity(0.08), in: Circle()) }.foregroundStyle(.primary).accessibilityLabel("Back") }
            else { Color.clear.frame(width: 44, height: 44) }
            Spacer()
            if current == "intro" { Button(languageCode) { showLanguage = true }.font(.subheadline.weight(.semibold)).padding(.horizontal, 12).padding(.vertical, 7).background(.primary.opacity(0.08), in: Capsule()) }
        }
        .padding(.horizontal, 20).padding(.top, 8)
    }

    @ViewBuilder private func pageContent(_ item: String) -> some View {
        switch item {
        case "intro": intro
        case "gender": choicePage("Choose your Gender", "This will be used to calibrate your custom plan.", choices: ["Male", "Female", "Other"], selection: $gender)
        case "birthday": birthdayPage
        case "body": bodyPage
        case "workouts": detailedChoices("How many workouts\ndo you do per week?", choices: [("0–2","Workouts now and then","circle"),("3–5","A few workouts per week","ellipsis"),("6+","Dedicated athlete","square.grid.2x2")], selection: $workouts)
        case "activity": detailedChoices("How active are you?", choices: [("Sedentary","Little or no exercise","chair"),("Low active","Light exercise or walking","figure.walk"),("Active","Regular movement","figure.run"),("Very active","Intense daily activity","figure.strengthtraining.traditional")], selection: $activity)
        case "goal": choicePage("What is your goal?", "This will be used to calibrate your custom plan.", choices: ["Lose weight", "Maintain", "Gain weight"], selection: $goal)
        case "target": targetPage
        case "pace": pacePage
        case "generate": centerPage("Let’s generate your plan", subtitle: "We’ll calculate your daily calories and macro goals.", imageName: "GeneratePlan")
        case "loading": loadingPage
        case "overview": overview
        default: savePage
        }
    }

    private var intro: some View {
        VStack(spacing: 26) {
            Spacer(minLength: 24)

            Image("BrandLogo")
                .resizable()
                .scaledToFit()
                .frame(width: 260, height: 260)
                .accessibilityLabel("FuelFit logo")

            Text("Build a healthier\nyou.")
                .font(.system(size: 48, weight: .black, design: .rounded))
                .minimumScaleFactor(0.72)
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)

            Button("Get Started") { page += 1 }
                .font(.title3.weight(.semibold))
                .frame(maxWidth: .infinity, minHeight: 56)
                .buttonStyle(.borderedProminent)
                .tint(.primary)
                .clipShape(Capsule())

            Button("Already have an account? Sign In") { showSignIn = true }
                .font(.body.weight(.semibold))
                .foregroundStyle(.primary)

            Spacer(minLength: 24)
        }
        .padding(.horizontal, 32)
        .padding(.vertical, 18)
    }
    private var birthdayPage: some View { standard("When were you born?") { DatePicker("", selection: $birthday, in: ...Date.now, displayedComponents: .date).datePickerStyle(.wheel).labelsHidden().frame(height:250) } }
    private var bodyPage: some View { standard("Height & weight") { VStack(spacing: 24) { unitToggle; HStack(alignment: .top, spacing: 24) { VStack { Text("Height").font(.headline); if metric { wheel("Height in centimetres", values: Array(100...249), selection: $centimeters, suffix: "cm") } else { HStack(spacing: 0) { wheel("Feet", values: Array(1...8), selection: $feet, suffix: "ft"); wheel("Inches", values: Array(0...11), selection: $inches, suffix: "in") } } }.frame(maxWidth: .infinity); VStack { Text("Weight").font(.headline); wheel("Weight", values: metric ? Array(30...179) : Array(50...399), selection: metric ? $kilograms : $pounds, suffix: metric ? "kg" : "lb") }.frame(maxWidth: .infinity) } } } }
    private var unitToggle: some View { HStack(spacing: 0) { unitToggleButton("Imperial", selected: !metric) { metric = false }; unitToggleButton("Metric", selected: metric) { metric = true } }.padding(4).background(.primary, in: Capsule()) }
    private func unitToggleButton(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View { Button(title, action: action).font(.subheadline.weight(.semibold)).foregroundStyle(selected ? Color.primary : .white.opacity(0.62)).padding(.horizontal, 26).padding(.vertical, 9).background(selected ? Color.white : .clear, in: Capsule()) }
    private func wheel(_ title:String, values:[Int], selection:Binding<Int>, suffix:String) -> some View { VStack { Text(title).font(.headline); Picker(title,selection:selection) { ForEach(values,id:\.self) { Text("\($0) \(suffix)").tag($0) } }.pickerStyle(.wheel).frame(height:190).clipped() } }
    private var targetPage: some View { standard("What is your\ndesired weight?") { VStack(spacing: 24) { unitToggle; Text(goal == "Gain weight" ? "Gain weight" : "Lose weight").font(.headline); Picker("Desired weight", selection: $targetWeight) { ForEach(metric ? Array(30...179) : Array(50...399), id: \.self) { Text("\($0) \(metric ? "kg" : "lb")") } }.pickerStyle(.wheel).frame(height: 220).clipped() } } }
    private var pacePage: some View { standard(goal == "Gain weight" ? "How fast do you want\nto gain weight?" : "How fast do you want\nto lose weight?") { VStack(spacing: 20) { Text(goal == "Gain weight" ? "Weight gain speed per week" : "Weight loss speed per week").foregroundStyle(.secondary); Text(String(format: "%.1f", paceRate) + " \(metric ? "kg" : "lbs")").font(.system(size: 44, weight: .black)); HStack { paceMarker("tortoise", "Slow"); Spacer(); paceMarker("hare", "Recommended"); Spacer(); paceMarker("bolt.fill", "Fast") }; Slider(value: $paceRate, in: 0.5...2.0, step: 0.1).tint(.primary).onChange(of: paceRate) { _, value in pace = value <= 0.5 ? "Slow" : value >= 1.5 ? "Fast" : "Recommended" }; paceExplanation } } }
    private func paceMarker(_ icon: String, _ title: String) -> some View { VStack(spacing: 6) { Image(systemName: icon).font(.title2); Text(title).font(.caption.weight(.semibold)) } }
    private var monthsToGoal: Int { max(1, Int(Double(targetWeight) / paceRate / 4 + 0.999)) }
    private var paceExplanation: some View { PaceExplanationView(monthsToGoal: monthsToGoal, calories: calories) }
    private var loadingPage: some View { VStack(alignment: .leading, spacing: 24) { Spacer().frame(height: 56); Text("\(loadingProgress)%").font(.system(size: 72, weight: .black)).frame(maxWidth: .infinity); Text("We're setting\neverything up for you").font(.system(size: 32, weight: .bold)).multilineTextAlignment(.center).frame(maxWidth: .infinity); ProgressView(value: Double(loadingProgress), total: 100).tint(FuelFitTheme.accent); Text("Finalizing results...").font(.headline).frame(maxWidth: .infinity); Spacer().frame(height: 24); Text("Daily recommendation for").font(.title3.bold()); ForEach(Array(["Calories", "Carbs", "Protein", "Fats", "Health Score"].enumerated()), id: \.offset) { index, title in HStack { Text("• \(title)"); Spacer(); if loadingProgress >= (index + 1) * 20 { Image(systemName: "checkmark.circle.fill").foregroundStyle(FuelFitTheme.accent) } } .font(.body) }; Spacer() }.padding(24) }
    private var overview: some View {
        ScrollView {
            VStack(spacing: 24) {
                overviewHeader
                dailyRecommendationHeader
                macroGrid
            }
            .padding(24)
        }
    }

    private var overviewHeader: some View {
        VStack(spacing: 24) {
            Image(systemName: "checkmark")
                .font(.system(size: 32, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 64, height: 64)
                .background(.primary, in: Circle())

            Text("Congratulations\nyour custom plan\nis ready!")
                .font(.system(size: 42, weight: .black))
                .multilineTextAlignment(.center)

            Text(goalStatement)
                .font(.title3.bold())
        }
    }

    private var dailyRecommendationHeader: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text("Daily recommendation")
                .font(.title2.bold())
            Text("You can edit this anytime")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var macroGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 24) {
            macroCircle(.calories)
            macroCircle(.carbs)
            macroCircle(.protein)
            macroCircle(.fats)
        }
    }
    private var savePage: some View { VStack(alignment: .leading, spacing: 16) { HStack { Spacer(); Button("Skip") { saveDraftAndFinish() }.fontWeight(.semibold).foregroundStyle(.primary) }.padding(.top, 12); Spacer().frame(height: 28); Text("Save your progress").font(.system(size: 48, weight: .black)).fixedSize(horizontal: false, vertical: true); Spacer(); saveButton("Sign up with Email", symbol: "envelope.fill", tint: FuelFitTheme.accent) { saveDraftThenPresentSignIn() }; saveButton("Sign in with Apple", symbol: "apple.logo", tint: .primary) { persistDraft(); Task { await authStore.signInWithOAuth(provider: .apple) } }; Button { persistDraft(); Task { await authStore.signInWithOAuth(provider: .google) } } label: { Label("Sign in with Google", systemImage: "globe").frame(maxWidth: .infinity, minHeight: 56) }.buttonStyle(.bordered).tint(.primary).clipShape(Capsule()); Spacer().frame(height: 36) }.padding(.horizontal, 24) }
    private func saveButton(_ title: String, symbol: String, tint: Color, action: @escaping () -> Void) -> some View { Button(action: action) { Label(title, systemImage: symbol).frame(maxWidth: .infinity, minHeight: 56) }.buttonStyle(.borderedProminent).tint(tint).clipShape(Capsule()) }
    private var goalStatement: String { if goal == "Maintain" { return "Maintain your current weight" }; let action = goal == "Gain weight" ? "Gain" : "Lose"; return "\(action) \(targetWeight) \(metric ? "kg" : "lbs") at a \(pace?.lowercased() ?? "steady") pace" }
    private func macroCircle(_ macro: Macro) -> some View { Button { editingMacro = macro } label: { VStack(spacing: 12) { ZStack { Circle().stroke(.primary.opacity(0.12), lineWidth: 10); Circle().trim(from: 0, to: macro.progress).stroke(macro == .calories ? FuelFitTheme.accent : .primary, style: StrokeStyle(lineWidth: 10, lineCap: .round)).rotationEffect(.degrees(-90)); Text(macroValue(macro)).font(.title3.bold()).monospacedDigit() }.frame(width: 120, height: 120); Label(macro.title, systemImage: "pencil.circle").font(.subheadline.weight(.semibold)) }.frame(maxWidth: .infinity) }.buttonStyle(.plain).accessibilityLabel("Edit \(macro.title), current value \(macroValue(macro))") }
    private func macroEditor(_ macro: Macro) -> some View { NavigationStack { Form { TextField(macro.title, value: macroBinding(macro), format: .number).keyboardType(.numberPad) } .navigationTitle("Edit \(macro.title)").toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { editingMacro = nil } } } } }
    private func macroBinding(_ macro: Macro) -> Binding<Int> { switch macro { case .calories: return $calories; case .carbs: return $carbs; case .protein: return $protein; case .fats: return $fats } }
    private func macroValue(_ macro: Macro) -> String { switch macro { case .calories: return "\(calories)"; case .carbs: return "\(carbs)g"; case .protein: return "\(protein)g"; case .fats: return "\(fats)g" } }
    private func standard<Content:View>(_ title:String,@ViewBuilder content:()->Content)->some View { VStack(alignment:.leading,spacing:16) { Spacer().frame(height:45); Text(title).font(.system(size:48,weight:.black)).fixedSize(horizontal:false,vertical:true); Text("This will be used to calibrate your custom plan.").foregroundStyle(.secondary); Spacer().frame(height:20); content(); Spacer() }.padding(.horizontal,24) }
    private func centerPage(_ title:String,subtitle:String,symbol:String)->some View { VStack(spacing:22) { Spacer(); Image(systemName:symbol).font(.system(size:74)).foregroundStyle(FuelFitTheme.accent); Text(title).font(.system(size:42,weight:.black)).multilineTextAlignment(.center); Text(subtitle).multilineTextAlignment(.center).foregroundStyle(.secondary); Spacer() }.padding(24) }
    private func centerPage(_ title:String,subtitle:String,imageName:String)->some View { VStack(spacing:22) { Spacer(); Image(imageName).resizable().scaledToFit().frame(maxWidth: 230).accessibilityHidden(true); Text(title).font(.system(size:42,weight:.black)).multilineTextAlignment(.center); Text(subtitle).multilineTextAlignment(.center).foregroundStyle(.secondary); Spacer() }.padding(24) }
    private func choicePage(_ title: String, _ subtitle: String, choices: [String], selection: Binding<String?>) -> some View {
        standard(title) {
            VStack(spacing: 16) {
                ForEach(choices, id: \.self) { value in
                    Button {
                        selection.wrappedValue = value
                    } label: {
                        Text(value)
                            .font(.body.weight(.semibold))
                            .frame(maxWidth: .infinity, minHeight: 64)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(selection.wrappedValue == value ? .white : .primary)
                    .background(selection.wrappedValue == value ? Color.primary : .clear, in: RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(.primary, lineWidth: 2))
                    .accessibilityAddTraits(selection.wrappedValue == value ? .isSelected : [])
                }
            }
        }
    }
    private func detailedChoices(_ title:String,choices:[(String,String,String)],selection:Binding<String?>)->some View { standard(title) { VStack(spacing:16) { ForEach(choices,id:\.0) { value in Button { selection.wrappedValue=value.0 } label: { HStack(spacing:20) { Image(systemName:value.2).font(.title2); VStack(alignment:.leading) { Text(value.0).font(.title2.bold()); Text(value.1).font(.subheadline) }; Spacer() }.padding(20).foregroundStyle(selection.wrappedValue == value.0 ? .white : .primary).background(selection.wrappedValue == value.0 ? Color.primary : .clear,in:RoundedRectangle(cornerRadius:16)).overlay(RoundedRectangle(cornerRadius:16).stroke(.primary,lineWidth:2)) } } } } }
    private var footer: some View { HStack(spacing:8) { if current != "intro" && current != "save" && current != "loading" { HStack(spacing:6) { ForEach(pages.indices,id:\.self) { index in Capsule().fill(index == page ? FuelFitTheme.accent : .primary.opacity(0.16)).frame(width:index == page ? 22:10,height:10) } }.frame(maxWidth:.infinity); Button("Continue") { page += 1 }.disabled(!valid).buttonStyle(.borderedProminent).tint(.primary).clipShape(Capsule()) } }.padding(20) }
    private var valid:Bool { switch current { case "gender": gender != nil; case "workouts": workouts != nil; case "activity": activity != nil; case "goal": goal != nil; case "pace": pace != nil; default:true } }
    private var languageCode: String {
        switch localeStore.selectedRegion {
        case .unitedStates: return "US"
        case .unitedKingdom: return "UK"
        case .nigeria: return "NG"
        }
    }
    private var languageSheet: some View {
        @Bindable var localeStore = localeStore

        return NavigationStack {
            List {
                Section("English region") {
                    ForEach(FuelFitRegion.allCases) { region in
                        Button {
                            localeStore.selectedRegion = region
                            language = "English"
                            metric = !region.usesImperialBodyDefaults
                            showLanguage = false
                        } label: {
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
            }
            .navigationTitle("Select Region")
        }
    }

    private func saveDraftAndFinish() {
        persistDraft()
        appModel.completeOnboarding()
    }

    private func persistDraft() {
        guard let gender, let workouts, let activity, let goal else { return }
        let heightCm = metric ? Double(centimeters) : (Double(feet) + Double(inches) / 12) * 30.48
        let weightKg = metric ? Double(kilograms) : Double(pounds) * 0.45359237
        appModel.saveOnboardingDraft(OnboardingDraft(
            gender: gender,
            birthday: birthday,
            usesMetric: metric,
            heightCentimetres: heightCm,
            weightKilograms: weightKg,
            workouts: workouts,
            activity: activity,
            goal: goal,
            targetWeight: goal == "Maintain" ? nil : targetWeight,
            pace: goal == "Maintain" ? nil : pace,
            acceptsDataCollection: acceptsDataCollection
        ))
    }

    private func saveDraftThenPresentSignIn() {
        persistDraft()
        showSignIn = true
    }
}

private struct PaceExplanationView: View {
    let monthsToGoal: Int
    let calories: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("You will reach your goal in \(monthsToGoal) months")
                .font(.headline)
            Text("This is a balanced pace, designed to be motivating and sustainable.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text("Daily calorie goal: \(calories) cal")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 16))
    }
}

private enum Macro: String, Identifiable {
    case calories, carbs, protein, fats

    var id: String { rawValue }
    var title: String { rawValue.capitalized }
    var progress: Double { switch self { case .calories: 0.75; case .carbs: 0.65; case .protein: 0.55; case .fats: 0.60 } }
}
