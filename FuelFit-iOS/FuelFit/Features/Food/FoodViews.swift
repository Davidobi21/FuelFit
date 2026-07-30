import SwiftUI

struct AddMealView: View {
    @Environment(AppModel.self) private var appModel
    @Environment(AppLocaleStore.self) private var localeStore
    @Environment(\.dismiss) private var dismiss
    let mealType: IntakeType
    let day: Date

    @State private var searchText = ""
    @State private var selectedSegment: FoodSearchSegment
    @State private var showingAddFood = false
    @State private var showingCreateMeal = false
    @State private var showingScanner = false
    @State private var searchResults: [FoodSearchResult] = []
    @State private var isSearching = false

    init(mealType: IntakeType, day: Date, initialSegment: FoodSearchSegment = .all) {
        self.mealType = mealType
        self.day = day
        _selectedSegment = State(initialValue: initialSegment)
    }

    var body: some View {
        @Bindable var appModel = appModel

        VStack(spacing: 0) {
            VStack(spacing: 14) {
                FuelFitSectionHeader(
                    title: "\(mealType.displayTitle) food",
                    subtitle: "\(localeStore.formattedDate(day)) · \(localeStore.selectedRegion.foodSourceHint)"
                )
                .frame(maxWidth: .infinity, alignment: .leading)
                searchBar
                Picker("Food source", selection: $selectedSegment) {
                    ForEach(FoodSearchSegment.allCases) { segment in
                        Text(segment.rawValue).tag(segment)
                    }
                }
                .pickerStyle(.segmented)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 16)

            foodList
            bottomActions
        }
        .background(FuelFitTheme.flutterCanvas)
        .navigationTitle("Log Food")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Close") { dismiss() }
            }
        }
        .navigationDestination(isPresented: $showingAddFood) {
            AddFoodView(mealType: mealType, day: day)
        }
        .navigationDestination(isPresented: $showingCreateMeal) {
            CreateMealView(mealType: mealType, day: day)
        }
        .navigationDestination(isPresented: $showingScanner) {
            FoodScanView(mealType: mealType, day: day, initialMode: .barcode)
        }
        .task { await refreshResults() }
        .onChange(of: searchText) { _, _ in
            Task { await refreshResults() }
        }
        .onChange(of: selectedSegment) { _, _ in
            Task { await refreshResults() }
        }
        .onChange(of: appModel.snapshot.intakes.count) { _, _ in
            Task { await refreshResults() }
        }
        .onChange(of: appModel.snapshot.savedFoods.count) { _, _ in
            Task { await refreshResults() }
        }
        .onChange(of: appModel.snapshot.customFoods.count) { _, _ in
            Task { await refreshResults() }
        }
    }

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField("Search foods", text: $searchText)
                .textInputAutocapitalization(.never)
                .submitLabel(.search)
            Button {
                showingScanner = true
            } label: {
                Image(systemName: "barcode.viewfinder")
                    .font(.headline)
            }
            .accessibilityLabel("Scan barcode")
        }
        .padding(14)
        .background(.primary.opacity(0.06), in: Capsule())
    }

    private var foodList: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 12) {
                Text(resultsTitle(for: searchResults))
                    .font(.title2.bold())
                    .padding(.horizontal, 16)
                    .padding(.top, 4)

                if searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    regionalExamples
                }

                if isSearching {
                    ProgressView()
                        .frame(maxWidth: .infinity, minHeight: 180)
                } else if searchResults.isEmpty {
                    emptyState
                } else {
                    ForEach(searchResults) { result in
                        NavigationLink {
                            FoodDetailView(meal: result.meal, mealType: mealType, day: day)
                        } label: {
                            FoodResultCard(result: result, isSaved: appModel.snapshot.savedFoods.contains(where: { $0.id == result.meal.id || $0.code == result.meal.code }))
                        }
                        .buttonStyle(.plain)
                        .contextMenu {
                            Button("Log to \(mealType.displayTitle)") {
                                appModel.logMeal(result.meal, type: mealType, amount: result.meal.servingQuantity ?? 100, unit: result.meal.servingUnit ?? result.meal.mealUnit, date: day)
                                FuelFitHaptics.success()
                            }
                            Button(appModel.snapshot.savedFoods.contains(where: { $0.id == result.meal.id || $0.code == result.meal.code }) ? "Remove saved food" : "Save food") {
                                appModel.toggleSavedFood(result.meal)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }
            .padding(.bottom, 104)
        }
    }

    private func refreshResults() async {
        isSearching = true
        let currentQuery = searchText
        let currentSegment = selectedSegment
        let currentSnapshot = appModel.snapshot
        let results = await FoodSearchService.search(for: currentQuery, segment: currentSegment, snapshot: currentSnapshot)
        guard currentQuery == searchText, currentSegment == selectedSegment else {
            isSearching = false
            return
        }
        searchResults = results
        isSearching = false
    }

    private var emptyState: some View {
        VStack(spacing: 18) {
            Image("EmptyFood")
                .resizable()
                .scaledToFit()
                .frame(maxWidth: 180)
                .accessibilityHidden(true)
            ContentUnavailableView {
                Label(emptyTitle, systemImage: emptySymbol)
            } description: {
                Text(emptyMessage)
            } actions: {
                if selectedSegment == .myFoods {
                    Button("Add food") { showingAddFood = true }
                        .buttonStyle(FuelFitPrimaryPillButtonStyle())
                } else if selectedSegment == .myMeals {
                    Button("Create meal") { showingCreateMeal = true }
                        .buttonStyle(FuelFitPrimaryPillButtonStyle())
                }
            }
            regionalExamples
        }
        .padding(.top, 60)
    }

    private var regionalExamples: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Popular in \(localeStore.selectedRegion.title)")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 16)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(localeStore.selectedRegion.regionalExamples, id: \.self) { example in
                        Button {
                            searchText = example
                        } label: {
                            Text(example)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.primary)
                                .padding(.horizontal, 14)
                                .frame(height: 42)
                                .background(.regularMaterial, in: Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    private var bottomActions: some View {
        HStack(spacing: 12) {
            Button {
                showingAddFood = true
            } label: {
                Label("Manual Add", systemImage: "square.and.pencil")
                    .frame(maxWidth: .infinity, minHeight: 54)
            }
            .buttonStyle(FuelFitPrimaryPillButtonStyle(isProminent: false))

            Button {
                showingCreateMeal = true
            } label: {
                Label("Create Meal", systemImage: "fork.knife.circle")
                    .frame(maxWidth: .infinity, minHeight: 54)
            }
            .buttonStyle(FuelFitPrimaryPillButtonStyle(isProminent: false))
        }
        .padding(16)
        .background(.regularMaterial)
    }

    private func resultsTitle(for results: [FoodSearchResult]) -> String {
        if searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return selectedSegment == .all ? "Suggestions" : selectedSegment.rawValue
        }
        return results.isEmpty ? "No results" : "Suggestions"
    }

    private var emptyTitle: String {
        switch selectedSegment {
        case .all: return "No matching foods"
        case .myFoods: return "My Foods"
        case .myMeals: return "My Meals"
        case .savedFoods: return "No saved foods yet"
        }
    }

    private var emptySymbol: String {
        switch selectedSegment {
        case .all: return "magnifyingglass"
        case .myFoods: return "takeoutbag.and.cup.and.straw"
        case .myMeals: return "fork.knife"
        case .savedFoods: return "bookmark"
        }
    }

    private var emptyMessage: String {
        switch selectedSegment {
        case .all: return "Try another food name or add it manually."
        case .myFoods: return "Add a custom food to your personal list."
        case .myMeals: return "Quickly log your go-to meal combinations."
        case .savedFoods: return "Tap the bookmark on a food to save it here."
        }
    }
}

private struct FoodResultCard: View {
    let result: FoodSearchResult
    let isSaved: Bool

    var body: some View {
        HStack(spacing: 14) {
            FoodThumbnail(meal: result.meal)
                .frame(width: 58, height: 58)
            VStack(alignment: .leading, spacing: 4) {
                Text(result.meal.name ?? "Food")
                    .font(.headline)
                    .foregroundStyle(.primary)
                Text(result.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                Text(result.sourceLabel)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(FuelFitTheme.accent)
            }
            Spacer()
            Image(systemName: isSaved ? "bookmark.fill" : "chevron.right")
                .foregroundStyle(isSaved ? AnyShapeStyle(FuelFitTheme.accent) : AnyShapeStyle(.tertiary))
        }
        .padding(14)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(FuelFitTheme.flutterDivider, lineWidth: 1)
        }
    }
}

struct FoodDetailView: View {
    @Environment(AppModel.self) private var appModel
    @Environment(\.dismiss) private var dismiss
    let meal: FuelFitMeal
    let mealType: IntakeType
    let day: Date

    @State private var amount: Double
    @State private var showingOtherFacts = false
    @State private var isBookmarked = false
    @State private var showingSourceInfo = false

    init(meal: FuelFitMeal, mealType: IntakeType, day: Date) {
        self.meal = meal
        self.mealType = mealType
        self.day = day
        _amount = State(initialValue: meal.servingQuantity ?? 100)
    }

    var body: some View {
        @Bindable var appModel = appModel

        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                HStack(alignment: .top) {
                    Text(meal.name ?? "Selected food")
                        .font(.system(size: 32, weight: .black, design: .rounded))
                        .lineLimit(3)
                    Spacer()
                    Button {
                        isBookmarked.toggle()
                        appModel.toggleSavedFood(meal)
                    } label: {
                        Image(systemName: isBookmarked || appModel.snapshot.savedFoods.contains(where: { $0.id == meal.id || $0.code == meal.code }) ? "bookmark.fill" : "bookmark")
                            .font(.title2)
                    }
                    .tint(.primary)
                }

                portionControl
                sourceInfoCard
                caloriesCard
                macroCards
                otherFacts
            }
            .padding(16)
            .padding(.bottom, 92)
        }
        .background(FuelFitTheme.flutterCanvas)
        .navigationTitle("Selected food")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            Button {
                appModel.logMeal(meal, type: mealType, amount: amount, unit: meal.servingUnit ?? meal.mealUnit ?? "g", date: day)
                FuelFitHaptics.success()
                dismiss()
            } label: {
                Text("Log")
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 56)
            }
            .buttonStyle(FuelFitPrimaryPillButtonStyle())
            .padding(16)
            .background(.regularMaterial)
        }
    }

    private var portionControl: some View {
        FuelFitGlassCard {
            VStack(alignment: .leading, spacing: 14) {
                Text("Portion Size")
                    .font(.headline)
                portionChips
                HStack {
                    Button { amount = max(1, amount - 25) } label: {
                        Image(systemName: "minus")
                            .frame(width: 42, height: 42)
                    }
                    .buttonStyle(.bordered)
                    .clipShape(Circle())
                    Text("\(Int(amount.rounded())) \(meal.servingUnit ?? meal.mealUnit ?? "g")")
                        .font(.title3.bold())
                        .frame(maxWidth: .infinity)
                    Button { amount += 25 } label: {
                        Image(systemName: "plus")
                            .frame(width: 42, height: 42)
                    }
                    .buttonStyle(.bordered)
                    .clipShape(Circle())
                }
            }
        }
    }

    private var portionChips: some View {
        let unit = meal.servingUnit ?? meal.mealUnit ?? "g"
        let serving = meal.servingQuantity ?? 100
        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                portionChip("1 serving", value: serving)
                portionChip("½ serving", value: max(1, serving / 2))
                portionChip("100 \(unit)", value: 100)
                portionChip("Custom", value: amount)
            }
        }
    }

    private func portionChip(_ title: String, value: Double) -> some View {
        Button {
            amount = value
            FuelFitHaptics.selection()
        } label: {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(abs(amount - value) < 0.1 ? Color(uiColor: .systemBackground) : .primary)
                .padding(.horizontal, 14)
                .frame(height: 40)
                .background(abs(amount - value) < 0.1 ? Color.primary : Color.primary.opacity(0.06), in: Capsule())
        }
        .buttonStyle(.plain)
    }

    private var sourceInfoCard: some View {
        Button {
            showingSourceInfo.toggle()
        } label: {
            FuelFitCardRow(
                title: meal.source.displayTitle,
                subtitle: meal.source == .off ? "Open Food Facts data can be incomplete. Tap for details." : "Food source and barcode/details.",
                symbol: meal.source.symbol,
                trailing: meal.code
            )
        }
        .buttonStyle(.plain)
        .alert("Food source", isPresented: $showingSourceInfo) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(sourceInfoMessage)
        }
    }

    private var caloriesCard: some View {
        FuelFitGlassCard {
            VStack(spacing: 8) {
                Image(systemName: "flame.fill")
                    .font(.title2)
                    .foregroundStyle(FuelFitTheme.accent)
                Text("Calories")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text("\(Int(total(\.energyPerUnit).rounded()))")
                    .font(.system(size: 48, weight: .black, design: .rounded))
                    .monospacedDigit()
            }
            .frame(maxWidth: .infinity)
        }
    }

    private var macroCards: some View {
        HStack(spacing: 12) {
            detailMacro("bolt.fill", "Protein", value: total(\.proteinsPerUnit))
            detailMacro("leaf.fill", "Carbs", value: total(\.carbohydratesPerUnit))
            detailMacro("drop.fill", "Fats", value: total(\.fatPerUnit))
        }
    }

    private func detailMacro(_ symbol: String, _ title: String, value: Double) -> some View {
        VStack(spacing: 8) {
            Image(systemName: symbol)
                .font(.title2)
                .foregroundStyle(.primary)
                .frame(width: 34, height: 34)
                .background(.primary.opacity(0.08), in: Circle())
            Text(title).font(.caption).foregroundStyle(.secondary)
            Text("\(Int(value.rounded()))g").font(.headline.monospacedDigit())
        }
        .frame(maxWidth: .infinity, minHeight: 112)
        .background(.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var otherFacts: some View {
        VStack(alignment: .leading, spacing: 10) {
            Button {
                withAnimation(.snappy) { showingOtherFacts.toggle() }
            } label: {
                HStack {
                    Text("Other nutrition facts")
                        .font(.title3.bold())
                    Spacer()
                    Image(systemName: showingOtherFacts ? "chevron.down" : "chevron.right")
                }
            }
            .buttonStyle(.plain)

            if showingOtherFacts {
                NutritionFactRow("Sugar", value: scaled(meal.nutriments.sugars100), unit: "g")
                NutritionFactRow("Fiber", value: scaled(meal.nutriments.fiber100), unit: "g")
                NutritionFactRow("Saturated Fat", value: scaled(meal.nutriments.saturatedFat100), unit: "g")
                NutritionFactRow("Source", text: meal.source.displayTitle)
                if let code = meal.code {
                    NutritionFactRow("Barcode / ID", text: code)
                }
                if meal.source == .off {
                    Label("Open Food Facts data can be incomplete. Verify labels when accuracy matters.", systemImage: "info.circle")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding(.top, 8)
                }
            }
        }
    }

    private var sourceInfoMessage: String {
        switch meal.source {
        case .off:
            return "This food comes from Open Food Facts. The Flutter app shows this disclaimer because community nutrition data may be incomplete or inconsistent."
        case .fdc:
            return "This food comes from USDA/FDC-style nutrition data."
        case .nigerianFoods:
            return "This food comes from the Nigerian foods source used by FuelFit suggestions."
        case .custom:
            return "This is a custom or user-created food."
        case .unknown:
            return "The food source is unknown."
        }
    }

    private func total(_ keyPath: KeyPath<MealNutriments, Double>) -> Double {
        meal.nutriments[keyPath: keyPath] * amount
    }

    private func scaled(_ value: Double?) -> Double {
        (value ?? 0) / 100 * amount
    }
}

struct AddFoodView: View {
    @Environment(AppModel.self) private var appModel
    @Environment(\.dismiss) private var dismiss
    let mealType: IntakeType
    let day: Date

    @State private var name = ""
    @State private var calories = ""
    @State private var protein = ""
    @State private var carbs = ""
    @State private var fat = ""
    @State private var sugar = ""
    @State private var fiber = ""
    @State private var servingSize = "100"
    @State private var unit = "g"

    var body: some View {
        Form {
            Section("Food") {
                TextField("Name", text: $name)
                HStack {
                    TextField("Serving", text: $servingSize)
                        .keyboardType(.decimalPad)
                    TextField("Unit", text: $unit)
                        .frame(width: 80)
                }
            }
            Section("Nutrition per 100g/ml") {
                nutrientField("Calories", text: $calories, unit: "kcal")
                nutrientField("Protein", text: $protein, unit: "g")
                nutrientField("Carbs", text: $carbs, unit: "g")
                nutrientField("Fat", text: $fat, unit: "g")
                nutrientField("Sugar", text: $sugar, unit: "g")
                nutrientField("Fiber", text: $fiber, unit: "g")
            }
        }
        .navigationTitle("Add food")
        .safeAreaInset(edge: .bottom) {
            Button {
                let meal = FuelFitMeal(
                    id: UUID(),
                    code: UUID().uuidString,
                    name: name,
                    mealQuantity: servingSize,
                    mealUnit: unit,
                    servingQuantity: Double(servingSize) ?? 100,
                    servingUnit: unit,
                    servingSize: "\(servingSize) \(unit)",
                    source: .custom,
                    nutriments: MealNutriments(
                        energyKcal100: Double(calories) ?? 0,
                        carbohydrates100: Double(carbs) ?? 0,
                        fat100: Double(fat) ?? 0,
                        proteins100: Double(protein) ?? 0,
                        sugars100: Double(sugar),
                        saturatedFat100: nil,
                        fiber100: Double(fiber)
                    )
                )
                appModel.saveCustomFood(meal)
                appModel.logMeal(meal, type: mealType, amount: Double(servingSize) ?? 100, unit: unit, date: day)
                FuelFitHaptics.success()
                dismiss()
            } label: {
                Text("Save and log")
                    .frame(maxWidth: .infinity, minHeight: 52)
            }
            .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || Double(calories) == nil)
            .buttonStyle(.borderedProminent)
            .tint(.primary)
            .clipShape(Capsule())
            .padding()
            .background(.regularMaterial)
        }
    }

    private func nutrientField(_ label: String, text: Binding<String>, unit: String) -> some View {
        HStack {
            TextField(label, text: text)
                .keyboardType(.decimalPad)
            Text(unit).foregroundStyle(.secondary)
        }
    }
}

struct CreateMealView: View {
    @Environment(AppModel.self) private var appModel
    @Environment(\.dismiss) private var dismiss
    let mealType: IntakeType
    let day: Date

    @State private var name = ""
    @State private var selectedIDs = Set<UUID>()

    private var availableMeals: [FuelFitMeal] {
        FoodSearchService.defaultSuggestions(snapshot: appModel.snapshot).map(\.meal)
    }

    var body: some View {
        List {
            Section {
                TextField("Meal name", text: $name)
            }
            Section("Composition") {
                ForEach(availableMeals) { meal in
                    Button {
                        if selectedIDs.contains(meal.id) {
                            selectedIDs.remove(meal.id)
                        } else {
                            selectedIDs.insert(meal.id)
                        }
                    } label: {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(meal.name ?? "Food").foregroundStyle(.primary)
                                Text("\(Int((meal.nutriments.energyKcal100 ?? 0).rounded())) kcal / 100g")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: selectedIDs.contains(meal.id) ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(selectedIDs.contains(meal.id) ? FuelFitTheme.accent : .secondary)
                        }
                    }
                }
            }
        }
        .navigationTitle("Create meal")
        .safeAreaInset(edge: .bottom) {
            Button {
                let selected = availableMeals.filter { selectedIDs.contains($0.id) }
                let meal = aggregateMeal(name: name, meals: selected)
                appModel.saveMealCombination(meal)
                appModel.logMeal(meal, type: mealType, amount: 100, unit: "g", date: day)
                FuelFitHaptics.success()
                dismiss()
            } label: {
                Text("Save meal")
                    .frame(maxWidth: .infinity, minHeight: 52)
            }
            .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || selectedIDs.isEmpty)
            .buttonStyle(.borderedProminent)
            .tint(.primary)
            .clipShape(Capsule())
            .padding()
            .background(.regularMaterial)
        }
    }

    private func aggregateMeal(name: String, meals: [FuelFitMeal]) -> FuelFitMeal {
        let count = Double(max(1, meals.count))
        return FuelFitMeal(
            id: UUID(),
            code: UUID().uuidString,
            name: name,
            brands: "My meals",
            mealQuantity: "100",
            mealUnit: "g",
            servingQuantity: 100,
            servingUnit: "g",
            servingSize: "1 meal",
            source: .custom,
            nutriments: MealNutriments(
                energyKcal100: meals.reduce(0) { $0 + ($1.nutriments.energyKcal100 ?? 0) } / count,
                carbohydrates100: meals.reduce(0) { $0 + ($1.nutriments.carbohydrates100 ?? 0) } / count,
                fat100: meals.reduce(0) { $0 + ($1.nutriments.fat100 ?? 0) } / count,
                proteins100: meals.reduce(0) { $0 + ($1.nutriments.proteins100 ?? 0) } / count,
                sugars100: meals.reduce(0) { $0 + ($1.nutriments.sugars100 ?? 0) } / count,
                saturatedFat100: meals.reduce(0) { $0 + ($1.nutriments.saturatedFat100 ?? 0) } / count,
                fiber100: meals.reduce(0) { $0 + ($1.nutriments.fiber100 ?? 0) } / count
            )
        )
    }
}

struct MealDetailView: View {
    @Environment(AppModel.self) private var appModel
    @Environment(\.dismiss) private var dismiss
    let intake: IntakeRecord

    @State private var amount: Double
    @State private var mealName: String
    @State private var showingDelete = false

    init(intake: IntakeRecord) {
        self.intake = intake
        _amount = State(initialValue: intake.amount)
        _mealName = State(initialValue: intake.meal.name ?? "")
    }

    var body: some View {
        List {
            Section {
                HStack {
                    FoodThumbnail(meal: intake.meal)
                        .frame(width: 74, height: 74)
                    VStack(alignment: .leading, spacing: 6) {
                        Text(mealName)
                            .font(.title2.bold())
                        Text("\(Int(intake.totalKcal.rounded())) kcal / \(Int(intake.amount.rounded())) \(intake.unit)")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            Section("Edit") {
                TextField("Name", text: $mealName)
                Stepper("\(Int(amount.rounded())) \(intake.unit)", value: $amount, in: 1...2000, step: 25)
            }
            Section("Macros") {
                NutritionFactRow("Carbs", value: intake.totalCarbsGram, unit: "g")
                NutritionFactRow("Fat", value: intake.totalFatsGram, unit: "g")
                NutritionFactRow("Protein", value: intake.totalProteinsGram, unit: "g")
                NutritionFactRow("Source", text: intake.meal.source.displayTitle)
            }
        }
        .navigationTitle("Meal detail")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button("Copy to today") {
                        appModel.copyIntake(intake, to: .now)
                    }
                    Button("Delete", role: .destructive) {
                        showingDelete = true
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            Button {
                var updated = intake
                updated.amount = amount
                updated.meal.name = mealName
                appModel.updateIntake(updated)
                FuelFitHaptics.success()
                dismiss()
            } label: {
                Text("Save")
                    .frame(maxWidth: .infinity, minHeight: 52)
            }
            .buttonStyle(.borderedProminent)
            .tint(.primary)
            .clipShape(Capsule())
            .padding()
            .background(.regularMaterial)
        }
        .confirmationDialog("Delete this meal?", isPresented: $showingDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                appModel.deleteIntake(intake.id)
                dismiss()
            }
        }
    }
}

struct NutritionFactRow: View {
    let label: String
    let value: Double?
    let unit: String?
    let text: String?

    init(_ label: String, value: Double, unit: String) {
        self.label = label
        self.value = value
        self.unit = unit
        self.text = nil
    }

    init(_ label: String, text: String) {
        self.label = label
        self.value = nil
        self.unit = nil
        self.text = text
    }

    var body: some View {
        HStack {
            Text(label)
            Spacer()
            if let text {
                Text(text).foregroundStyle(.secondary)
            } else {
                Text(String(format: "%.1f", value ?? 0) + (unit ?? ""))
                    .font(.headline.monospacedDigit())
            }
        }
    }
}

struct FoodImagePlaceholder: View {
    let source: MealSource

    var body: some View {
        ZStack {
            FuelFitTheme.brand.opacity(0.10)
            Image("EmptyFood")
                .resizable()
                .scaledToFit()
                .padding(10)
            Image(systemName: source.symbol)
                .font(.caption.weight(.bold))
                .foregroundStyle(.white)
                .frame(width: 24, height: 24)
                .background(FuelFitTheme.brand, in: Circle())
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                .padding(6)
        }
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

struct FoodThumbnail: View {
    let meal: FuelFitMeal

    var body: some View {
        if let url = meal.thumbnailImageUrl.flatMap(URL.init(string:)) ?? meal.mainImageUrl.flatMap(URL.init(string:)) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .failure:
                    FoodImagePlaceholder(source: meal.source)
                case .empty:
                    ProgressView()
                @unknown default:
                    FoodImagePlaceholder(source: meal.source)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        } else {
            FoodImagePlaceholder(source: meal.source)
        }
    }
}

extension IntakeType: Identifiable {
    var id: String { rawValue }

    var displayTitle: String {
        switch self {
        case .breakfast: return "Breakfast"
        case .lunch: return "Lunch"
        case .dinner: return "Dinner"
        case .snack: return "Snack"
        case .activity: return "Activity"
        }
    }

    var displaySymbol: String {
        switch self {
        case .breakfast: return "sunrise"
        case .lunch: return "sun.max"
        case .dinner: return "moon.stars"
        case .snack: return "leaf"
        case .activity: return "figure.run"
        }
    }
}

extension MealSource {
    var displayTitle: String {
        switch self {
        case .unknown: return "Unknown"
        case .custom: return "Custom"
        case .off: return "Open Food Facts"
        case .fdc: return "USDA/FDC"
        case .nigerianFoods: return "Nigerian foods"
        }
    }

    var symbol: String {
        switch self {
        case .unknown: return "fork.knife"
        case .custom: return "person.crop.square"
        case .off: return "barcode"
        case .fdc: return "building.columns"
        case .nigerianFoods: return "leaf"
        }
    }
}
