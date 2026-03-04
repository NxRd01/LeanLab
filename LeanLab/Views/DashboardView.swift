//
//  DashboardView.swift
//  LeanLab
//
//  Main dashboard showing calorie target and progress
//

import SwiftUI

struct DashboardView: View {
    @StateObject private var viewModel = ProfileViewModel()
    @State private var showingWeightEntry = false
    @State private var newWeight: String = ""
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Calorie Target Card
                    CalorieTargetCard(calorieTarget: viewModel.calorieTarget)
                    
                    // Progress Overview
                    ProgressCard(viewModel: viewModel)
                    
                    // Weight Progress
                    WeightProgressCard(viewModel: viewModel)
                    
                    // Quick Stats
                    QuickStatsCard(viewModel: viewModel)
                    
                    // Recent Weigh-ins
                    RecentWeighInsCard(entries: viewModel.weightEntries.prefix(5).map { $0 })
                }
                .padding()
            }
            .navigationTitle("Fat Loss Tracker")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink(destination: ProfileEditView(viewModel: viewModel)) {
                        Image(systemName: "person.circle")
                            .font(.title2)
                    }
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { showingWeightEntry = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(.green)
                    }
                }
            }
            .sheet(isPresented: $showingWeightEntry) {
                WeightEntrySheet(viewModel: viewModel, isPresented: $showingWeightEntry)
            }
        }
    }
}

// MARK: - Calorie Target Card

struct CalorieTargetCard: View {
    let calorieTarget: CalorieTarget
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Daily Calorie Target")
                .font(.headline)
                .foregroundColor(.secondary)
            
            Text(calorieTarget.formattedTarget)
                .font(.system(size: 64, weight: .bold, design: .rounded))
                .foregroundColor(.blue)
            
            Text("calories per day")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Divider()
            
            HStack(spacing: 30) {
                VStack {
                    Text("Maintenance")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(String(format: "%.0f", calorieTarget.maintenanceCalories))
                        .font(.title3)
                        .fontWeight(.semibold)
                }
                
                VStack {
                    Text("Deficit")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("-\(calorieTarget.formattedDeficit)")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(.orange)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
    }
}

// MARK: - Progress Card

struct ProgressCard: View {
    @ObservedObject var viewModel: ProfileViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Progress to Goal")
                    .font(.headline)
                Spacer()
                Text("\(Int(viewModel.progressPercentage))%")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.green)
            }
            
            // Progress Bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 20)
                    
                    RoundedRectangle(cornerRadius: 10)
                        .fill(LinearGradient(
                            colors: [.blue, .green],
                            startPoint: .leading,
                            endPoint: .trailing
                        ))
                        .frame(width: geometry.size.width * CGFloat(viewModel.progressPercentage / 100), height: 20)
                }
            }
            .frame(height: 20)
            
            HStack {
                VStack(alignment: .leading) {
                    Text("Current")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(String(format: "%.1f kg", viewModel.profile.currentWeightKg))
                        .font(.subheadline)
                        .fontWeight(.semibold)
                }
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    Text("Target")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(String(format: "%.1f kg", viewModel.profile.targetWeightKg))
                        .font(.subheadline)
                        .fontWeight(.semibold)
                }
            }
            
            if viewModel.isOnTrack {
                Label("On track to reach goal!", systemImage: "checkmark.circle.fill")
                    .font(.subheadline)
                    .foregroundColor(.green)
            } else {
                Label("Adjust calories to reach goal on time", systemImage: "exclamationmark.triangle.fill")
                    .font(.subheadline)
                    .foregroundColor(.orange)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
    }
}

// MARK: - Weight Progress Card

struct WeightProgressCard: View {
    @ObservedObject var viewModel: ProfileViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Weight Projection")
                .font(.headline)
            
            HStack {
                StatBox(
                    title: "Weekly Loss",
                    value: String(format: "%.2f kg", viewModel.weeklyLossProjection),
                    icon: "arrow.down.circle.fill",
                    color: .green
                )
                
                StatBox(
                    title: "To Lose",
                    value: String(format: "%.1f kg", viewModel.profile.weightToLoseKg),
                    icon: "target",
                    color: .orange
                )
            }
            
            HStack {
                StatBox(
                    title: "Days Left",
                    value: "\(viewModel.profile.daysUntilTarget)",
                    icon: "calendar",
                    color: .blue
                )
                
                StatBox(
                    title: "Projected Date",
                    value: formatDate(viewModel.projectedCompletionDate),
                    icon: "flag.checkered",
                    color: viewModel.isOnTrack ? .green : .orange
                )
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        return formatter.string(from: date)
    }
}

// MARK: - Quick Stats Card

struct QuickStatsCard: View {
    @ObservedObject var viewModel: ProfileViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Body Stats")
                .font(.headline)
            
            HStack {
                StatBox(
                    title: "BMI",
                    value: String(format: "%.1f", viewModel.bmi),
                    subtitle: viewModel.bmiCategory,
                    icon: "heart.fill",
                    color: bmiColor
                )
                
                StatBox(
                    title: "BMR",
                    value: String(format: "%.0f", viewModel.profile.bmr),
                    subtitle: "cal/day",
                    icon: "flame.fill",
                    color: .red
                )
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
    }
    
    private var bmiColor: Color {
        switch viewModel.bmi {
        case ..<18.5: return .blue
        case 18.5..<25: return .green
        case 25..<30: return .orange
        default: return .red
        }
    }
}

// MARK: - Stat Box

struct StatBox: View {
    let title: String
    let value: String
    var subtitle: String? = nil
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
            
            if let subtitle = subtitle {
                Text(subtitle)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }
}

// MARK: - Recent Weigh-ins

struct RecentWeighInsCard: View {
    let entries: [WeightEntry]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Weigh-ins")
                .font(.headline)
            
            if entries.isEmpty {
                Text("No weigh-ins yet. Tap + to add your first entry!")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding(.vertical, 20)
            } else {
                ForEach(entries) { entry in
                    HStack {
                        Text(formatDate(entry.date))
                            .font(.subheadline)
                        
                        Spacer()
                        
                        Text(String(format: "%.1f kg", entry.weightKg))
                            .font(.subheadline)
                            .fontWeight(.semibold)
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        return formatter.string(from: date)
    }
}

// MARK: - Preview

struct DashboardView_Previews: PreviewProvider {
    static var previews: some View {
        DashboardView()
    }
}
