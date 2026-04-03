//
//  HomeViewModel.swift
//  Renew-U
//
//  Created by Fred Dongho on 6/12/25.
//

import Foundation
import SwiftUI

@MainActor
class HomeViewModel: ObservableObject {
    @Published var currentInquiry: String = ""
    @Published var searchResults: [SearchResult] = []
    @Published var dailyVerse: BibleVerse
    @Published var isLoading = false

    init() {
        // Load Bible on initialization
        BibleService.shared.loadBible()

        // Get daily verse
        self.dailyVerse = BibleService.shared.getDailyVerse()
    }

    func searchScriptures() {
        let input = currentInquiry.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !input.isEmpty else { return }

        isLoading = true
        searchResults = []

        // First try to find category match
        if let category = EmotionCategory.findCategory(for: input) {
            // Use BibleService to get relevant verses
            let verses = BibleService.shared.getComfortVerses(for: input)

            if !verses.isEmpty {
                searchResults = verses.map { verse in
                    SearchResult(title: category.name, verse: verse, relevanceScore: 1.0)
                }
            } else {
                // Fall back to category default verses
                searchResults = category.defaultVerses.map { verse in
                    SearchResult(title: category.name, verse: verse, relevanceScore: 0.8)
                }
            }
            isLoading = false
        } else {
            // Use AI to find relevant verses
            AIService.shared.findRelevantVerses(for: input) { [weak self] result in
                DispatchQueue.main.async {
                    self?.isLoading = false
                    switch result {
                    case .success(let verses):
                        self?.searchResults = verses.map { verse in
                            SearchResult(title: "Comfort for You", verse: verse, relevanceScore: 0.9)
                        }
                    case .failure:
                        let fallback = BibleService.shared.searchVerses(query: input, limit: 5)
                        if !fallback.isEmpty {
                            self?.searchResults = fallback.map { verse in
                                SearchResult(title: "Comfort for You", verse: verse, relevanceScore: 0.6)
                            }
                        } else {
                            let comfort = BibleService.shared.getComfortVerses(for: input)
                            if !comfort.isEmpty {
                                self?.searchResults = comfort.map { verse in
                                    SearchResult(title: "Comfort for You", verse: verse, relevanceScore: 0.55)
                                }
                            } else {
                                let defaultVerse = BibleVerse(
                                    text: "The Lord appeared to us in the past, saying: 'I have loved you with an everlasting love; I have drawn you with unfailing kindness.'",
                                    reference: "Jeremiah 31:3",
                                    book: "Jeremiah"
                                )
                                self?.searchResults = [SearchResult(title: "You Are Deeply Loved", verse: defaultVerse, relevanceScore: 0.5)]
                            }
                        }
                    }
                }
            }
        }
    }

    func refreshDailyVerse() {
        dailyVerse = BibleService.shared.getDailyVerse()
    }
}
