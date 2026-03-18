//
//  RemoteDataSource.swift
//  FirstNoteApp
//

import Foundation

protocol RemoteDataSourceProtocol {
    func uploadNote(_ note: NoteDTO) async throws -> NoteDTO
    func deleteNote(_ id: UUID) async throws
    func fetchNotes() async throws -> [NoteDTO]
}

actor RemoteDataSource: RemoteDataSourceProtocol {
    private let apiService: MockAPIService
    
    init(apiService: MockAPIService = MockAPIService()) {
        self.apiService = apiService
    }
    
    func uploadNote(_ note: NoteDTO) async throws -> NoteDTO {
        try await apiService.uploadNote(note)
    }
    
    func deleteNote(_ id: UUID) async throws {
        try await apiService.deleteNote(id)
    }
    
    func fetchNotes() async throws -> [NoteDTO] {
        try await apiService.fetchNotes()
    }
}
