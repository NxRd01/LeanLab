//
//  WeightEntrySheet.swift
//  LeanLab
//
//  Sheet for logging new weight entry
//

import SwiftUI

struct WeightEntrySheet: View {
    @ObservedObject var viewModel: ProfileViewModel
    @Binding var isPresented: Bool
    
    @State private var weight: String = ""
    @State private var bodyFat: String = ""
    @State private var notes: String = ""
    @State private var date: Date = Date()
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Weight")) {
                    HStack {
                        TextField("Weight", text: $weight)
                            .keyboardType(.decimalPad)
                            .font(.title)
                        Text("kg")
                            .font(.title2)
                            .foregroundColor(.secondary)
                    }
                    
                    if let current = Double(weight), current > 0 {
                        let change = current - viewModel.profile.currentWeightKg
                        HStack {
                            Text("Change from last:")
                            Spacer()
                            Text(String(format: "%+.2f kg", change))
                                .foregroundColor(change <= 0 ? .green : .red)
                                .fontWeight(.semibold)
                        }
                        .font(.subheadline)
                    }
                }
                
                Section(header: Text("Optional")) {
                    HStack {
                        TextField("Body Fat %", text: $bodyFat)
                            .keyboardType(.decimalPad)
                        Text("%")
                            .foregroundColor(.secondary)
                    }
                    
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                    
                    TextField("Notes", text: $notes)
                }
                
                if !viewModel.weightEntries.isEmpty {
                    Section(header: Text("Last Entry")) {
                        if let last = viewModel.weightEntries.first {
                            HStack {
                                Text(formatDate(last.date))
                                Spacer()
                                Text(String(format: "%.2f kg", last.weightKg))
                                    .fontWeight(.semibold)
                            }
                            .foregroundColor(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Log Weight")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        isPresented = false
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveEntry()
                    }
                    .fontWeight(.bold)
                    .disabled(!isValidWeight)
                }
            }
        }
    }
    
    private var isValidWeight: Bool {
        guard let w = Double(weight) else { return false }
        return w > 20 && w < 500 // Reasonable weight range
    }
    
    private func saveEntry() {
        guard let weightKg = Double(weight) else { return }
        
        let bodyFatPct = Double(bodyFat)
        let noteText = notes.isEmpty ? nil : notes
        
        viewModel.addWeightEntry(
            weightKg: weightKg,
            bodyFat: bodyFatPct,
            notes: noteText
        )
        
        viewModel.updateWeight(weightKg)
        isPresented = false
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
}

// MARK: - Preview

struct WeightEntrySheet_Previews: PreviewProvider {
    static var previews: some View {
        WeightEntrySheet(viewModel: ProfileViewModel(), isPresented: .constant(true))
    }
}
