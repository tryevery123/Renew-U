//
//  PersistenceService.swift
//  Renew-U
//
//  Created by Fred Dongho on 6/12/25.
//

import Foundation
import SwiftData

final class PersistenceService {
    static let shared = PersistenceService()

    let container: ModelContainer

    private init() {
        do {
            container = try ModelContainer(for: JournalEntryModel.self)
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }

    @MainActor
    func fetchAllEntries() -> [JournalEntryModel] {
        let context = container.mainContext
        let descriptor = FetchDescriptor<JournalEntryModel>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )

        do {
            return try context.fetch(descriptor)
        } catch {
            print("Error fetching entries: \(error)")
            return []
        }
    }

    @MainActor
    func addEntry(mood: String, text: String, aiResponse: String? = nil) {
        let context = container.mainContext
        let entry = JournalEntryModel(mood: mood, text: text, aiResponse: aiResponse)
        context.insert(entry)

        do {
            try context.save()
        } catch {
            print("Error saving entry: \(error)")
        }
    }

    @MainActor
    func deleteEntry(_ entry: JournalEntryModel) {
        let context = container.mainContext
        context.delete(entry)

        do {
            try context.save()
        } catch {
            print("Error deleting entry: \(error)")
        }
    }

    @MainActor
    func updateEntry(_ entry: JournalEntryModel) {
        let context = container.mainContext

        do {
            try context.save()
        } catch {
            print("Error updating entry: \(error)")
        }
    }
}
