import XCTest
@testable import FuelFit

final class CalculationParityTests: XCTestCase {
    func testBMIAndStatusMatchFlutterThresholds() {
        let user = FuelFitUser(gender: .male, age: 30, heightCM: 180, weightKG: 81, goal: .maintainWeight, pal: .active)
        XCTAssertEqual(BMICalc.getBMI(user), 25.0, accuracy: 0.01)
        XCTAssertEqual(BMICalc.nutritionalStatus(for: 18.49), "Underweight")
        XCTAssertEqual(BMICalc.nutritionalStatus(for: 18.5), "Normal weight")
        XCTAssertEqual(BMICalc.nutritionalStatus(for: 30.0), "Obesity class I")
    }

    func testIOMTDEEAndGoalAdjustmentMatchFlutter() {
        let male = FuelFitUser(gender: .male, age: 30, heightCM: 180, weightKG: 80, goal: .loseWeight, pal: .active)
        let female = FuelFitUser(gender: .female, age: 28, heightCM: 165, weightKG: 65, goal: .gainWeight, pal: .lowActive)

        XCTAssertEqual(PalCalc.palValue(for: male), 1.75, accuracy: 0.001)
        XCTAssertEqual(PalCalc.paValue(for: male, palValue: 1.75), 1.27, accuracy: 0.001)
        XCTAssertEqual(TDEECalc.iom2005(male), 2920.52, accuracy: 0.01)
        XCTAssertEqual(CalorieGoalCalc.totalKcalGoal(user: male, totalKcalActivities: 200), 2620.52, accuracy: 0.01)
        XCTAssertEqual(CalorieGoalCalc.totalKcalGoal(user: female, totalKcalActivities: 0), 2580.16, accuracy: 0.01)
    }

    func testMacroAndUnitConversionsMatchFlutter() {
        XCTAssertEqual(MacroCalc.carbsGoal(totalCalories: 2000), 300, accuracy: 0.01)
        XCTAssertEqual(MacroCalc.fatsGoal(totalCalories: 2000), 55.55, accuracy: 0.01)
        XCTAssertEqual(MacroCalc.proteinsGoal(totalCalories: 2000), 75, accuracy: 0.01)
        XCTAssertEqual(METCalc.totalBurnedKcal(user: FuelFitUser.standard, mets: 6, durationMinutes: 30), 240, accuracy: 0.01)
        XCTAssertEqual(UnitCalc.cmToInches(180), 70.86, accuracy: 0.01)
        XCTAssertEqual(UnitCalc.feetToCm(5.9), 180, accuracy: 0.01)
        XCTAssertEqual(UnitCalc.flOzToMl(8), 236.588, accuracy: 0.01)
    }

    func testTrackedDayRatingRangeMatchesFlutter() {
        let insideUnder = TrackedDayRecord(day: .now, calorieGoal: 2000, caloriesTracked: 1101)
        let outsideUnder = TrackedDayRecord(day: .now, calorieGoal: 2000, caloriesTracked: 1000)
        let insideOver = TrackedDayRecord(day: .now, calorieGoal: 2000, caloriesTracked: 2499)
        let outsideOver = TrackedDayRecord(day: .now, calorieGoal: 2000, caloriesTracked: 2500)

        XCTAssertTrue(insideUnder.isInsideFlutterGoalRange)
        XCTAssertFalse(outsideUnder.isInsideFlutterGoalRange)
        XCTAssertTrue(insideOver.isInsideFlutterGoalRange)
        XCTAssertFalse(outsideOver.isInsideFlutterGoalRange)
    }
}
