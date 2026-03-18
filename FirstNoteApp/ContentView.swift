//
//  ContentView.swift
//  FirstNoteApp
//
//  Created by Rahul Pathania on 28/02/26.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var networkMonitor = NetworkMonitor()
    
    var body: some View {
        NotesListView(
            viewModel: makeViewModel(),
            networkMonitor: networkMonitor
        )
    }
    
    private func makeViewModel() -> NotesViewModel {
        let localDataSource = LocalDataSource(modelContainer: modelContext.container)
        let remoteDataSource = RemoteDataSource()
        let repository = NoteRepository(
            localDataSource: localDataSource,
            remoteDataSource: remoteDataSource,
            networkMonitor: networkMonitor
        )
        return NotesViewModel(repository: repository, networkMonitor: networkMonitor)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Note.self, inMemory: true)
}
