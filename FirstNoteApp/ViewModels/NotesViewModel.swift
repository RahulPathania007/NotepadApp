//
//  NotesViewModel.swift
//  FirstNoteApp
//

import Foundation
import SwiftUI

enum SortOption: String, CaseIterable {
    case date = "Date"
    case title = "Title"
}

@MainActor
final class NotesViewModel: ObservableObject {
    @Published var notes: [Note] = []
    @Published var searchText = ""
    @Published var sortOption: SortOption = .title
    @Published var isRefreshing = false
    @Published var errorMessage: String?
    
    private let repository: NoteRepositoryProtocol
    private let networkMonitor: NetworkMonitor
    
    init(repository: NoteRepositoryProtocol, networkMonitor: NetworkMonitor) {
        self.repository = repository
        self.networkMonitor = networkMonitor
        
        Task {
            await loadNotes()
            await observeNetworkChanges()
        }
    }
    
    var filteredAndSortedNotes: [Note] {
        var filtered = notes
        
        if !searchText.isEmpty {
            filtered = filtered.filter {
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                $0.content.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        switch sortOption {
        case .date:
            return filtered.sorted { $0.updatedAt > $1.updatedAt }
        case .title:
            return filtered.sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        }
    }
    
    func loadNotes() async {
        do {
            notes = try await repository.fetchNotes()
        } catch {
            errorMessage = "Failed to load notes: \(error.localizedDescription)"
        }
    }
    
    func createNote(title: String, content: String) async {
        do {
            _ = try await repository.createNote(title: title, content: content)
            await loadNotes()
        } catch {
            errorMessage = "Failed to create note: \(error.localizedDescription)"
        }
    }
    
    func updateNote(_ note: Note, title: String, content: String) async {
        do {
            try await repository.updateNote(note, title: title, content: content)
            await loadNotes()
        } catch {
            errorMessage = "Failed to update note: \(error.localizedDescription)"
        }
    }
    
    func deleteNote(_ note: Note) async {
        do {
            try await repository.deleteNote(note)
            await loadNotes()
        } catch {
            errorMessage = "Failed to delete note: \(error.localizedDescription)"
        }
    }
    
    func refresh() async {
        isRefreshing = true
        do {
            try await repository.syncNotes()
            await loadNotes()
        } catch {
            errorMessage = "Sync failed: \(error.localizedDescription)"
        }
        isRefreshing = false
    }
    
    func retryFailedUploads() async {
        do {
            try await repository.retryFailedUploads()
            await loadNotes()
        } catch {
            errorMessage = "Retry failed: \(error.localizedDescription)"
        }
    }
    
    func cancelUpload(noteId: UUID) async {
        do {
            try await repository.cancelUpload(noteId: noteId)
            await loadNotes()
        } catch {
            errorMessage = "Cancel failed: \(error.localizedDescription)"
        }
    }
    
    private func observeNetworkChanges() async {
        for await isConnected in networkMonitor.$isConnected.values {
            if isConnected {
                // Auto-sync when network is restored
                try? await repository.syncNotes()
                await loadNotes()
            }
        }
    }
}
