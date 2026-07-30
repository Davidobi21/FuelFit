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
            Color.white.ignoresSafeArea()
            VStack(spacing: 0) {
                chrome
                TabView(selection: $page) {
                    ForEach(Array(pages.enumerated()), id: \.element) { index, item in
                        GeometryReader { proxy in
                            ScrollView(showsIndicators: false) {
                                pageContent(item)
                                    .frame(maxWidth: .infinity)
                                    .frame(minHeight: proxy.size.height, alignment: .top)
                            }
                            .scrollBounceBehavior(.basedOnSize)
                        }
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
        .sheet(isPresented: $showSignIn) {
            SignInView(onAuthenticated: saveDraftAndFinish)
                .presentationDetents([.height(430), .large])
                .presentationDragIndicator(.hidden)
        }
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
            if page > 0 { Button(action: { page -= 1 }) { Image(systemName: "arrow.left").frame(width: 44, height: 44).background(Color.black.opacity(0.07), in: Circle()) }.foregroundStyle(.black).accessibilityLabel("Back") }
            else { Color.clear.frame(width: 44, height: 44) }
            Spacer()
            if current == "intro" {
                Button {
                    showLanguage = true
                } label: {
                    HStack(spacing: 8) {
                        Text(regionFlag)
                            .font(.system(size: 18))
                        Text("EN")
                            .font(.system(size: 17, weight: .black))
                    }
                    .foregroundStyle(.black)
                    .padding(.horizontal, 17)
                    .padding(.vertical, 13)
                    .background(Color(red: 0.98, green: 0.97, blue: 1.0), in: Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Select language, English \(localeStore.selectedRegion.title)")
            }
        }
        .padding(.horizontal, 30).padding(.top, 8)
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
        GeometryReader { proxy in
            VStack(spacing: 0) {
                Spacer(minLength: proxy.size.height * 0.30)

                HStack {
                    Spacer()
                    IntroScannerPhoneMock()
                        .frame(width: min(proxy.size.width * 0.54, 230), height: min(proxy.size.height * 0.42, 360))
                        .offset(x: 34)
                }
                .frame(height: proxy.size.height * 0.43)
                .clipped()

                Spacer(minLength: 10)

                Text("Calorie tracking\nmade easy")
                    .font(.system(size: 36, weight: .black))
                    .foregroundStyle(.black)
                    .minimumScaleFactor(0.75)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)

                Spacer(minLength: 28)

                Button {
                    page += 1
                } label: {
                    Text("Get Started")
                        .font(.system(size: 19, weight: .black))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 74)
                        .background(Color.black, in: Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Get Started")

                Button {
                    showSignIn = true
                } label: {
                    (
                        Text("Already have an account? ")
                            .fontWeight(.semibold)
                        + Text("Sign In")
                            .fontWeight(.black)
                    )
                    .font(.system(size: 17))
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity, minHeight: 60)
                }
                .buttonStyle(.plain)

                Spacer(minLength: 18)
            }
            .padding(.horizontal, 30)
        }
    }

    private var regionFlag: String {
        switch localeStore.selectedRegion {
        case .unitedStates: return "🇺🇸"
        case .unitedKingdom: return "🇬🇧"
        case .nigeria: return "🇳🇬"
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
                                title: "\(flag(for: region)) \(region.title)",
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

    private func flag(for region: FuelFitRegion) -> String {
        switch region {
        case .unitedStates: return "🇺🇸"
        case .unitedKingdom: return "🇬🇧"
        case .nigeria: return "🇳🇬"
        }
    }
    private var birthdayPage: some View { standard("When were you born?") { DatePicker("", selection: $birthday, in: ...Date.now, displayedComponents: .date).datePickerStyle(.wheel).labelsHidden().frame(height:230) } }
    private var bodyPage: some View { standard("Height & weight") { VStack(spacing: 18) { unitToggle; HStack(alignment: .top, spacing: 14) { VStack { Text("Height").font(.headline); if metric { wheel("Height in centimetres", values: Array(100...249), selection: $centimeters, suffix: "cm") } else { HStack(spacing: 0) { wheel("Feet", values: Array(1...8), selection: $feet, suffix: "ft"); wheel("Inches", values: Array(0...11), selection: $inches, suffix: "in") } } }.frame(maxWidth: .infinity); VStack { Text("Weight").font(.headline); wheel("Weight", values: metric ? Array(30...179) : Array(50...399), selection: metric ? $kilograms : $pounds, suffix: metric ? "kg" : "lb") }.frame(maxWidth: .infinity) } } } }
    private var unitToggle: some View { HStack(spacing: 0) { unitToggleButton("Imperial", selected: !metric) { metric = false }; unitToggleButton("Metric", selected: metric) { metric = true } }.padding(4).background(.primary, in: Capsule()) }
    private func unitToggleButton(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View { Button(title, action: action).font(.subheadline.weight(.semibold)).foregroundStyle(selected ? Color.primary : .white.opacity(0.62)).padding(.horizontal, 26).padding(.vertical, 9).background(selected ? Color.white : .clear, in: Capsule()) }
    private func wheel(_ title:String, values:[Int], selection:Binding<Int>, suffix:String) -> some View { VStack { Text(title).font(.subheadline.weight(.semibold)); Picker(title,selection:selection) { ForEach(values,id:\.self) { Text("\($0) \(suffix)").tag($0) } }.pickerStyle(.wheel).frame(height:165).clipped() } }
    private var targetPage: some View { standard("What is your\ndesired weight?") { VStack(spacing: 18) { unitToggle; Text(goal == "Gain weight" ? "Gain weight" : "Lose weight").font(.headline); Picker("Desired weight", selection: $targetWeight) { ForEach(metric ? Array(30...179) : Array(50...399), id: \.self) { Text("\($0) \(metric ? "kg" : "lb")") } }.pickerStyle(.wheel).frame(height: 190).clipped() } } }
    private var pacePage: some View { standard(goal == "Gain weight" ? "How fast do you want\nto gain weight?" : "How fast do you want\nto lose weight?") { VStack(spacing: 16) { Text(goal == "Gain weight" ? "Weight gain speed per week" : "Weight loss speed per week").foregroundStyle(.secondary); Text(String(format: "%.1f", paceRate) + " \(metric ? "kg" : "lbs")").font(.system(size: 34, weight: .black)); HStack { paceMarker("tortoise", "Slow"); Spacer(); paceMarker("hare", "Recommended"); Spacer(); paceMarker("bolt.fill", "Fast") }; Slider(value: $paceRate, in: 0.5...2.0, step: 0.1).tint(.primary).onChange(of: paceRate) { _, value in pace = value <= 0.5 ? "Slow" : value >= 1.5 ? "Fast" : "Recommended" }; paceExplanation } } }
    private func paceMarker(_ icon: String, _ title: String) -> some View { VStack(spacing: 6) { Image(systemName: icon).font(.title2); Text(title).font(.caption.weight(.semibold)) } }
    private var monthsToGoal: Int { max(1, Int(Double(targetWeight) / paceRate / 4 + 0.999)) }
    private var paceExplanation: some View { PaceExplanationView(monthsToGoal: monthsToGoal, calories: calories) }
    private var loadingPage: some View { VStack(alignment: .leading, spacing: 18) { Spacer().frame(height: 24); Text("\(loadingProgress)%").font(.system(size: 54, weight: .black)).frame(maxWidth: .infinity); Text("We're setting\neverything up for you").font(.system(size: 26, weight: .bold)).multilineTextAlignment(.center).frame(maxWidth: .infinity); ProgressView(value: Double(loadingProgress), total: 100).tint(FuelFitTheme.accent); Text("Finalizing results...").font(.headline).frame(maxWidth: .infinity); Spacer().frame(height: 12); Text("Daily recommendation for").font(.headline); ForEach(Array(["Calories", "Carbs", "Protein", "Fats", "Health Score"].enumerated()), id: \.offset) { index, title in HStack { Text("• \(title)"); Spacer(); if loadingProgress >= (index + 1) * 20 { Image(systemName: "checkmark.circle.fill").foregroundStyle(FuelFitTheme.accent) } } .font(.body) }; Spacer() }.padding(22) }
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
                .font(.system(size: 32, weight: .black))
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
    private var savePage: some View { VStack(alignment: .leading, spacing: 14) { HStack { Spacer(); Button("Skip") { saveDraftAndFinish() }.fontWeight(.semibold).foregroundStyle(.primary) }.padding(.top, 12); Spacer().frame(height: 16); Text("Save your progress").font(.system(size: 36, weight: .black)).fixedSize(horizontal: false, vertical: true); Spacer(); saveButton("Sign up with Email", symbol: "envelope.fill", tint: FuelFitTheme.accent) { saveDraftThenPresentSignIn() }; saveButton("Sign in with Apple", symbol: "apple.logo", tint: .primary) { persistDraft(); Task { await authStore.signInWithOAuth(provider: .apple) } }; Button { persistDraft(); Task { await authStore.signInWithOAuth(provider: .google) } } label: { Label("Sign in with Google", systemImage: "globe").frame(maxWidth: .infinity, minHeight: 52) }.buttonStyle(.bordered).tint(.primary).clipShape(Capsule()); Spacer().frame(height: 28) }.padding(.horizontal, 24) }
    private func saveButton(_ title: String, symbol: String, tint: Color, action: @escaping () -> Void) -> some View { Button(action: action) { Label(title, systemImage: symbol).frame(maxWidth: .infinity, minHeight: 56) }.buttonStyle(.borderedProminent).tint(tint).clipShape(Capsule()) }
    private var goalStatement: String { if goal == "Maintain" { return "Maintain your current weight" }; let action = goal == "Gain weight" ? "Gain" : "Lose"; return "\(action) \(targetWeight) \(metric ? "kg" : "lbs") at a \(pace?.lowercased() ?? "steady") pace" }
    private func macroCircle(_ macro: Macro) -> some View { Button { editingMacro = macro } label: { VStack(spacing: 10) { ZStack { Circle().stroke(.primary.opacity(0.12), lineWidth: 9); Circle().trim(from: 0, to: macro.progress).stroke(macro == .calories ? FuelFitTheme.accent : .primary, style: StrokeStyle(lineWidth: 9, lineCap: .round)).rotationEffect(.degrees(-90)); Text(macroValue(macro)).font(.headline.bold()).monospacedDigit() }.frame(width: 104, height: 104); Label(macro.title, systemImage: "pencil.circle").font(.subheadline.weight(.semibold)) }.frame(maxWidth: .infinity) }.buttonStyle(.plain).accessibilityLabel("Edit \(macro.title), current value \(macroValue(macro))") }
    private func macroEditor(_ macro: Macro) -> some View { NavigationStack { Form { TextField(macro.title, value: macroBinding(macro), format: .number).keyboardType(.numberPad) } .navigationTitle("Edit \(macro.title)").toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { editingMacro = nil } } } } }
    private func macroBinding(_ macro: Macro) -> Binding<Int> { switch macro { case .calories: return $calories; case .carbs: return $carbs; case .protein: return $protein; case .fats: return $fats } }
    private func macroValue(_ macro: Macro) -> String { switch macro { case .calories: return "\(calories)"; case .carbs: return "\(carbs)g"; case .protein: return "\(protein)g"; case .fats: return "\(fats)g" } }
    private func standard<Content:View>(_ title:String,@ViewBuilder content:()->Content)->some View { VStack(alignment:.leading,spacing:13) { Spacer().frame(height:18); Text(title).font(.system(size:34,weight:.black)).fixedSize(horizontal:false,vertical:true); Text("This will be used to calibrate your custom plan.").font(.subheadline).foregroundStyle(.secondary); Spacer().frame(height:10); content(); Spacer(minLength: 18) }.padding(.horizontal,22) }
    private func centerPage(_ title:String,subtitle:String,symbol:String)->some View { VStack(spacing:18) { Spacer(minLength: 20); Image(systemName:symbol).font(.system(size:58)).foregroundStyle(FuelFitTheme.accent); Text(title).font(.system(size:32,weight:.black)).multilineTextAlignment(.center); Text(subtitle).font(.subheadline).multilineTextAlignment(.center).foregroundStyle(.secondary); Spacer(minLength: 20) }.padding(22) }
    private func centerPage(_ title:String,subtitle:String,imageName:String)->some View { VStack(spacing:18) { Spacer(minLength: 20); Image(imageName).resizable().scaledToFit().frame(maxWidth: 205).accessibilityHidden(true); Text(title).font(.system(size:32,weight:.black)).multilineTextAlignment(.center); Text(subtitle).font(.subheadline).multilineTextAlignment(.center).foregroundStyle(.secondary); Spacer(minLength: 20) }.padding(22) }
    private func choicePage(_ title: String, _ subtitle: String, choices: [String], selection: Binding<String?>) -> some View {
        standard(title) {
            VStack(spacing: 16) {
                ForEach(choices, id: \.self) { value in
                    Button {
                        selection.wrappedValue = value
                    } label: {
                        Text(value)
                            .font(.body.weight(.semibold))
                            .frame(maxWidth: .infinity, minHeight: 56)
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
    private func detailedChoices(_ title:String,choices:[(String,String,String)],selection:Binding<String?>)->some View { standard(title) { VStack(spacing:12) { ForEach(choices,id:\.0) { value in Button { selection.wrappedValue=value.0 } label: { HStack(spacing:16) { Image(systemName:value.2).font(.title3); VStack(alignment:.leading) { Text(value.0).font(.headline.bold()); Text(value.1).font(.subheadline) }; Spacer() }.padding(16).foregroundStyle(selection.wrappedValue == value.0 ? .white : .primary).background(selection.wrappedValue == value.0 ? Color.primary : .clear,in:RoundedRectangle(cornerRadius:16)).overlay(RoundedRectangle(cornerRadius:16).stroke(.primary,lineWidth:2)) } } } } }
    private var footer: some View { HStack(spacing:8) { if current != "intro" && current != "save" && current != "loading" { HStack(spacing:6) { ForEach(pages.indices,id:\.self) { index in Capsule().fill(index == page ? FuelFitTheme.accent : .primary.opacity(0.16)).frame(width:index == page ? 22:10,height:10) } }.frame(maxWidth:.infinity); Button("Continue") { page += 1 }.disabled(!valid).buttonStyle(.borderedProminent).tint(.primary).clipShape(Capsule()) } }.padding(20) }
    private var valid:Bool { switch current { case "gender": gender != nil; case "workouts": workouts != nil; case "activity": activity != nil; case "goal": goal != nil; case "pace": pace != nil; default:true } }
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

private struct IntroScannerPhoneMock: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 36, style: .continuous)
                .fill(Color.black)
                .overlay(
                    RoundedRectangle(cornerRadius: 36, style: .continuous)
                        .stroke(Color.black.opacity(0.75), lineWidth: 10)
                )
                .shadow(color: .black.opacity(0.22), radius: 18, x: -8, y: 10)

            VStack(spacing: 0) {
                HStack {
                    Text("2:10")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(.white)
                    Spacer()
                    Capsule()
                        .fill(Color.black)
                        .frame(width: 70, height: 18)
                        .overlay(alignment: .leading) {
                            Circle()
                                .fill(Color.red.opacity(0.85))
                                .frame(width: 7, height: 7)
                                .padding(.leading, 12)
                        }
                    Spacer()
                    Image(systemName: "battery.100")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(.white)
                }
                .padding(.horizontal, 18)
                .padding(.top, 13)
                .frame(height: 42)
                .background(Color.white.opacity(0.92))

                HStack {
                    Circle()
                        .fill(Color.white.opacity(0.20))
                        .frame(width: 34, height: 34)
                        .overlay(Image(systemName: "xmark").font(.system(size: 14, weight: .bold)).foregroundStyle(.white))
                    Spacer()
                    Circle()
                        .fill(Color.white.opacity(0.20))
                        .frame(width: 34, height: 34)
                        .overlay(Text("?").font(.system(size: 16, weight: .bold)).foregroundStyle(.white))
                }
                .padding(.horizontal, 14)
                .padding(.top, 14)

                Spacer()

                ScannerCorners()
                    .stroke(Color.white.opacity(0.84), style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round))
                    .frame(width: 150, height: 210)

                Spacer()
            }
            .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
        }
        .rotationEffect(.degrees(2))
        .accessibilityLabel("Food scanner preview")
    }
}

private struct ScannerCorners: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let length = min(rect.width, rect.height) * 0.18

        path.move(to: CGPoint(x: rect.minX, y: rect.minY + length))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX + length, y: rect.minY))

        path.move(to: CGPoint(x: rect.maxX - length, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + length))

        path.move(to: CGPoint(x: rect.maxX, y: rect.maxY - length))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX - length, y: rect.maxY))

        path.move(to: CGPoint(x: rect.minX + length, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY - length))

        return path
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
