//
//  ContentView.swift
//  GymBuddy
//
//  Created by AJ Pauga on 12/12/25.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            ProgramListView()
                .tabItem {
                    Label("Programs", systemImage: "list.bullet.clipboard")
                }
            ExerciseListView()
                .tabItem {
                    Label("Exercises", systemImage: "dumbbell")
                }
        }
    }
}

#Preview {
    ContentView()
}
