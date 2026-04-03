//
//  BibleService.swift
//  Renew-U
//
//  Created by Fred Dongho on 6/12/25.
//

import Foundation

final class BibleService {
    static let shared = BibleService()
    private init() {}

    private var bibleText: String?
    private var isLoaded = false

    /// Full NIV text after `loadBible()` (for AI context). Returns `nil` if not loaded.
    func fullBibleText() -> String? {
        if bibleText == nil { loadBible() }
        return bibleText
    }

    // Load Bible from bundle
    func loadBible() {
        guard !isLoaded else { return }

        // First try to load from app bundle
        if let url = Bundle.main.url(forResource: "Holy Bible (NIV)", withExtension: "txt"),
           let content = try? String(contentsOf: url, encoding: .utf8) {
            bibleText = content
            isLoaded = true
            print("✅ Bible loaded from bundle: \(content.count) characters")
            return
        }

        // Fallback: try to load from Downloads (for development; only on macOS)
#if os(macOS)
        let downloadsPath = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Downloads")
            .appendingPathComponent("Holy Bible (NIV).txt")

        if let content = try? String(contentsOf: downloadsPath, encoding: .utf8) {
            bibleText = content
            isLoaded = true
            print("✅ Bible loaded from Downloads: \(content.count) characters")
            return
        }
#endif

        print("⚠️ Could not load Bible text file")
    }

    // Search for verses containing specific keywords
    func searchVerses(query: String, limit: Int = 10) -> [BibleVerse] {
        guard let text = bibleText else {
            loadBible()
            guard let text = bibleText else { return [] }
            return [] // ensure guard always exits
        }

        let lines = text.components(separatedBy: .newlines)
        var results: [BibleVerse] = []
        let searchTerms = query.lowercased().components(separatedBy: .whitespaces)

        var currentBook = ""
        
        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)

            // Detect book names (usually standalone lines)
            if trimmed.count > 0 && trimmed.count < 30 && !trimmed.contains("→") {
                if isLikelyBookName(trimmed) {
                    currentBook = trimmed
                }
            }

            // Search for matching verses
            let lowerLine = trimmed.lowercased()
            let matchCount = searchTerms.filter { lowerLine.contains($0) }.count

            if matchCount > 0 && trimmed.count > 20 {
                // Try to parse reference (e.g. Matthew 6:33 Seek first...)
                let components = trimmed.components(separatedBy: " ")
                var reference = currentBook
                var textOnly = trimmed
                var book = currentBook
                if components.count >= 2, let colonRange = components[1].range(of: ":") {
                    // Format: Book Chapter:Verse ...
                    book = components[0]
                    reference = components[0] + " " + components[1]
                    textOnly = components.dropFirst(2).joined(separator: " ")
                }
                let verse = BibleVerse(
                    text: textOnly,
                    reference: reference,
                    book: book
                )
                results.append(verse)
                if results.count >= limit {
                    break
                }
            }
        }
        // Deduplicate by verse text
        var uniqueTexts = Set<String>()
        let dedupedResults = results.filter { verse in
            if uniqueTexts.contains(verse.text) {
                return false
            } else {
                uniqueTexts.insert(verse.text)
                return true
            }
        }
        return dedupedResults
    }

    // Get verses for comfort-related topics
    func getComfortVerses(for emotion: String) -> [BibleVerse] {
        let comfortKeywords: [String: [String]] = [
            "anxiety": ["anxious", "worry", "fear", "peace", "trouble"],
            "sadness": ["comfort", "brokenhearted", "mourn", "hope", "joy"],
            "fear": ["afraid", "courage", "strong", "fear not", "do not fear"],
            "loneliness": ["alone", "with you", "forsake", "leave you"],
            "strength": ["strength", "power", "courage", "weak", "strong"],
            "hope": ["hope", "future", "plans", "prosper"],
            "peace": ["peace", "rest", "calm", "still"],
            "love": ["love", "loved", "beloved"],
            "forgiveness": ["forgive", "mercy", "grace", "sin"],
            "guidance": ["path", "way", "guide", "lead", "direct"]
        ]

        // Find best matching keywords
        let emotionLower = emotion.lowercased()
        var searchQuery = emotion

        for (key, keywords) in comfortKeywords {
            if emotionLower.contains(key) {
                searchQuery = keywords.joined(separator: " ")
                break
            }
        }

        return searchVerses(query: searchQuery, limit: 5)
    }

    // Get daily verse (random meaningful verse)
    func getDailyVerse() -> BibleVerse {
        let meaningfulQueries = [
            "love", "hope", "faith", "peace", "joy",
            "strength", "trust", "grace", "mercy", "salvation"
        ]

        let randomQuery = meaningfulQueries.randomElement() ?? "love"
        let verses = searchVerses(query: randomQuery, limit: 20)

        return verses.randomElement() ?? BibleVerse(
            text: "For I know the plans I have for you, declares the Lord, plans to prosper you and not to harm you, plans to give you hope and a future.",
            reference: "Jeremiah 29:11",
            book: "Jeremiah"
        )
    }

    // Check if a line is likely a book name
    private func isLikelyBookName(_ text: String) -> Bool {
        let bookNames = [
            "Genesis", "Exodus", "Leviticus", "Numbers", "Deuteronomy",
            "Joshua", "Judges", "Ruth", "Samuel", "Kings", "Chronicles",
            "Ezra", "Nehemiah", "Esther", "Job", "Psalms", "Proverbs",
            "Ecclesiastes", "Song of Solomon", "Isaiah", "Jeremiah",
            "Lamentations", "Ezekiel", "Daniel", "Hosea", "Joel",
            "Matthew", "Mark", "Luke", "John", "Acts", "Romans",
            "Corinthians", "Galatians", "Ephesians", "Philippians",
            "Colossians", "Thessalonians", "Timothy", "Titus",
            "Philemon", "Hebrews", "James", "Peter", "Jude", "Revelation"
        ]

        return bookNames.contains { text.contains($0) }
    }

    // Get verse by reference (e.g., "John 3:16")
    func getVerseByReference(_ reference: String) -> BibleVerse? {
        guard let text = bibleText else {
            loadBible()
            guard let text = bibleText else { return nil }
            return nil // ensure guard always exits
        }

        let lines = text.components(separatedBy: .newlines)
        let searchRef = reference.lowercased()

        for line in lines {
            if line.lowercased().contains(searchRef) && line.count > 20 {
                return BibleVerse(
                    text: line.trimmingCharacters(in: .whitespaces),
                    reference: reference,
                    book: reference.components(separatedBy: .whitespaces).first ?? ""
                )
            }
        }

        return nil
    }
}
