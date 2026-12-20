import SwiftUI
import Observation

/// Native counterpart to the Flutter onboarding sequence. It preserves the
/// same required profile inputs and goal branches; persistence to Supabase is
/// added once the profile repository is migrated.
struct OnboardingView: View {
    @Environment(AppModel.self) private var appModel
    @State private var draft = OnboardingViewModel()
    @State private var page = 0

    private var steps: [OnboardingStep] {
        var value: [OnboardingStep] = [.welcome, .gender, .birthday, .body, .workouts, .activity, .goal]
        if draft.goal != .maintain { value += [.targetWeight, .pace] }
        value += [.plan, .save]
        return value
    }

    private var step: OnboardingStep { steps[page] }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                progressHeader
                TabView(selection: $page) {
                    ForEach(Array(steps.enumerated()), id: \.element) { index, step in
                        content(for: step)
                            .tag(index)
                            .padding(.horizontal, 20)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.snappy, value: page)

                footer
            }
            .background(FuelFitTheme.flutterCanvas)
            .toolbar(.hidden, for: .navigationBar)
        }
        .interactiveDismissDisabled()
    }

    private var progressHeader: some View {
        HStack(spacing: 14) {
            if page > 0 {
                Button("Back", systemImage: "chevron.left") { page -= 1 }
                    .labelStyle(.iconOnly)
                    .frame(width: 44, height: 44)
                    .buttonStyle(.glass)
                    .accessibilityLabel("Go back")
            } else {
                Color.clear.frame(width: 44, height: 44)
            }
            ProgressView(value: Double(page + 1), total: Double(steps.count))
                .tint(FuelFitTheme.accent)
                .accessibilityLabel("Step \(page + 1) of \(steps.count)")
            Text("\(page + 1) of \(steps.count)")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .monospacedDigit()
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
    }

    @ViewBuilder
    private func content(for step: OnboardingStep) -> some View {
        switch step {
        case .welcome:
            OnboardingPage(title: "Your health, made personal", subtitle: "Build a plan around your body, your routine, and your goals.") {
                Image(systemName: "figure.strengthtraining.traditional")
                    .font(.system(size: 72, weight: .medium))
                    .foregroundStyle(FuelFitTheme.accent)
                    .frame(maxHeight: .infinity)
                Toggle("I agree to store my progress on this device", isOn: $draft.acceptsDataCollection)
                    .tint(FuelFitTheme.accent)
            }
        case .gender:
            OnboardingPage(title: "How do you identify?", subtitle: "This helps us estimate your starting calorie target.") {
                ChoiceGrid(selection: $draft.gender, choices: Gender.allCases)
            }
        case .birthday:
            OnboardingPage(title: "When were you born?", subtitle: "Your age helps refine the plan.") {
                DatePicker("Birthday", selection: $draft.birthday, in: ...Date.now, displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .tint(FuelFitTheme.accent)
                    .labelsHidden()
                    .frame(maxWidth: .infinity)
            }
        case .body:
            OnboardingPage(title: "Your starting point", subtitle: "Use your current height and weight. You can change these later.") {
                VStack(spacing: 16) {
                    MeasurementField(title: "Height", value: $draft.height, unit: "cm")
                    MeasurementField(title: "Current weight", value: $draft.weight, unit: "kg")
                }
            }
        case .workouts:
            OnboardingPage(title: "How often do you work out?", subtitle: "Choose what is typical, not your best week.") {
                ChoiceList(selection: $draft.workoutFrequency, choices: WorkoutFrequency.allCases)
            }
        case .activity:
            OnboardingPage(title: "How active is your day?", subtitle: "This includes activity outside workouts.") {
                ChoiceList(selection: $draft.activityLevel, choices: ActivityLevel.allCases)
            }
        case .goal:
            OnboardingPage(title: "What is your goal?", subtitle: "Your plan will adapt as your progress changes.") {
                ChoiceGrid(selection: $draft.goal, choices: Goal.allCases)
            }
        case .targetWeight:
            OnboardingPage(title: "Choose a target weight", subtitle: "A realistic target makes your plan easier to sustain.") {
                MeasurementField(title: "Target weight", value: $draft.targetWeight, unit: "kg")
            }
        case .pace:
            OnboardingPage(title: "Choose your pace", subtitle: "A gradual pace is generally easier to keep up.") {
                ChoiceGrid(selection: $draft.pace, choices: GoalPace.allCases)
            }
        case .plan:
            OnboardingPage(title: "Your starting plan", subtitle: "This is an estimate and can be adjusted at any time.") {
                PlanOverview(draft: draft)
            }
        case .save:
            OnboardingPage(title: "Save your progress", subtitle: "Your plan is ready. Create an account later to sync it across devices.") {
                VStack(alignment: .leading, spacing: 16) {
                    Label("Your plan is saved on this iPhone", systemImage: "checkmark.circle.fill")
                        .foregroundStyle(FuelFitTheme.accent)
                    Text("Apple Sign In and Google Sign In will be added here during the authentication parity phase.")
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private var footer: some View {
        Button(step == .save ? "Start using FuelFit" : "Continue") {
            if step == .save {
                appModel.completeOnboarding()
            } else if page < steps.count - 1 {
                page += 1
            }
        }
        .frame(maxWidth: .infinity, minHeight: 52)
        .buttonStyle(.glassProminent)
        .tint(FuelFitTheme.accent)
        .disabled(!draft.isValid(for: step))
        .padding(20)
    }
}

private enum OnboardingStep: Hashable { case welcome, gender, birthday, body, workouts, activity, goal, targetWeight, pace, plan, save }

@Observable
private final class OnboardingViewModel {
    var acceptsDataCollection = false
    var gender: Gender?
    var birthday = Calendar.current.date(byAdding: .year, value: -28, to: .now) ?? .now
    var height = ""
    var weight = ""
    var workoutFrequency: WorkoutFrequency?
    var activityLevel: ActivityLevel?
    var goal: Goal?
    var targetWeight = ""
    var pace: GoalPace?

    func isValid(for step: OnboardingStep) -> Bool {
        switch step {
        case .welcome: acceptsDataCollection
        case .gender: gender != nil
        case .body: Double(height) != nil && Double(weight) != nil
        case .workouts: workoutFrequency != nil
        case .activity: activityLevel != nil
        case .goal: goal != nil
        case .targetWeight: Double(targetWeight) != nil
        case .pace: pace != nil
        default: true
        }
    }

    var calorieGoal: Int {
        let bodyWeight = Double(weight) ?? 70
        let bodyHeight = Double(height) ?? 170
        let age = max(18, Calendar.current.dateComponents([.year], from: birthday, to: .now).year ?? 28)
        let base = 10 * bodyWeight + 6.25 * bodyHeight - 5 * Double(age) + (gender == .male ? 5 : -161)
        let activity = activityLevel?.multiplier ?? 1.2
        let adjustment = goal == .lose ? -350 : goal == .gain ? 250 : 0
        return max(1_200, Int((base * activity) + Double(adjustment)))
    }
}

private enum Gender: String, CaseIterable, Identifiable, ChoiceOption { case female = "Female", male = "Male", nonBinary = "Non-binary"; var id: String { rawValue }; var title: String { rawValue }; var symbol: String { "person" } }
private enum WorkoutFrequency: String, CaseIterable, Identifiable, ChoiceOption { case none = "Rarely", oneToTwo = "1–2 days", threeToFour = "3–4 days", fivePlus = "5+ days"; var id: String { rawValue }; var title: String { rawValue }; var symbol: String { "figure.run" } }
private enum ActivityLevel: String, CaseIterable, Identifiable, ChoiceOption { case low = "Mostly sitting", light = "Lightly active", moderate = "Moderately active", high = "Very active"; var id: String { rawValue }; var title: String { rawValue }; var symbol: String { "figure.walk" }; var multiplier: Double { switch self { case .low: return 1.2; case .light: return 1.375; case .moderate: return 1.55; case .high: return 1.725 } } }
private enum Goal: String, CaseIterable, Identifiable, ChoiceOption { case lose = "Lose weight", maintain = "Maintain", gain = "Gain weight"; var id: String { rawValue }; var title: String { rawValue }; var symbol: String { "target" } }
private enum GoalPace: String, CaseIterable, Identifiable, ChoiceOption { case gentle = "Gentle", steady = "Steady", focused = "Focused"; var id: String { rawValue }; var title: String { rawValue }; var symbol: String { "gauge.with.dots.needle.50percent" } }

private protocol ChoiceOption: Hashable, Identifiable { var title: String { get }; var symbol: String { get } }

private struct OnboardingPage<Content: View>: View {
    let title: String
    let subtitle: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Spacer(minLength: 26)
            Text(title).font(.largeTitle.bold()).fixedSize(horizontal: false, vertical: true)
            Text(subtitle).font(.body).foregroundStyle(.secondary)
            content
            Spacer(minLength: 12)
        }
    }
}

private struct MeasurementField: View {
    let title: String
    @Binding var value: String
    let unit: String

    var body: some View {
        HStack {
            Text(title).font(.headline)
            Spacer()
            TextField("0", text: $value)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: 90)
                .textFieldStyle(.roundedBorder)
                .accessibilityLabel(title)
            Text(unit).foregroundStyle(.secondary)
        }
        .padding(16)
        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

private struct ChoiceList<Option: ChoiceOption>: View {
    @Binding var selection: Option?
    let choices: [Option]

    var body: some View {
        VStack(spacing: 10) { ForEach(choices) { ChoiceRow(option: $0, selection: $selection) } }
    }
}

private struct ChoiceGrid<Option: ChoiceOption>: View {
    @Binding var selection: Option?
    let choices: [Option]

    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            ForEach(choices) { ChoiceRow(option: $0, selection: $selection) }
        }
    }
}

private struct ChoiceRow<Option: ChoiceOption>: View {
    let option: Option
    @Binding var selection: Option?

    var body: some View {
        Button {
            selection = option
        } label: {
            HStack(spacing: 12) {
                Image(systemName: option.symbol).frame(width: 24)
                Text(option.title).frame(maxWidth: .infinity, alignment: .leading)
                if selection == option { Image(systemName: "checkmark.circle.fill") }
            }
            .font(.body.weight(.semibold))
            .padding(16)
            .frame(minHeight: 58)
        }
        .buttonStyle(.glass)
        .tint(selection == option ? FuelFitTheme.accent : .primary)
        .accessibilityAddTraits(selection == option ? .isSelected : [])
    }
}

private struct PlanOverview: View {
    let draft: OnboardingViewModel

    var body: some View {
        VStack(spacing: 12) {
            Metric(label: "Daily calories", value: "\(draft.calorieGoal.formatted()) kcal")
            Metric(label: "Protein", value: "\(Int(Double(draft.calorieGoal) * 0.30 / 4)) g")
            Metric(label: "Carbs", value: "\(Int(Double(draft.calorieGoal) * 0.40 / 4)) g")
            Metric(label: "Fat", value: "\(Int(Double(draft.calorieGoal) * 0.30 / 9)) g")
        }
    }
}

private struct Metric: View {
    let label: String
    let value: String

    var body: some View {
        HStack { Text(label); Spacer(); Text(value).fontWeight(.bold).monospacedDigit() }
            .padding(16)
            .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}
