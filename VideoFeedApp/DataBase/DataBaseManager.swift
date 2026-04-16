//
//  DataBaseManager.swift
//  VideoFeedApp
//
//  Created by Happy Parmar on 19/03/26.
//
import Foundation
import SwiftData

@MainActor
final class DataBaseManager: DataBaseProviderProtocol {
    static let shared = DataBaseManager()
    
    var container: ModelContainer
    
    private init() {
        let schema: Schema = Schema([VideoInfo.self])
        
        let appDataConfig = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )
        
        do {
            let container = try ModelContainer(for: schema, configurations: [appDataConfig])
            self.container = container
            self.container.mainContext.autosaveEnabled = true
        } catch {
            fatalError("DataBase failed to initialize: \(error.localizedDescription)")
        }
    }
    
}
