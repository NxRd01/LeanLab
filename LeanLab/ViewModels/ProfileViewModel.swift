//
//  ProfileViewModel.swift
//  LeanLab
//
//  ViewModel for managing user profile
//

import Foundation
import Combine

class ProfileViewModel: ObservableObject {
    @Published var profile: UserProfile
    @Published var calorieTarget: CalorieTarget
    @Published var weightEntries: [WeightEntry] = []
    
    private let dataService = DataService.shared
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        // Load saved profile or create default
        if let savedProfile = dataService.loadProfile() {
            self.profile = savedProfile
        } else {
            self.profile = UserProfile()
        }
        
        // Calculate initial calorie target
        self.calorieTarget = CalorieCalculator.calculateDailyTarget(profile: self.profile)
        
        // Load weight entries
        self.weightEntries = dataService.loadWeightEntries()
        
        // Recalculate when profile changes
        $profile
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .sink { [weak self] profile in
                self?.calorieTarget = CalorieCalculator.calculateDailyTarget(profile: profile)
                self?.dataService.saveProfile(profile)
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Profile Updates
    
    func updateWeight(_ weightKg: Double) {
        var updatedProfile = profile
        updatedProfile.currentWeightKg = weightKg
        profile = updatedProfile
        
        // Add weight entry
        addWeightEntry(weightKg: weightKg)
    }
    
    func updateTargetWeight(_ weightKg: Double) {
        var updatedProfile = profile
        updatedProfile.targetWeightKg = weightKg
        profile = updatedProfile
    }
    
    func updateTargetDate(_ date: Date) {
        var updatedProfile = profile
        updatedProfile.targetDate = date
        profile = updatedProfile
    }
    
    func updateActivityLevel(_ level: UserProfile.ActivityLevel) {
        var updatedProfile = profile
        updatedProfile.activityLevel = level
        profile = updatedProfile
    }
    
    // MARK: - Weight Entries
    
    func addWeightEntry(weightKg: Double, bodyFat: Double? = nil, notes: String? = nil) {
        let entry = WeightEntry(
            date: Date(),
            weightKg: weightKg,
            bodyFatPercentage: bodyFat,
            notes: notes
        )
        weightEntries.append(entry)
        weightEntries.sort { $0.date > $1.date }
        dataService.saveWeightEntries(weightEntries)
    }
    
    func deleteWeightEntry(at offsets: IndexSet) {
        weightEntries.remove(atOffsets: offsets)
        dataService.saveWeightEntries(weightEntries)
    }
    
    // MARK: - Calculated Properties
    
    var weeklyLossProjection: Double {
        return CalorieCalculator.calculateWeeklyLoss(dailyDeficit: calorieTarget.deficit)
    }
    
    var projectedCompletionDate: Date {
        return CalorieCalculator.calculateProjectedDate(
            profile: profile,
            dailyDeficit: calorieTarget.deficit
        )
    }
    
    var isOnTrack: Bool {
        let calendar = Calendar.current
        return calendar.isDate(projectedCompletionDate, inSameDayAs: profile.targetDate) ||
               projectedCompletionDate < profile.targetDate
    }
    
    var progressPercentage: Double {
        let totalToLose = profile.targetWeightKg - profile.currentWeightKg
        guard totalToLose < 0 else { return 0 }
        let lost = profile.currentWeightKg - profile.targetWeightKg
        let original = weightEntries.last?.weightKg ?? profile.currentWeightKg
        let actualLost = original - profile.currentWeightKg
        return min(100, max(0, (actualLost / abs(totalToLose)) * 100))
    }
    
    var bmi: Double {
        return CalorieCalculator.calculateBMI(
            weightKg: profile.currentWeightKg,
            heightCm: profile.heightCm
        )
    }
    
    var bmiCategory: String {
        return CalorieCalculator.bmiCategory(bmi: bmi)
    }
}
