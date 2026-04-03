//
//  JournalEntryModel.swift
//  Renew-U
//
//  Created by Fred Dongho on 6/12/25.
//

import Foundation
import SwiftData

@Model
final class JournalEntryModel {
    var id: UUID
    var date: Date
    var mood: String
    var text: String
    var aiResponse: String?

    init(id: UUID = UUID(), date: Date = Date(), mood: String, text: String, aiResponse: String? = nil) {
        self.id = id
        self.date = date
        self.mood = mood
        self.text = text
        self.aiResponse = aiResponse
    }
}
