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
class CDHistoryController {
    public static nonisolated let shared = CDHistoryController(name: "History")
    let container: NSPersistentContainer
    private static nonisolated let logger = Logger(subsystem: AmethystApp.subSystem, category: "CDHistoryController")
    
    private nonisolated init(name: String) {
        container = NSPersistentContainer(name: name)
        container.loadPersistentStores { _, error in
            if let error {
                Self.logger.error("Error initializing CoreData: \(error.localizedDescription)")
            }
        }
    }
    
    func fetchAll(sortDescriptors: [NSSortDescriptor] = []) -> [CDHistoryDay] {
        let request = CDHistoryDay.createFetchRequest()
        request.includesSubentities = false
        request.sortDescriptors = sortDescriptors
        do {
            return try container.viewContext.fetch(request)
        } catch {
            Self.logger.error("Error while fetching all CDHistoryDays: \(error.localizedDescription)")
        }
        return []
    }
    
    func clearEntity() {
        container.performBackgroundTask { context in
            let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: "HistoryDay")
            let batchDeleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
            batchDeleteRequest.resultType = .resultTypeObjectIDs
            let itemFetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: "HistoryItem")
            let itemBatchDeleteRequest = NSBatchDeleteRequest(fetchRequest: itemFetchRequest)
            batchDeleteRequest.resultType = .resultTypeObjectIDs


            do {
                let result = try context.execute(batchDeleteRequest) as? NSBatchDeleteResult
                let itemResult = try context.execute(itemBatchDeleteRequest) as? NSBatchDeleteResult
                
                if let objectIDs = result?.result as? [NSManagedObjectID] {
                    let changes = [NSDeletedObjectsKey: objectIDs]
                    NSManagedObjectContext.mergeChanges(
                        fromRemoteContextSave: changes,
                        into: [context]
                    )
                }
                if let objectIDs = itemResult?.result as? [NSManagedObjectID] {
                    let changes = [NSDeletedObjectsKey: objectIDs]
                    NSManagedObjectContext.mergeChanges(
                        fromRemoteContextSave: changes,
                        into: [context]
                    )
                }
            } catch {
                Self.logger.error("An error occured while emptying HistoryDay: \(error.localizedDescription)")
            }
        }
    }
}

extension CDHistoryController {
    static func fetchAll(sortDescriptors: [NSSortDescriptor] = []) -> [CDHistoryDay] {
        CDHistoryController.shared.fetchAll(sortDescriptors: sortDescriptors)
    }
    
    static func clear() {
        CDHistoryController.shared.clearEntity()
    }
}
