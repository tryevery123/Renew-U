//
//  ExploreView.swift
//  Renew-U
//
//  Created by Fred Dongho on 6/12/25.
//

import SwiftUI

struct ExploreView: View {
    @StateObject private var viewModel = ExploreViewModel()
    @Environment(\.colorScheme) private var colorScheme
    @Binding var memorizingVerse: (verse: String, reference: String)?

    private var cardBackground: Color {
        colorScheme == .dark ? DesignSystem.background : DesignSystem.card
    }

    private var textColor: Color {
        colorScheme == .dark ? .white : .primary
    }

    var body: some View {
        ZStack {
            // Background
            DesignSystem.background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(DesignSystem.textSecondary)
                    TextField("Search themes...", text: $viewModel.searchText)
                        .textFieldStyle(PlainTextFieldStyle())
                        .accentColor(DesignSystem.primary)

                    if !viewModel.searchText.isEmpty {
                        Button(action: { viewModel.searchText = "" }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(DesignSystem.textSecondary)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding()
                .background(DesignSystem.card)
                .cornerRadius(DesignSystem.cardRadius)
                .padding(.horizontal)
                .padding(.top, 8)

                // Theme Grid
                ScrollView {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 12)], spacing: 12) {
                        ForEach(viewModel.filteredThemes, id: \.self) { theme in
                            ThemeGridItem(
                                theme: theme,
                                isSelected: viewModel.selectedTheme == theme,
                                action: { viewModel.selectedTheme = theme }
                            )
                        }
                    }
                    .padding()
                }
            }

            // Verse Modal
            if let theme = viewModel.selectedTheme, let verses = viewModel.versesByTheme[theme] {
                Color.black.opacity(0.4)
                    .edgesIgnoringSafeArea(.all)
                    .onTapGesture {
                        viewModel.selectedTheme = nil
                    }

                VStack(spacing: 0) {
                    // Draggable Handle
                    Capsule()
                        .fill(Color.gray.opacity(0.4))
                        .frame(width: 40, height: 5)
                        .padding(.top, 8)

                    // Header
                    HStack {
                        Text(theme)
                            .font(DesignSystem.heading(20))
                            .padding()
                        Spacer()
                        Button(action: { viewModel.selectedTheme = nil }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.title2)
                                .foregroundColor(DesignSystem.textSecondary)
                        }
                        .padding()
                    }

                    // Verses List
                    ScrollView {
                        VStack(spacing: 16) {
                            ForEach(verses) { verse in
                                VerseListItem(
                                    verse: verse.text,
                                    reference: verse.reference,
                                    action: {
                                        viewModel.selectVerse(verse)
                                    }
                                )
                            }
                        }
                        .padding()
                    }
                }
                .frame(maxHeight: UIScreen.main.bounds.height * 0.7)
                .background(DesignSystem.background)
                .cornerRadius(20, corners: [.topLeft, .topRight])
                .transition(.move(edge: .bottom))
                .animation(.spring(), value: viewModel.selectedTheme != nil)
                .edgesIgnoringSafeArea(.bottom)
            }
        }
        .sheet(isPresented: $viewModel.showingVerseModal) {
            if let verse = viewModel.selectedVerse {
                VerseDetailView(
                    verse: verse.text,
                    reference: verse.reference,
                    isPresented: $viewModel.showingVerseModal,
                    onMemorize: {
                        memorizingVerse = (verse: verse.text, reference: verse.reference)
                        viewModel.showingVerseModal = false
                    }
                )
            }
        }
    }
}

// MARK: - Theme Grid Item
struct ThemeGridItem: View {
    let theme: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(theme)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(isSelected ? .white : DesignSystem.textPrimary)
                .padding(12)
                .frame(maxWidth: .infinity, minHeight: 80)
                .background(
                    RoundedRectangle(cornerRadius: DesignSystem.cardRadius)
                        .fill(isSelected ? DesignSystem.primary : DesignSystem.card)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: DesignSystem.cardRadius)
                        .stroke(DesignSystem.primary.opacity(0.3), lineWidth: 1)
                )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Verse List Item
struct VerseListItem: View {
    let verse: String
    let reference: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                Text(verse)
                    .font(.body)
                    .foregroundColor(DesignSystem.textPrimary)
                    .multilineTextAlignment(.leading)

                Text(reference)
                    .font(.caption)
                    .foregroundColor(DesignSystem.primary)
                    .padding(.top, 4)
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(DesignSystem.card)
            .cornerRadius(DesignSystem.cardRadius)
        }
    }
}
