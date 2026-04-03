//
//  ContentView.swift
//  Renew-U
//
//  Created by Fred Dongho on 6/12/25.
//

import SwiftUI

// MARK: - Main App View
struct ContentView: View {
    @State private var selectedTab = 0
    @State private var memorizingVerse: (verse: String, reference: String)? = nil

    @State private var streakCount: Int = UserDefaults.standard.integer(forKey: "streakCount")
    @State private var lastActiveDate: Date? = UserDefaults.standard.object(forKey: "lastActiveDate") as? Date

    var body: some View {
        TabView(selection: $selectedTab) {
            // Home Tab
            HomeView(memorizingVerse: $memorizingVerse)
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Home")
                }
                .tag(0)
                .accessibilityLabel("Home Tab")

            // Explore Tab
            ExploreView(memorizingVerse: $memorizingVerse)
                .tabItem {
                    Image(systemName: "book.fill")
                    Text("Explore")
                }
                .tag(1)
                .accessibilityLabel("Explore Tab")

            // Journal Tab
            JournalView()
                .tabItem {
                    Image(systemName: "pencil.and.ellipsis.rectangle")
                    Text("Journal")
                }
                .tag(2)
                .accessibilityLabel("Journal Tab")

            // Profile Tab
            ProfileView()
                .tabItem {
                    Image(systemName: "person.fill")
                    Text("Profile")
                }
                .tag(3)
                .accessibilityLabel("Profile Tab")
        }
        .accentColor(DesignSystem.primary)
        .onAppear {
            updateStreak()
            // Load Bible on app startup
            BibleService.shared.loadBible()
        }
    }

    private func updateStreak() {
        let today = Calendar.current.startOfDay(for: Date())
        if let last = lastActiveDate {
            if !Calendar.current.isDateInToday(last) {
                if Calendar.current.isDate(today, inSameDayAs: last.addingTimeInterval(60*60*24)) {
                    streakCount += 1
                } else {
                    streakCount = 1
                }
                UserDefaults.standard.set(today, forKey: "lastActiveDate")
                UserDefaults.standard.set(streakCount, forKey: "streakCount")
            }
        } else {
            streakCount = 1
            UserDefaults.standard.set(today, forKey: "lastActiveDate")
            UserDefaults.standard.set(streakCount, forKey: "streakCount")
        }
    }
}

#Preview {
    ContentView()
}
