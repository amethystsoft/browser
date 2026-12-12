import VeinCore
import OSLog

@MainActor
final class TabController {
    static nonisolated let shared = TabController()
    let container: ModelContainer
    private static nonisolated let logger = Logger(subsystem: AmethystApp.subSystem, category: "VeinTabController")
    
    private nonisolated init() {
        do {
            let path = try FileManager.default.url(
                for: .applicationSupportDirectory,
                in: .userDomainMask,
                appropriateFor: nil,
                create: true
            ).appendingPathComponent("tabs.db")
            container = try ModelContainer(
                TabsV1.self,
                migration: TabsMigration.self,
                at: path.path(),
                appID: "de.touchthegrass.Amethyst",
                encryptionEnabled: false
            )
        } catch {
            fatalError("failed to create tabs container with error: \(error.localizedDescription)")
        }
    }
    
    func clear() {
        do {
            let old = try container.context.fetchAll(SavedTab.self)
            for tab in old {
                try? container.context.delete(tab)
            }
        } catch {
            Self.logger.error("Failed to clear old tabs: \(error.localizedDescription)")
        }
    }
    
    func save() {
        do {
            try container.context.save()
        } catch {
            Self.logger.error("Failed to save tabs: \(error.localizedDescription)")
        }
    }
    
    func insertSavedTab(_ savedTab: SavedTab) {
        do {
            try container.context.insert(savedTab)
        } catch {
            Self.logger.error("Failed to insert tab: \(error.localizedDescription)")
        }
    }
    
    func fetchAll(for windowID: String) -> [SavedTab] {
        let predicate = #Predicate<SavedTab> {
            $0.windowID == windowID
        }
        do {
            return try container.context.fetchAll(predicate)
        } catch {
            Self.logger.error("Failed to fetch tabs: \(error.localizedDescription)")
        }
        return []
    }
}
