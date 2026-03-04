//
//  ProfileEditView.swift
//  LeanLab
//
//  View for editing user profile and goals
//

import SwiftUI

struct ProfileEditView: View {
    @ObservedObject var viewModel: ProfileViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var name: String = ""
    @State private var age: String = ""
    @State private var height: String = ""
    @State private var currentWeight: String = ""
    @State private var targetWeight: String = ""
    @State private var targetDate: Date = Date()
    @State private var selectedGender: UserProfile.Gender = .male
    @State private var selectedActivity: UserProfile.ActivityLevel = .moderatelyActive
    
    var body: some View {
        Form {
            Section(header: Text("Personal Info")) {
                TextField("Name", text: $name)
                
                Picker("Gender", selection: $selectedGender) {
                    ForEach(UserProfile.Gender.allCases, id: \.self) { gender in
                        Text(gender.rawValue).tag(gender)
                    }
                }
                
                TextField("Age", text: $age)
                    .keyboardType(.numberPad)
                
                HStack {
                    TextField("Height", text: $height)
                        .keyboardType(.decimalPad)
                    Text("cm")
                        .foregroundColor(.secondary)
                }
            }
            
            Section(header: Text("Weight Goals")) {
                HStack {
                    TextField("Current Weight", text: $currentWeight)
                        .keyboardType(.decimalPad)
                    Text("kg")
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    TextField("Target Weight", text: $targetWeight)
                        .keyboardType(.decimalPad)
                    Text("kg")
                        .foregroundColor(.secondary)
                }
                
                DatePicker("Target Date",
                          selection: $targetDate,
                          displayedComponents: .date)
            }
            
            Section(header: Text("Activity Level")) {
                Picker("Activity", selection: $selectedActivity) {
                    ForEach(UserProfile.ActivityLevel.allCases, id: \.self) { level in
                        Text(level.rawValue).tag(level)
                    }
                }
                
                Text(activityDescription)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Section(header: Text("Calculated Stats")) {
                HStack {
                    Text("BMR")
                    Spacer()
                    Text(String(format: "%.0f cal", viewModel.profile.bmr))
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("TDEE")
                    Spacer()
                    Text(String(format: "%.0f cal", viewModel.profile.tdee))
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("BMI")
                    Spacer()
                    Text(String(format: "%.1f (%@)", viewModel.bmi, viewModel.bmiCategory))
                        .foregroundColor(.secondary)
                }
            }
        }
        .navigationTitle("Edit Profile")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancel") {
                    dismiss()
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Save") {
                    saveProfile()
                    dismiss()
                }
                .fontWeight(.bold)
            }
        }
        .onAppear {
            loadProfileData()
        }
    }
    
    private var activityDescription: String {
        switch selectedActivity {
        case .sedentary:
            return "Little or no exercise"
        case .lightlyActive:
            return "Light exercise 1-3 days/week"
        case .moderatelyActive:
            return "Moderate exercise 3-5 days/week"
        case .veryActive:
            return "Hard exercise 6-7 days/week"
        case .extremelyActive:
            return "Very hard exercise, physical job"
        }
    }
    
    private func loadProfileData() {
        name = viewModel.profile.name
        age = String(viewModel.profile.age)
        height = String(viewModel.profile.heightCm)
        currentWeight = String(viewModel.profile.currentWeightKg)
        targetWeight = String(viewModel.profile.targetWeightKg)
        targetDate = viewModel.profile.targetDate
        selectedGender = viewModel.profile.gender
        selectedActivity = viewModel.profile.activityLevel
    }
    
    private func saveProfile() {
        var updatedProfile = viewModel.profile
        updatedProfile.name = name
        updatedProfile.age = Int(age) ?? 30
        updatedProfile.heightCm = Double(height) ?? 175
        updatedProfile.currentWeightKg = Double(currentWeight) ?? 80
        updatedProfile.targetWeightKg = Double(targetWeight) ?? 70
        updatedProfile.targetDate = targetDate
        updatedProfile.gender = selectedGender
        updatedProfile.activityLevel = selectedActivity
        
        viewModel.profile = updatedProfile
    }
}

// MARK: - Preview

struct ProfileEditView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            ProfileEditView(viewModel: ProfileViewModel())
        }
    }
}
