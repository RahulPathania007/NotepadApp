//
//  NoteRepository.swift
//  FirstNoteApp
//

import Foundation
import SwiftData

protocol NoteRepositoryProtocol {
    func fetchNotes() async throws -> [Note]
    func createNote(title: String, content: String) async throws -> Note
    func updateNote(_ note: Note, title: String, content: String) async throws
    func deleteNote(_ note: Note) async throws
    func syncNotes() async throws
    func retryFailedUploads() async throws
    func cancelUpload(noteId: UUID) async throws
}

actor NoteRepository: NoteRepositoryProtocol {
    private let localDataSource: LocalDataSourceProtocol
    private let remoteDataSource: RemoteDataSourceProtocol
    private let networkMonitor: NetworkMonitor
    private var uploadTasks: [UUID: Task<Void, Never>] = [:]
    
    init(
        localDataSource: LocalDataSourceProtocol,
        remoteDataSource: RemoteDataSourceProtocol,
        networkMonitor: NetworkMonitor
    ) {
        self.localDataSource = localDataSource
        self.remoteDataSource = remoteDataSource
        self.networkMonitor = networkMonitor
    }
    
    func fetchNotes() async throws -> [Note] {
        try await localDataSource.fetchNotes()
    }
    
    func createNote(title: String, content: String) async throws -> Note {
        let note = Note(title: title, content: content)
        
        // Determine initial state based on network
        let isConnected = await networkMonitor.isConnected
        note.state = isConnected ? .pendingUpload : .waitingForNetwork
        
        try await localDataSource.saveNote(note)
        
        // Auto-upload if connected
        if isConnected {
            await startUpload(note: note)
        }
        return note
    }
    
    func updateNote(_ note: Note, title: String, content: String) async throws {
        note.title = title
        note.content = content
        note.updatedAt = Date()
        
        let isConnected = await networkMonitor.isConnected
        note.state = isConnected ? .pendingUpload : .waitingForNetwork
        
        try await localDataSource.saveNote(note)
        
        if isConnected {
            await startUpload(note: note)
        }
    }
    
    func deleteNote(_ note: Note) async throws {
        let isConnected = await networkMonitor.isConnected
        
        if note.state == .synced || note.state == .uploaded {
            note.state = .pendingDelete
            try await localDataSource.saveNote(note)
            
            if isConnected {
                await startDelete(note: note)
            }
        } else {
            // Not synced yet, just delete locally
            try await localDataSource.deleteNote(note)
        }
    }
    
    func syncNotes() async throws {
        let notes = try await localDataSource.fetchNotes()
        let isConnected = await networkMonitor.isConnected
        
        guard isConnected else {
            // Mark all pending as waiting
            for note in notes where note.state == .pendingUpload {
                try await localDataSource.updateNoteSyncState(id: note.id, state: .waitingForNetwork)
            }
            return
        }
        
        // Upload pending notes
        await withTaskGroup(of: Void.self) { group in
            for note in notes {
                if note.state == .pendingUpload || note.state == .waitingForNetwork || note.state == .failed {
                    group.addTask {
                        await self.startUpload(note: note)
                    }
                } else if note.state == .pendingDelete {
                    group.addTask {
                        await self.startDelete(note: note)
                    }
                }
            }
        }
    }
    
    func retryFailedUploads() async throws {
        let notes = try await localDataSource.fetchNotes()
        let failedNotes = notes.filter { $0.state == .failed }
        
        for note in failedNotes {
            await startUpload(note: note)
        }
    }
    
    func cancelUpload(noteId: UUID) async throws {
        if let task = uploadTasks[noteId] {
            task.cancel()
            uploadTasks.removeValue(forKey: noteId)
            try await localDataSource.updateNoteSyncState(id: noteId, state: .cancelled)
        }
    }
    
    // MARK: - Private Methods
    
    private func startUpload(note: Note) async {
        let task = Task {
            do {
                try await localDataSource.updateNoteSyncState(id: note.id, state: .uploading)
                
                let dto = NoteDTO(from: note)
                let uploadedNote = try await remoteDataSource.uploadNote(dto)
                
                guard !Task.isCancelled else {
                    try await localDataSource.updateNoteSyncState(id: note.id, state: .cancelled)
                    return
                }
                
                try await localDataSource.updateNoteSyncState(id: note.id, state: .uploaded)
                
                // Update remote timestamp
                if let localNote = try await localDataSource.fetchNote(id: note.id) {
                    localNote.remoteUpdatedAt = uploadedNote.updatedAt
                    localNote.state = .synced
                    try await localDataSource.saveNote(localNote)
                }
                
            } catch {
                guard !Task.isCancelled else {
                    try? await localDataSource.updateNoteSyncState(id: note.id, state: .cancelled)
                    return
                }
                
                let isConnected = await networkMonitor.isConnected
                let newState: SyncState = isConnected ? .failed : .waitingForNetwork
                try? await localDataSource.updateNoteSyncState(id: note.id, state: newState)
            }
        }
        
        uploadTasks[note.id] = task
        await task.value
        uploadTasks.removeValue(forKey: note.id)
    }
    
    private func startDelete(note: Note) async {
        do {
            try await localDataSource.updateNoteSyncState(id: note.id, state: .deleting)
            try await remoteDataSource.deleteNote(note.id)
            try await localDataSource.deleteNote(note)
        } catch {
            try? await localDataSource.updateNoteSyncState(id: note.id, state: .failed)
        }
    }
}
