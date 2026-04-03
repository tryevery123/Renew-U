//
//  BibleVerse.swift
//  Renew-U
//
//  Created by Fred Dongho on 6/12/25.
//

import Foundation

struct BibleVerse: Identifiable, Codable, Hashable {
    let id: UUID
    let text: String
    let reference: String
    let book: String
    let chapter: Int?
    let verse: Int?

    init(id: UUID = UUID(), text: String, reference: String, book: String = "", chapter: Int? = nil, verse: Int? = nil) {
        self.id = id
        self.text = text
        self.reference = reference
        self.book = book
        self.chapter = chapter
        self.verse = verse
    }
}

struct SearchResult: Identifiable {
    let id = UUID()
    let title: String
    let verse: BibleVerse
    let relevanceScore: Double
}
