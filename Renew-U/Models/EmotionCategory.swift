//
//  EmotionCategory.swift
//  Renew-U
//
//  Created by Fred Dongho on 6/12/25.
//

import Foundation

struct EmotionCategory: Identifiable {
    let id = UUID()
    let name: String
    let keywords: [String]
    let defaultVerses: [BibleVerse]

    static let categories: [EmotionCategory] = [
        EmotionCategory(
            name: "Peace and Comfort",
            keywords: ["anxious", "anxiety", "worry", "worried", "fear", "afraid", "stressed", "overwhelmed"],
            defaultVerses: [
                BibleVerse(
                    text: "Do not be anxious about anything, but in every situation, by prayer and petition, with thanksgiving, present your requests to God. And the peace of God, which transcends all understanding, will guard your hearts and your minds in Christ Jesus.",
                    reference: "Philippians 4:6-7",
                    book: "Philippians"
                )
            ]
        ),
        EmotionCategory(
            name: "Hope and Encouragement",
            keywords: ["depressed", "depression", "sad", "weary", "tired", "hopeless", "down", "blue"],
            defaultVerses: [
                BibleVerse(
                    text: "The Lord is close to the brokenhearted and saves those who are crushed in spirit.",
                    reference: "Psalm 34:18",
                    book: "Psalms"
                )
            ]
        ),
        EmotionCategory(
            name: "Strength and Courage",
            keywords: ["weak", "strong", "courage", "persevere", "endure", "strength"],
            defaultVerses: [
                BibleVerse(
                    text: "I can do all this through him who gives me strength.",
                    reference: "Philippians 4:13",
                    book: "Philippians"
                )
            ]
        ),
        EmotionCategory(
            name: "Love and Belonging",
            keywords: ["lonely", "alone", "isolated", "abandoned", "rejected", "unwanted"],
            defaultVerses: [
                BibleVerse(
                    text: "The Lord himself goes before you and will be with you; he will never leave you nor forsake you. Do not be afraid; do not be discouraged.",
                    reference: "Deuteronomy 31:8",
                    book: "Deuteronomy"
                )
            ]
        ),
        EmotionCategory(
            name: "Forgiveness and Mercy",
            keywords: ["guilt", "guilty", "shame", "ashamed", "regret", "remorse"],
            defaultVerses: [
                BibleVerse(
                    text: "If we confess our sins, he is faithful and just and will forgive us our sins and purify us from all unrighteousness.",
                    reference: "1 John 1:9",
                    book: "1 John"
                )
            ]
        )
    ]

    static func findCategory(for text: String) -> EmotionCategory? {
        let lowercased = text.lowercased()
        return categories.first { category in
            category.keywords.contains { lowercased.contains($0) }
        }
    }
}
