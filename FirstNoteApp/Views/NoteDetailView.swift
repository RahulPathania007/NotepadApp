//
//  NoteDetailView.swift
//  FirstNoteApp
//

import SwiftUI

struct NoteDetailView: View {
    let note: Note
    @ObservedObject var viewModel: NotesViewModel
    @State private var isEditing = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(note.title)
                    .font(.title)
                    .bold()
                
                Text(note.content)
                    .font(.body)
                
                Divider()
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Created: \(note.createdAt, style: .date)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text("Updated: \(note.updatedAt, style: .date)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    HStack {
                        Text("Status:")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        syncStatusText
                    }
                }
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Edit") {
                    isEditing = true
                }
            }
        }
        .sheet(isPresented: $isEditing) {
            NoteEditorView(viewModel: viewModel, note: note)
        }
    }
    
    private var syncStatusText: some View {
        Text(note.state.rawValue.capitalized)
            .font(.caption)
            .foregroundColor(statusColor)
    }
    
    private var statusColor: Color {
        switch note.state {
        case .synced: return .green
        case .uploading, .pendingUpload, .uploaded: return .blue
        case .waitingForNetwork: return .orange
        case .failed: return .red
        case .cancelled: return .gray
        case .pendingDelete, .deleting: return .purple
        }
    }
}
