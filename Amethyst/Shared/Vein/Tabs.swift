import VeinCore

enum TabsV1: VersionedSchema {
    static let version: Vein.ModelVersion = ModelVersion(1, 0, 0)
    static let models: [any Vein.PersistentModel.Type] = [SavedTab.self]
    
    @Model
    final class SavedTab {
        var sortingID: Int16
        var url: URL?
        var windowID: String?
        var tabID: UUID?
        
        init(sortingID: Int16, tabID: UUID?, url: URL? = nil, windowID: String? = nil) {
            self.sortingID = sortingID
            self.tabID = tabID
            self.url = url
            self.windowID = windowID
        }
    }
}

enum TabsMigration: SchemaMigrationPlan {
    static let stages: [Vein.MigrationStage] = []
    static let schemas: [any Vein.VersionedSchema.Type] = [TabsV1.self]
}

typealias SavedTab = TabsV1.SavedTab
