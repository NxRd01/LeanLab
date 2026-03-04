//
//  DataService.swift
//  LeanLab
//
//  Service for local data persistence
//

import Foundation

class DataService {
    static let shared = DataService()
    
    private let profileKey = "userProfile"
    private let weightEntriesKey = "weightEntries"
    
    private init() {}
    
    // MARK: - Profile
    
    func saveProfile(_ profile: UserProfile) {
        if let encoded = try? JSONEncoder().encode(profile) {
            UserDefaults.standard.set(encoded, forKey: profileKey)
        }
    }
    
    func loadProfile() -> UserProfile? {
        guard let data = UserDefaults.standard.data(forKey: profileKey) else { return nil }
        return try? JSONDecoder().decode(UserProfile.self, from: data)
    }
    
    // MARK: - Weight Entries
    
    func saveWeightEntries(_ entries: [WeightEntry]) {
        if let encoded = try? JSONEncoder().encode(entries) {
            UserDefaults.standard.set(encoded, forKey: weightEntriesKey)
        }
    }
    
    func loadWeightEntries() -> [WeightEntry] {
        guard let data = UserDefaults.standard.data(forKey: weightEntriesKey) else { return [] }
        return (try? JSONDecoder().decode([WeightEntry].self, from: data)) ?? []
    }
    
    // MARK: - Reset
    
    func resetAllData() {
        UserDefaults.standard.removeObject(forKey: profileKey)
        UserDefaults.standard.removeObject(forKey: weightEntriesKey)
    }
}
