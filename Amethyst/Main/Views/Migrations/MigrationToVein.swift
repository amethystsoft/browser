import Foundation
import AppKit

@MainActor
struct MigrationToVein {
    static func run() {
        guard !UserDefaults.standard.bool(forKey: "hasMigratedToVein") else { return }
        do {
            try migrateDownloads()
            try migrateHistory()
            UserDefaults.standard.set(true, forKey: "hasMigratedToVein")
        } catch {
            let alert = NSAlert(error: error)
            _ = alert.runModal()
        }
    }
    
    private static func migrateDownloads() throws {
        let downloads = CDDownloadsController.fetchAll()
        if !downloads.isEmpty {
            let alert = NSAlert()
            alert.messageText = "Would you like to migrate your downloads data to our new storage backend?"
            alert.informativeText = "This only affects the preview of your existing previous downloads. New ones will work like usual"
            alert.addButton(withTitle: "Yes")
            alert.addButton(withTitle: "No")
            let result = alert.runModal()
            guard result == .alertFirstButtonReturn else {
                CDDownloadsController.clear()
                return
            }
        } else { return }

        for download in downloads {
            let item = DownloadedItem(createdAt: download.createdAt, bookmark: download.bookmark)
            VeinDownloadsController.insert(item, save: false)
        }
        try VeinDownloadsController.shared.container.context.save()
        CDDownloadsController.clear()
    }
    
    private static func migrateHistory() throws {
        let historyDays = CDHistoryController.fetchAll()
        if !historyDays.isEmpty {
            let alert = NSAlert()
            alert.messageText = "Would you like to migrate your browsing history to our new storage backend?"
            alert.informativeText = "This only affects the preview of your existing previous downloads. New ones will work like usual. The migration my take a moment."
            alert.addButton(withTitle: "Yes")
            alert.addButton(withTitle: "No")
            let result = alert.runModal()
            guard result == .alertFirstButtonReturn else {
                CDHistoryController.clear()
                return
            }
        } else { return }
        
        for day in historyDays {
            let newDay = HistoryDay(dayTime: day.dayTime)
            VeinHistoryController.insertHistoryDay(newDay, save: false)
            newDay.historyItems = day.sortedItems.map {
                HistoryItem(time: $0.time, title: $0.title, url: $0.url)
            }
        }
        try VeinHistoryController.shared.container.context.save()
        CDHistoryController.clear()
    }
}
