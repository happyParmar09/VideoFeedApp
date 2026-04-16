//
//  DataBaseProviderProtocol.swift
//  VideoFeedApp
//
//  Created by Happy Parmar on 19/03/26.
//
import Foundation
import SwiftData

protocol DataBaseProviderProtocol {
    var container: ModelContainer { get }
    @MainActor func save()
    @MainActor func insert<T: PersistentModel>(_ item: T)
    @MainActor func delete<T: PersistentModel>(_ item: T)
    @MainActor func fetch<T: PersistentModel>(predicate: Predicate<T>?,
                                              sortBy: [SortDescriptor<T>]) throws -> [T]
}

extension DataBaseProviderProtocol {
    func save() {
        guard container.mainContext.hasChanges else { return }
        try? container.mainContext.save()
    }
    
    func insert<T: PersistentModel>(_ item: T) {
        container.mainContext.insert(item)
        save()
    }
    
    func delete<T: PersistentModel>(_ item: T) {
        container.mainContext.delete(item)
        save()
    }
    
    func fetch<T: PersistentModel>(predicate: Predicate<T>? = nil,
                                   sortBy: [SortDescriptor<T>] = []) throws -> [T] {
        let descriptor = FetchDescriptor<T>(predicate: predicate, sortBy: sortBy)
        return try container.mainContext.fetch(descriptor)
        
    }
}
