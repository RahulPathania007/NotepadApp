//
//  NoteDTO.swift
//  FirstNoteApp
//

import Foundation

struct NoteDTO: Codable {
    let id: UUID
    let title: String
    let content: String
    let createdAt: Date
    let updatedAt: Date
    
    init(from note: Note) {
        self.id = note.id
        self.title = note.title
        self.content = note.content
        self.createdAt = note.createdAt
        self.updatedAt = note.updatedAt
    }
}
