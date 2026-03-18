//
//  LocalDataSource.swift
//  FirstNoteApp
//

import Foundation
import SwiftData

protocol LocalDataSourceProtocol {
    func fetchNotes() async throws -> [Note]
    func fetchNote(id: UUID) async throws -> Note?
    func saveNote(_ note: Note) async throws
    func deleteNote(_ note: Note) async throws
    func updateNoteSyncState(id: UUID, state: SyncState) async throws
}

@ModelActor
actor LocalDataSource: LocalDataSourceProtocol {
    func fetchNotes() async throws -> [Note] {
        let descriptor = FetchDescriptor<Note>(
            sortBy: [SortDescriptor(\.updatedAt, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }
    
    func fetchNote(id: UUID) async throws -> Note? {
        let descriptor = FetchDescriptor<Note>(
            predicate: #Predicate { $0.id == id }
        )
        return try modelContext.fetch(descriptor).first
    }
    
    func saveNote(_ note: Note) async throws {
        modelContext.insert(note)
        try modelContext.save()
    }
    
    func deleteNote(_ note: Note) async throws {
        modelContext.delete(note)
        try modelContext.save()
    }
    
    func updateNoteSyncState(id: UUID, state: SyncState) async throws {
        guard let note = try await fetchNote(id: id) else { return }
        note.state = state
        try modelContext.save()
    }
}
