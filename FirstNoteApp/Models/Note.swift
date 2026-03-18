//
//  Note.swift
//  FirstNoteApp
//

import Foundation
import SwiftData

@Model
final class Note {
    @Attribute(.unique) var id: UUID
    var title: String
    var content: String
    var createdAt: Date
    var updatedAt: Date
    var syncState: String // Stored as String for SwiftData compatibility
    var remoteUpdatedAt: Date?
    
    init(
        id: UUID = UUID(),
        title: String,
        content: String,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        syncState: SyncState = .pendingUpload,
        remoteUpdatedAt: Date? = nil
    ) {
        self.id = id
        self.title = title
        self.content = content
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.syncState = syncState.rawValue
        self.remoteUpdatedAt = remoteUpdatedAt
    }
    
    var state: SyncState {
        get { SyncState(rawValue: syncState) ?? .pendingUpload }
        set { syncState = newValue.rawValue }
    }
}

enum SyncState: String, Codable {
    case pendingUpload
    case uploading
    case uploaded
    case synced
    case waitingForNetwork
    case failed
    case cancelled
    case pendingDelete
    case deleting
}
