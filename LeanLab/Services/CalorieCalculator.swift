//
//  CalorieCalculator.swift
//  LeanLab
//
//  Service for calculating calorie targets
//

import Foundation

class CalorieCalculator {
    
    // MARK: - Constants
    
    /// Calories per kg of fat (approximately 7700 kcal/kg)
    static let caloriesPerKgFat = 7700.0
    
    /// Maximum recommended daily deficit (kcal)
    static let maxRecommendedDeficit = 1000.0
    
    /// Minimum recommended daily calories for men
    static let minCaloriesMale = 1500.0
    
    /// Minimum recommended daily calories for women
    static let minCaloriesFemale = 1200.0
    
    // MARK: - Calculations
    
    /// Calculate daily calorie target to reach goal by target date
    static func calculateDailyTarget(profile: UserProfile) -> CalorieTarget {
        let maintenance = profile.tdee
        let daysRemaining = max(1, profile.daysUntilTarget)
        let kgToLose = profile.weightToLoseKg
        
        // Total calorie deficit needed
        let totalDeficitNeeded = kgToLose * caloriesPerKgFat
        
        // Daily deficit required
        let dailyDeficit = totalDeficitNeeded / Double(daysRemaining)
        
        // Cap at maximum recommended deficit for safety
        let safeDeficit = min(dailyDeficit, maxRecommendedDeficit)
        
        // Calculate target calories
        var targetCalories = maintenance - safeDeficit
        
        // Enforce minimum calorie limits
        let minCalories = profile.gender == .male ? minCaloriesMale : minCaloriesFemale
        targetCalories = max(targetCalories, minCalories)
        
        // Recalculate actual deficit based on constrained target
        let actualDeficit = maintenance - targetCalories
        
        return CalorieTarget(
            date: Date(),
            maintenanceCalories: maintenance,
            targetCalories: targetCalories,
            deficit: actualDeficit
        )
    }
    
    /// Calculate projected completion date based on current deficit
    static func calculateProjectedDate(profile: UserProfile, dailyDeficit: Double) -> Date {
        let kgToLose = profile.weightToLoseKg
        guard kgToLose > 0 && dailyDeficit > 0 else {
            return Date()
        }
        
        let totalDeficitNeeded = kgToLose * caloriesPerKgFat
        let daysNeeded = totalDeficitNeeded / dailyDeficit
        
        return Calendar.current.date(byAdding: .day, value: Int(ceil(daysNeeded)), to: Date()) ?? Date()
    }
    
    /// Calculate weekly weight loss projection (kg)
    static func calculateWeeklyLoss(dailyDeficit: Double) -> Double {
        let weeklyDeficit = dailyDeficit * 7
        return weeklyDeficit / caloriesPerKgFat
    }
    
    /// Calculate BMI
    static func calculateBMI(weightKg: Double, heightCm: Double) -> Double {
        let heightM = heightCm / 100
        return weightKg / (heightM * heightM)
    }
    
    /// Get BMI category
    static func bmiCategory(bmi: Double) -> String {
        switch bmi {
        case ..<18.5:
            return "Underweight"
        case 18.5..<25:
            return "Normal"
        case 25..<30:
            return "Overweight"
        default:
            return "Obese"
        }
    }
    
    /// Estimate body fat percentage using Navy method
    static func estimateBodyFat(gender: UserProfile.Gender,
                                 heightCm: Double,
                                 neckCm: Double,
                                 waistCm: Double,
                                 hipCm: Double? = nil) -> Double {
        // U.S. Navy Body Fat Formula
        switch gender {
        case .male:
            let denominator = 1.0324 - 0.19077 * log10(waistCm - neckCm) + 0.15456 * log10(heightCm)
            return 495 / denominator - 450
        case .female:
            guard let hip = hipCm else { return 0 }
            let denominator = 1.29579 - 0.35004 * log10(waistCm + hip - neckCm) + 0.22100 * log10(heightCm)
            return 495 / denominator - 450
        }
    }
    
    private static func log10(_ value: Double) -> Double {
        return Darwin.log10(value)
    }
}
