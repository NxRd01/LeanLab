//
//  UserProfile.swift
//  LeanLab
//
//  Model for user profile and goals
//

import Foundation

struct UserProfile: Codable, Identifiable {
    let id: UUID
    var name: String
    var gender: Gender
    var age: Int
    var heightCm: Double
    var currentWeightKg: Double
    var targetWeightKg: Double
    var targetDate: Date
    var activityLevel: ActivityLevel
    var createdAt: Date
    
    enum Gender: String, Codable, CaseIterable {
        case male = "Male"
        case female = "Female"
    }
    
    enum ActivityLevel: String, Codable, CaseIterable {
        case sedentary = "Sedentary"
        case lightlyActive = "Lightly Active"
        case moderatelyActive = "Moderately Active"
        case veryActive = "Very Active"
        case extremelyActive = "Extremely Active"
        
        var multiplier: Double {
            switch self {
            case .sedentary: return 1.2
            case .lightlyActive: return 1.375
            case .moderatelyActive: return 1.55
            case .veryActive: return 1.725
            case .extremelyActive: return 1.9
            }
        }
    }
    
    init(id: UUID = UUID(),
         name: String = "",
         gender: Gender = .male,
         age: Int = 30,
         heightCm: Double = 175,
         currentWeightKg: Double = 80,
         targetWeightKg: Double = 70,
         targetDate: Date = Date().addingTimeInterval(90*24*60*60),
         activityLevel: ActivityLevel = .moderatelyActive,
         createdAt: Date = Date()) {
        self.id = id
        self.name = name
        self.gender = gender
        self.age = age
        self.heightCm = heightCm
        self.currentWeightKg = currentWeightKg
        self.targetWeightKg = targetWeightKg
        self.targetDate = targetDate
        self.activityLevel = activityLevel
        self.createdAt = createdAt
    }
    
    // MARK: - Calculated Properties
    
    var bmr: Double {
        // Mifflin-St Jeor Equation
        switch gender {
        case .male:
            return (10 * currentWeightKg) + (6.25 * heightCm) - (5 * Double(age)) + 5
        case .female:
            return (10 * currentWeightKg) + (6.25 * heightCm) - (5 * Double(age)) - 161
        }
    }
    
    var tdee: Double {
        return bmr * activityLevel.multiplier
    }
    
    var weightToLoseKg: Double {
        return max(0, currentWeightKg - targetWeightKg)
    }
    
    var weightToLoseLbs: Double {
        return weightToLoseKg * 2.20462
    }
    
    var daysUntilTarget: Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: Date(), to: targetDate)
        return max(0, components.day ?? 0)
    }
    
    var isTargetAchieved: Bool {
        return currentWeightKg <= targetWeightKg
    }
}

// MARK: - Weight Entry

struct WeightEntry: Codable, Identifiable {
    let id: UUID
    let date: Date
    let weightKg: Double
    let bodyFatPercentage: Double?
    let notes: String?
    
    init(id: UUID = UUID(),
         date: Date = Date(),
         weightKg: Double,
         bodyFatPercentage: Double? = nil,
         notes: String? = nil) {
        self.id = id
        self.date = date
        self.weightKg = weightKg
        self.bodyFatPercentage = bodyFatPercentage
        self.notes = notes
    }
    
    var weightLbs: Double {
        return weightKg * 2.20462
    }
}

// MARK: - Daily Calorie Target

struct CalorieTarget: Codable {
    let date: Date
    let maintenanceCalories: Double
    let targetCalories: Double
    let deficit: Double
    
    var formattedTarget: String {
        return String(format: "%.0f", targetCalories)
    }
    
    var formattedDeficit: String {
        return String(format: "%.0f", deficit)
    }
}
