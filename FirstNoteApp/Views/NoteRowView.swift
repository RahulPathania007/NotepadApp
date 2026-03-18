//
//  NoteRowView.swift
//  FirstNoteApp
//

import SwiftUI

struct NoteRowView: View {
    let note: Note
    @ObservedObject var viewModel: NotesViewModel
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(note.title)
                    .font(.headline)
                
                Text(note.content)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                
                Text(note.updatedAt, style: .date)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            syncStateView
        }
    }
    
    @ViewBuilder
    private var syncStateView: some View {
        switch note.state {
        case .synced:
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.green)
        case .uploading:
            HStack(spacing: 4) {
                ProgressView()
                    .scaleEffect(0.7)
                Button {
                    Task {
                        await viewModel.cancelUpload(noteId: note.id)
                    }
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                }
            }
        case .waitingForNetwork:
            Image(systemName: "wifi.slash")
                .foregroundColor(.orange)
        case .failed:
            Button {
                Task {
                    await viewModel.retryFailedUploads()
                }
            } label: {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundColor(.red)
            }
        case .pendingUpload, .uploaded:
            Image(systemName: "arrow.up.circle")
                .foregroundColor(.blue)
        case .cancelled:
            Image(systemName: "xmark.circle")
                .foregroundColor(.gray)
        case .pendingDelete, .deleting:
            ProgressView()
                .scaleEffect(0.7)
        }
    }
}
