//
//  CDTabController.swift
//  Amethyst Project
//
//  Created by Mia Koring on 17.04.25.
//

import Foundation
import CoreData
import OSLog

@MainActor
final class CDDownloadsController {
    public static nonisolated let shared = CDDownloadsController(name: "Downloads")
    private static nonisolated let logger = Logger(subsystem: AmethystApp.subSystem, category: "CDDownloadsController")
    let container: NSPersistentContainer
    
    private nonisolated init(name: String) {
        container = NSPersistentContainer(name: name)
        container.loadPersistentStores { _, error in
            if let error {
                Self.logger.error("Error initializing CoreData: \(error.localizedDescription)")
            }
        }
    }
    
    func fetchAll(sortDescriptors: [NSSortDescriptor] = []) -> [CDDownloadedItem] {
        let request = CDDownloadedItem.createFetchRequest()
        request.sortDescriptors = sortDescriptors
        do {
            return try container.viewContext.fetch(request)
        } catch {
            Self.logger.error("Error while fetching all SavedTabs: \(error.localizedDescription)")
        }
        return []
    }
    
    func clearEntity() {
        let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: "DownloadedItem")
        let batchDeleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
        do {
            try container.viewContext.execute(batchDeleteRequest)
            save()
        } catch {
            Self.logger.error("An error occured while emptying SavedTabs: \(error.localizedDescription)")
        }
    }
    
    func save() {
        if container.viewContext.hasChanges {
            do {
                try container.viewContext.save()
            } catch {
                Self.logger.error("Error saving CoreData: \(error.localizedDescription)")
            }
        }
    }
}

extension CDDownloadsController {
    static func fetchAll() -> [CDDownloadedItem] {
        CDDownloadsController.shared.fetchAll()
    }
    
    static func clear() {
        CDDownloadsController.shared.clearEntity()
    }
}
