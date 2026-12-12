//
//  HistoryDayExtentions.swift
//  Amethyst Project
//
//  Created by Mia Koring on 17.04.25.
//

import Foundation
import CoreData

extension CDHistoryDay {
    @nonobjc public class func createFetchRequest() -> NSFetchRequest<CDHistoryDay> {
        return NSFetchRequest<CDHistoryDay>(entityName: "HistoryDay")
    }
    
    @NSManaged public var dayID: UUID?
    @NSManaged public var dayTime: Double
    @NSManaged public var historyItems: NSSet?
    
    @nonobjc public func addHistoryItem(_ item: CDHistoryItem) {
        let mutableItems = self.mutableSetValue(forKey: "historyItems")
        mutableItems.add(item)
        try? self.managedObjectContext?.save()
    }
    
    public var sortedItems: [CDHistoryItem] {
        (historyItems?.allObjects as? [CDHistoryItem])?.sorted(by: {
            $0.time > $1.time
        }) ?? []
    }
}

extension CDHistoryDay: Identifiable {
    public var id: Int { dayID?.hashValue ?? objectID.hashValue }
}
