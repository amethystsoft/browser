import VeinCore

enum HistoryV1: VersionedSchema {
    static let version: Vein.ModelVersion = ModelVersion(1, 0, 0)
    static let models: [any Vein.PersistentModel.Type] = [HistoryDay.self, HistoryItem.self]
    
    @Model
    final class HistoryDay: Identifiable {
        var dayTime: Double
        @Relationship(inverse: \HistoryItem.day, deleteRule: .cascade)
        var historyItems: [HistoryItem]
        
        init(dayTime: Double) {
            self.dayTime = dayTime
        }
    }
    
    @Model
    final class HistoryItem: Identifiable {
        var time: Double
        var title: String?
        var url: URL?
        @Relationship
        var day: HistoryDay?
        
        init(time: Double, title: String? = nil, url: URL? = nil) {
            self.time = time
            self.title = title
            self.url = url
        }
    }
}

enum HistoryMigration: SchemaMigrationPlan {
    static let stages: [Vein.MigrationStage] = []
    static let schemas: [any Vein.VersionedSchema.Type] = [HistoryV1.self]
}

typealias HistoryDay = HistoryV1.HistoryDay
typealias HistoryItem = HistoryV1.HistoryItem

extension HistoryV1.HistoryDay {
    public var sortedItems: [HistoryV1.HistoryItem] {
        historyItems.sorted(by: {
            $0.time > $1.time
        })
    }
}
