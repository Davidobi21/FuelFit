import Foundation

enum BMICalc {
    static func getBMI(_ user: FuelFitUser) -> Double {
        user.weightKG / pow(user.heightCM / 100, 2)
    }

    static func nutritionalStatus(for bmi: Double) -> String {
        if bmi < 18.5 { return "Underweight" }
        if bmi < 25.0 { return "Normal weight" }
        if bmi < 30.0 { return "Pre-obesity" }
        if bmi < 35.0 { return "Obesity class I" }
        if bmi < 40.0 { return "Obesity class II" }
        return "Obesity class III"
    }
}

enum BMRCalc {
    static func harrisBenedict1918(_ user: FuelFitUser) -> Double {
        switch user.gender {
        case .male:
            return 66.4730 + 13.7516 * user.weightKG + 5.0033 * user.heightCM - 6.7550 * user.age
        case .female:
            return 655.0955 + 9.5634 * user.weightKG + 1.8496 * user.heightCM - 4.6756 * user.age
        }
    }

    static func revisedHarrisBenedict1984(_ user: FuelFitUser) -> Double {
        switch user.gender {
        case .male:
            return 88.362 + 13.397 * user.weightKG + 4.799 * user.heightCM - 5.677 * user.age
        case .female:
            return 447.593 + 9.247 * user.weightKG + 3.098 * user.heightCM - 4.330 * user.age
        }
    }

    static func mifflinStJeor1990(_ user: FuelFitUser) -> Double {
        let adjustment = user.gender == .male ? 5.0 : -161.0
        return 10 * user.weightKG + 6.25 * user.heightCM - 5 * user.age + adjustment
    }

    static func schofield1985(_ user: FuelFitUser) -> Double {
        let age = user.age
        switch user.gender {
        case .male:
            if age < 3 { return 59.512 * user.weightKG - 30.4 }
            if age < 10 { return 22.706 * user.weightKG + 504.3 }
            if age < 18 { return 17.686 * user.weightKG + 658.2 }
            if age < 30 { return 15.057 * user.weightKG + 692.2 }
            if age < 60 { return 11.472 * user.weightKG + 873.1 }
            return 11.711 * user.weightKG + 587.7
        case .female:
            if age < 3 { return 58.317 * user.weightKG - 31.1 }
            if age < 10 { return 20.315 * user.weightKG + 485.9 }
            if age < 18 { return 13.384 * user.weightKG + 692.6 }
            if age < 30 { return 14.818 * user.weightKG + 486.6 }
            if age < 60 { return 8.126 * user.weightKG + 845.6 }
            return 9.082 * user.weightKG + 658.5
        }
    }
}

enum PalCalc {
    static func palValue(for user: FuelFitUser) -> Double {
        switch user.pal {
        case .sedentary: return 1.25
        case .lowActive: return 1.5
        case .active: return 1.75
        case .veryActive: return 2.2
        }
    }

    static func paValue(for user: FuelFitUser, palValue: Double) -> Double {
        if palValue < 1.4 { return 1.0 }
        if palValue < 1.6 { return user.gender == .male ? 1.12 : 1.14 }
        if palValue < 1.9 { return 1.27 }
        return user.gender == .male ? 1.54 : 1.45
    }
}

enum TDEECalc {
    static func who2001(_ user: FuelFitUser) -> Double {
        BMRCalc.schofield1985(user) * PalCalc.palValue(for: user)
    }

    static func iom2005(_ user: FuelFitUser) -> Double {
        let pal = PalCalc.palValue(for: user)
        let pa = PalCalc.paValue(for: user, palValue: pal)
        if user.gender == .male {
            return 864 - 9.72 * user.age + pa * 14.2 * user.weightKG + 503 * (user.heightCM / 100)
        }
        return 387 - 7.31 * user.age + pa * 10.9 * user.weightKG + 660.7 * (user.heightCM / 100)
    }
}

enum MacroCalc {
    static let defaultCarbsPct = 0.6
    static let defaultFatsPct = 0.25
    static let defaultProteinsPct = 0.15

    static func carbsGoal(totalCalories: Double, userCarbsGoal: Double? = nil) -> Double {
        totalCalories * (userCarbsGoal ?? defaultCarbsPct) / 4
    }

    static func fatsGoal(totalCalories: Double, userFatsGoal: Double? = nil) -> Double {
        totalCalories * (userFatsGoal ?? defaultFatsPct) / 9
    }

    static func proteinsGoal(totalCalories: Double, userProteinsGoal: Double? = nil) -> Double {
        totalCalories * (userProteinsGoal ?? defaultProteinsPct) / 4
    }
}

enum METCalc {
    static func totalBurnedKcal(user: FuelFitUser, mets: Double, durationMinutes: Double) -> Double {
        mets * user.weightKG * durationMinutes / 60
    }
}

enum CalorieGoalCalc {
    static let loseWeightKcalAdjustment = -500.0
    static let maintainWeightKcalAdjustment = 0.0
    static let gainWeightKcalAdjustment = 500.0

    static func dailyKcalLeft(totalKcalGoal: Double, totalKcalIntake: Double) -> Double {
        totalKcalGoal - totalKcalIntake
    }

    static func tdee(_ user: FuelFitUser) -> Double {
        TDEECalc.iom2005(user)
    }

    static func totalKcalGoal(user: FuelFitUser, totalKcalActivities: Double, kcalUserAdjustment: Double? = nil) -> Double {
        tdee(user) + kcalGoalAdjustment(user.goal) + (kcalUserAdjustment ?? 0) + totalKcalActivities
    }

    static func kcalGoalAdjustment(_ goal: FuelFitWeightGoal) -> Double {
        switch goal {
        case .loseWeight: return loseWeightKcalAdjustment
        case .maintainWeight: return maintainWeightKcalAdjustment
        case .gainWeight: return gainWeightKcalAdjustment
        }
    }
}

enum UnitCalc {
    static func cmToInches(_ cm: Double) -> Double { cm / 2.54 }
    static func inchesToCm(_ inches: Double) -> Double { inches * 2.54 }
    static func cmToFeet(_ cm: Double) -> Double { (cm / 30.48).rounded(toPlaces: 2) }
    static func feetToCm(_ feet: Double) -> Double { (feet * 30.48).rounded() }
    static func kgToLbs(_ kg: Double) -> Double { (kg * 2.20462).rounded() }
    static func lbsToKg(_ lbs: Double) -> Double { (lbs / 2.20462).rounded() }
    static func gToOz(_ grams: Double) -> Double { grams / 28.3495 }
    static func ozToG(_ ounces: Double) -> Double { ounces * 28.3495 }
    static func mlToFlOz(_ millilitres: Double) -> Double { millilitres / 29.5735 }
    static func flOzToMl(_ fluidOunces: Double) -> Double { fluidOunces * 29.5735 }
}

private extension Double {
    func rounded(toPlaces places: Int) -> Double {
        let divisor = pow(10.0, Double(places))
        return (self * divisor).rounded() / divisor
    }
}
