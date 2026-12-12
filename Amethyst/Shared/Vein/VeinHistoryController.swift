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
class VeinHistoryController {
    public static nonisolated let shared = VeinHistoryController()
    let container: ModelContainer
    private static nonisolated let logger = Logger(subsystem: AmethystApp.subSystem, category: "VeinHistoryController")
    
    private nonisolated init() {
        do {
            let path = try FileManager.default.url(
                for: .applicationSupportDirectory,
                in: .userDomainMask,
                appropriateFor: nil,
                create: true
            ).appendingPathComponent("history.db")
            container = try ModelContainer(
                HistoryV1.self,
                migration: HistoryMigration.self,
                at: path.path(),
                appID: "de.touchthegrass.Amethyst",
                encryptionEnabled: false
            )
        } catch {
            fatalError("failed to create histoy container with error: \(error.localizedDescription)")
        }
    }
    
    func fetchAll(sortDescriptors: [SortRule<HistoryDay>] = []) -> [HistoryDay] {
        let descriptor = FetchDescriptor(model: HistoryDay.self, sortBy: sortDescriptors)
        
        do {
            return try container.context.fetch(descriptor)
        } catch {
            Self.logger.error("Error while fetching all HistoryDays: \(error.localizedDescription)")
        }
        return []
    }
    
    func delete(_ item: HistoryItem) {
        do {
            try container.context.delete(item)
        } catch {
            Self.logger.error("Failed to delete item with: \(error.localizedDescription)")
        }
        save()
    }
    
    func clearEntity() {
        do {
            let days = try container.context.fetchAll(HistoryDay.self)
            for day in days {
                try? container.context.delete(day)
            }
            try container.context.save()
        } catch {
            Self.logger.error("Failed to clear history with: \(error.localizedDescription)")
        }
    }
    
    func insertHistoryDay(_ day: HistoryDay, save: Bool = true) {
        try! container.context.insert(day)
        if save {
            self.save()
        }
    }
    
    func save() {
        do {
            try container.context.save()
        } catch {
            Self.logger.error("Failed to save history with: \(error.localizedDescription)")
        }
    }
    
    func dayFetchCount(_ predicate: Predicate<HistoryDay>) -> Int {
        do {
            let descriptor = try FetchDescriptor(predicate: predicate)
            return try container.context.fetchCount(descriptor)
        } catch {
            Self.logger.error("Error while fetching count with Predicate")
        }
        return 0
    }
    
    func itemFetchCount(_ predicate: Predicate<HistoryItem>) -> Int {
        do {
            let descriptor = try FetchDescriptor(predicate: predicate)
            return try container.context.fetchCount(descriptor)
        } catch {
            Self.logger.error("Error while fetching count with Predicate")
        }
        return 0
    }
    
    func fetchOrCreateHistoryDay() -> HistoryDay {
        let rangeStart = Calendar.current.startOfDay(for: Date.now).timeIntervalSinceReferenceDate

        let predicate = #Predicate<HistoryDay>{
            $0.dayTime == rangeStart
        }
        
        do {
            let fetchDescriptor = try PaginatedFetchDescriptor(
                predicate: predicate,
                limit: 1,
                offset: 0
            )
            if let day = try container.context.fetch(fetchDescriptor).first { return day }
        } catch {
            Self.logger.log("Failed to create HistoryDay: \(error.localizedDescription)")
        }
        return createAndSaveHistoryDay(rangeStart: rangeStart)
        
        func createAndSaveHistoryDay(rangeStart: Double) -> HistoryDay {
            let day = HistoryDay(dayTime: rangeStart)
            insertHistoryDay(day)
            return day
        }
    }
    
}

extension VeinHistoryController {
    static func fetchAll(sortDescriptors: [SortRule<HistoryDay>] = []) -> [HistoryDay] {
        VeinHistoryController.shared.fetchAll(sortDescriptors: sortDescriptors)
    }
    
    static func save() {
        VeinHistoryController.shared.save()
    }
    
    static func insertHistoryDay(_ day: HistoryDay, save: Bool = true) {
        VeinHistoryController.shared.insertHistoryDay(day, save: save)
    }
    
    static func clear() {
        VeinHistoryController.shared.clearEntity()
    }
    
    static func dayFetchCount(_ predicate: Predicate<HistoryDay>) -> Int {
        VeinHistoryController.shared.dayFetchCount(predicate)
    }
    
    static func itemFetchCount(_ predicate: Predicate<HistoryItem>) -> Int {
        VeinHistoryController.shared.itemFetchCount(predicate)
    }
    
    static func delete(_ item: HistoryItem) {
        VeinHistoryController.shared.delete(item)
    }
    
    static var currentHistoryDay: HistoryDay {
        VeinHistoryController.shared.fetchOrCreateHistoryDay()
    }
}
