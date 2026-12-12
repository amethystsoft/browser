//
//  HistoryDay.swift
//  Amethyst Project
//
//  Created by Mia Koring on 17.04.25.
//
import Foundation
import CoreData

@objc(CDHistoryDay)
public class CDHistoryDay: NSManagedObject {
    convenience init() {
        self.init(context: CDHistoryController.shared.container.viewContext)
        self.dayID = UUID()
    }
}
