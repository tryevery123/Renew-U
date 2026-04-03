//
//  HomeView.swift
//  Renew-U
//
//  Created by Fred Dongho on 6/12/25.
//

import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    @Environment(\.colorScheme) private var colorScheme
    @Binding var memorizingVerse: (verse: String, reference: String)?

    private var backgroundColor: Color {
        colorScheme == .dark ? Color.black : Color.white
    }

    private var cardBackground: Color {
        colorScheme == .dark ? Color(white: 0.15) : Color(.systemBackground)
    }

    private var textColor: Color {
        colorScheme == .dark ? .white : .primary
    }

    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(hex: "F5F6FA"),
                    Color(hex: "E0E1DD")
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 28) {
                    // Logo
                    LogoView()

                    // Daily Verse
                    DailyVerseCard(verse: viewModel.dailyVerse)

                    // Search Bar
                    SearchSection(viewModel: viewModel)

                    // Search Results
                    if viewModel.isLoading {
                        ProgressView()
                            .padding()
                    } else if !viewModel.searchResults.isEmpty {
                        ForEach(viewModel.searchResults) { result in
                            GuidanceCard(
                                commandment: result.title,
                                scripture: result.verse.text,
                                reference: result.verse.reference
                            )
                            .transition(.opacity.combined(with: .move(edge: .bottom)))
                        }
                    } else if !viewModel.currentInquiry.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        Text("No specific guidance found. Try being more specific about how you're feeling.")
                            .foregroundColor(.gray)
                            .padding()
                    }

                    // Calming Image
                    InspirationSection()

                    // Memorization Feature
                    if let verse = memorizingVerse {
                        MemorizingVerseCard(verse: verse)
                    }
                }
                .padding(.vertical)
            }
        }
    }
}

// MARK: - Daily Verse Card
struct DailyVerseCard: View {
    let verse: BibleVerse

    var displayText: String {
        if verse.text.count > 180 {
            let index = verse.text.index(verse.text.startIndex, offsetBy: 180)
            return "\(verse.text[..<index])..."
        } else {
            return verse.text
        }
    }

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "book.circle.fill")
                    .foregroundColor(Color(hex: "5b7f9c"))
                Text("Daily Reflection")
                    .font(.headline)
                    .foregroundColor(Color(hex: "3b5f7c"))
            }
            VStack(spacing: 8) {
                Text("\"\(displayText)\"")
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundColor(Color(hex: "2c3e50"))
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(LinearGradient(
                                gradient: Gradient(colors: [
                                    Color(hex: "f8f9fa"),
                                    Color(hex: "e9ecef")
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ))
                            .shadow(color: Color.black.opacity(0.05), radius: 3, x: 0, y: 2)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(LinearGradient(
                                gradient: Gradient(colors: [
                                    Color(hex: "dee2e6"),
                                    Color(hex: "adb5bd")
                                ]),
                                startPoint: .leading, endPoint: .trailing
                            ), lineWidth: 1)
                    )
                // Reference shown below
                if !verse.reference.isEmpty {
                    Text(verse.reference)
                        .font(.subheadline)
                        .foregroundColor(Color(hex: "536878"))
                        .padding(.top, 2)
                }
                if !verse.book.isEmpty {
                    Text(verse.book)
                        .font(.caption)
                        .foregroundColor(Color(hex: "8d99ae"))
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.7))
                .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(LinearGradient(
                    gradient: Gradient(colors: [
                        Color(hex: "3b5f7c").opacity(0.1),
                        Color(hex: "5b7f9c").opacity(0.05)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ), lineWidth: 1)
        )
        .padding(.horizontal)
    }
}

// MARK: - Search Section
struct SearchSection: View {
    @ObservedObject var viewModel: HomeViewModel
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 8) {
                Image(systemName: "heart.text.square.fill")
                    .foregroundColor(Color(hex: "9c3b5f"))
                Text("How can we bring you comfort today?")
                    .font(.headline)
                    .foregroundColor(Color(hex: "3b5f7c"))
            }

            TextField("Type your feelings or needs...", text: $viewModel.currentInquiry)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .colorScheme(colorScheme == .dark ? .dark : .light)
                .padding(.horizontal)

            Button(action: { viewModel.searchScriptures() }) {
                Text("Find Comfort")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(LinearGradient(
                        gradient: Gradient(colors: [
                            Color(hex: "3b5f7c"),
                            Color(hex: "5b7f9c")
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .foregroundColor(DesignSystem.card)
                    .cornerRadius(10)
                    .shadow(color: Color(hex: "3b5f7c").opacity(0.3), radius: 5, x: 0, y: 2)
            }
            .padding(.horizontal)
            .disabled(viewModel.isLoading)
        }
    }
}

// MARK: - Inspiration Section
struct InspirationSection: View {
    @Environment(\.colorScheme) private var colorScheme

    private var cardBackground: Color {
        colorScheme == .dark ? DesignSystem.background : DesignSystem.card
    }

    private var textColor: Color {
        colorScheme == .dark ? .white : .primary
    }

    var body: some View {
        VStack(spacing: 16) {
            Image("CalmingImage")
                .resizable()
                .scaledToFit()
                .cornerRadius(15)
                .shadow(radius: 5)
                .padding(.horizontal)

            VStack(spacing: 8) {
                Text("Be transformed by the renewing of your mind.")
                    .font(.title3)
                    .fontWeight(.medium)
                    .italic()
                    .multilineTextAlignment(.center)
                    .foregroundColor(textColor)

                Text("- Romans 12:2")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(cardBackground.opacity(0.9))
            .cornerRadius(10)
            .shadow(color: colorScheme == .dark ? .clear : .gray.opacity(0.3), radius: 5)
            .padding(.horizontal)
        }
        .padding(.top, 20)
    }
}

// MARK: - Memorizing Verse Card
struct MemorizingVerseCard: View {
    let verse: (verse: String, reference: String)

    var body: some View {
        VStack(spacing: 16) {
            Text("Memorizing Verse")
                .font(.title2)
                .fontWeight(.bold)
                .padding(.horizontal)

            Text(verse.verse)
                .font(.body)
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(10)
                .padding(.horizontal)

            Text(verse.reference)
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}
