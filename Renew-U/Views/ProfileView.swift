//
//  ProfileView.swift
//  Renew-U
//
//  Created by Fred Dongho on 6/12/25.
//

import SwiftUI

struct ProfileView: View {
    @AppStorage("isDarkMode") private var isDarkMode = false

    var body: some View {
        ZStack {
            // Background
            DesignSystem.background
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 28) {
                    // Logo
                    LogoView()

                    // Profile Content
                    VStack(spacing: 20) {
                        Text("Settings")
                            .font(DesignSystem.heading(22))
                            .padding(.top)

                        // Theme Toggle
                        HStack {
                            Image(systemName: isDarkMode ? "moon.fill" : "sun.max.fill")
                                .foregroundColor(isDarkMode ? DesignSystem.primary : DesignSystem.accent)

                            Toggle(isOn: $isDarkMode) {
                                Text("Dark Mode")
                                    .font(DesignSystem.body)
                            }
                            .toggleStyle(SwitchToggleStyle(tint: DesignSystem.primary))
                        }
                        .padding()
                        .background(DesignSystem.card)
                        .cornerRadius(DesignSystem.cardRadius)
                        .shadow(color: DesignSystem.cardShadow, radius: 8)
                        .padding(.horizontal, DesignSystem.spacingM)

                        // App Info
                        VStack(spacing: 8) {
                            Text("Renew-U")
                                .font(DesignSystem.heading(18))

                            Text("Version 1.0.0")
                                .font(DesignSystem.caption)
                                .foregroundColor(DesignSystem.textSecondary)

                            Text("© 2025 Renew-U. All rights reserved.")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                                .padding(.top, 8)
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color(.systemBackground).opacity(0.7))
                        .cornerRadius(10)
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
        }
    }
}
