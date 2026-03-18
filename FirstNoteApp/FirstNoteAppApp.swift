//
//  FirstNoteAppApp.swift
//  FirstNoteApp
//
//  Created by Rahul Pathania on 28/02/26.
//

import SwiftUI
import SwiftData

@main
struct FirstNoteAppApp: App {
    let modelContainer: ModelContainer
    
    init() {
        do {
            modelContainer = try ModelContainer(for: Note.self)
        } catch {
            fatalError("Failed to initialize ModelContainer: \(error)")
        }
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(modelContainer)
    }
}
