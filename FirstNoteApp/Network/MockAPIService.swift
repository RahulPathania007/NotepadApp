//
//  MockAPIService.swift
//  FirstNoteApp
//

import Foundation

enum APIError: Error {
    case networkUnavailable
    case serverError
    case notFound
}

actor MockAPIService {
    private var remoteNotes: [UUID: NoteDTO] = [:]
    private let simulateDelay: Bool
    
    init(simulateDelay: Bool = true) {
        self.simulateDelay = simulateDelay
    }
    
    func uploadNote(_ note: NoteDTO) async throws -> NoteDTO {
        if simulateDelay {
            try await Task.sleep(nanoseconds: 1_000_000_000) // 1 second
        }
        
        // Simulate 10% failure rate
        if Int.random(in: 0..<10) == 0 {
            throw APIError.serverError
        }
        
        let updatedNote = note
        remoteNotes[note.id] = updatedNote
        return updatedNote
    }
    
    func deleteNote(_ id: UUID) async throws {
        if simulateDelay {
            try await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
        }
        
        guard remoteNotes[id] != nil else {
            throw APIError.notFound
        }
        
        remoteNotes.removeValue(forKey: id)
    }
    
    func fetchNotes() async throws -> [NoteDTO] {
        if simulateDelay {
            try await Task.sleep(nanoseconds: 1_000_000_000)
        }
        
        return Array(remoteNotes.values)
    }
    
    func fetchNote(_ id: UUID) async throws -> NoteDTO {
        if simulateDelay {
            try await Task.sleep(nanoseconds: 500_000_000)
        }
        
        guard let note = remoteNotes[id] else {
            throw APIError.notFound
        }
        
        return note
    }
}
