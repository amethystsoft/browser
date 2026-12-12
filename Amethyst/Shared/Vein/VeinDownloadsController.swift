//
//  CDTabController.swift
//  Amethyst Project
//
//  Created by Mia Koring on 17.04.25.
//

import Foundation
import OSLog
import VeinCore

@MainActor
final class VeinDownloadsController: ObservableObject {
    public static nonisolated let shared = VeinDownloadsController()
    private static nonisolated let logger = Logger(subsystem: AmethystApp.subSystem, category: "VeinDownloadsController")
    let container: ModelContainer
    
    @Published var latestFour = [DownloadedItem]()
    
    private nonisolated init() {
        do {
            let path = try FileManager.default.url(
                for: .applicationSupportDirectory,
                in: .userDomainMask,
                appropriateFor: nil,
                create: true
            ).appendingPathComponent("downloads.db")
            container = try ModelContainer(
                DownloadsV1.self,
                migration: DownloadsMigration.self,
                at: path.path(),
                appID: "de.touchthegrass.Amethyst",
                encryptionEnabled: false
            )
        } catch {
            fatalError("failed to create downloads container with error: \(error.localizedDescription)")
        }
    }
    
    func fetchAll() -> [DownloadedItem] {
        do {
            return try container.context.fetchAll(DownloadedItem.self)
        } catch {
            Self.logger.error("Error while fetching all SavedTabs: \(error.localizedDescription)")
        }
        return []
    }
    
    func delete(_ item: DownloadedItem) {
        do {
            try container.context.delete(item)
        } catch {
            Self.logger.error("Failed to delete download item with: \(error.localizedDescription)")
        }
        save()
    }
    
    func fetchLatestFour() -> [DownloadedItem] {
        let fetchDescriptor = PaginatedFetchDescriptor(
            model: DownloadedItem.self,
            sortBy: [SortRule(\.createdAt, order: .descending)],
            limit: 4,
            offset: 0
        )
        
        do {
            let latest = try container.context.fetch(fetchDescriptor)
            return latest
        } catch {
            Self.logger.error("Error while fetching latest DownloadedItems: \(error.localizedDescription)")
        }
        return []
    }
    
    func clearEntity() {
        do {
            // TODO: update to erase function once available
            let instances = try container.context.fetchAll(DownloadedItem.self)
            for instance in instances {
                try? container.context.delete(instance)
            }
            save()
        } catch {
            Self.logger.error("An error occured while emptying SavedTabs: \(error.localizedDescription)")
        }
    }
    
    func insertDownloadedItem(_ item: DownloadedItem, save: Bool = true) {
        do {
            try container.context.insert(item)
        } catch {
            Self.logger.error("Failed to insert item with: \(error.localizedDescription)")
        }
        if save {
            self.save()
        }
    }
    
    func save() {
        do {
            try container.context.save()
            latestFour = fetchLatestFour()
        } catch {
            Self.logger.error("Error saving CoreData: \(error.localizedDescription)")
        }
    }
    
    func fetchCount() -> Int {
        let fetchDescriptor = FetchDescriptor(model: DownloadedItem.self)
        do {
            return try container.context.fetchCount(fetchDescriptor)
        } catch {
            Self.logger.error("Error while fetching count with predicate: \(error.localizedDescription)")
        }
        return 0
    }
    
}

extension VeinDownloadsController {
    static func fetchAll() -> [DownloadedItem] {
        VeinDownloadsController.shared.fetchAll()
    }
    
    static func save() {
        VeinDownloadsController.shared.save()
    }
    
    static func insert(_ item: DownloadedItem, save: Bool = true) {
        VeinDownloadsController.shared.insertDownloadedItem(item, save: save)
    }
    
    static func clear() {
        VeinDownloadsController.shared.clearEntity()
    }
    
    static func fetchCount() -> Int {
        VeinDownloadsController.shared.fetchCount()
    }
    
    static func delete(_ item: DownloadedItem) {
        VeinDownloadsController.shared.delete(item)
    }
}
