//
//  NotesListView.swift
//  FirstNoteApp
//

import SwiftUI

struct NotesListView: View {
    @StateObject private var viewModel: NotesViewModel
    @StateObject private var networkMonitor: NetworkMonitor
    @State private var showingAddNote = false
    @State private var selectedNote: Note?
    
    init(viewModel: NotesViewModel, networkMonitor: NetworkMonitor) {
        _viewModel = StateObject(wrappedValue: viewModel)
        _networkMonitor = StateObject(wrappedValue: networkMonitor)
    }
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(viewModel.filteredAndSortedNotes) { note in
                    NavigationLink(value: note) {
                        NoteRowView(note: note, viewModel: viewModel)
                    }
                }
                .onDelete(perform: deleteNotes)
            }
            .navigationTitle("Notes")
            .navigationDestination(for: Note.self) { note in
                NoteDetailView(note: note, viewModel: viewModel)
            }
            .searchable(text: $viewModel.searchText, prompt: "Search notes")
            .refreshable {
                await viewModel.refresh()
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    networkStatusView
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Picker("Sort by", selection: $viewModel.sortOption) {
                            ForEach(SortOption.allCases, id: \.self) { option in
                                Text(option.rawValue).tag(option)
                            }
                        }
                    } label: {
                        Image(systemName: "arrow.up.arrow.down")
                    }
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddNote = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddNote) {
                NoteEditorView(viewModel: viewModel)
            }
            .alert("Error", isPresented: .constant(viewModel.errorMessage != nil)) {
                Button("OK") {
                    viewModel.errorMessage = nil
                }
            } message: {
                if let error = viewModel.errorMessage {
                    Text(error)
                }
            }
        }
    }
    
    private var networkStatusView: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(networkMonitor.isConnected ? Color.green : Color.red)
                .frame(width: 8, height: 8)
            Text(networkMonitor.isConnected ? "Online" : "Offline")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
    
    private func deleteNotes(at offsets: IndexSet) {
        for index in offsets {
            let note = viewModel.filteredAndSortedNotes[index]
            Task {
                await viewModel.deleteNote(note)
            }
        }
    }
}
