import VeinCore

enum DownloadsV1: VersionedSchema {
    static let version: Vein.ModelVersion = ModelVersion(1, 0, 0)
    static let models: [any Vein.PersistentModel.Type] = [DownloadedItem.self]
    
    @Model
    final class DownloadedItem {
        var bookmark: Data?
        var createdAt: Double
        
        init(createdAt: Double, bookmark: Data?) {
            self.createdAt = createdAt
            self.bookmark = bookmark
        }
    }
}

enum DownloadsMigration: SchemaMigrationPlan {
    static let stages: [Vein.MigrationStage] = []
    
    static let schemas: [any Vein.VersionedSchema.Type] = [DownloadsV1.self]
}
typealias DownloadedItem = DownloadsV1.DownloadedItem
