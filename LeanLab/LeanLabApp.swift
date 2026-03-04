//
//  LeanLabApp.swift
//  LeanLab
//
//  Main app entry point
//

import SwiftUI

@main
struct LeanLabApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

// MARK: - Content View

struct ContentView: View {
    var body: some View {
        DashboardView()
    }
}

// MARK: - Preview

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
