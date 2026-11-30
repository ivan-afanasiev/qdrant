import Foundation
import SwiftData

/// Adds persisted discovery ordering without discarding the existing library or review history.
enum PhotoSweepSchemaV2: VersionedSchema {
    static var versionIdentifier: Schema.Version { Schema.Version(2, 0, 0) }

    static var models: [any PersistentModel.Type] {
        [AssetEntity.self, WorkflowStateEntity.self] + PhotoSweepSchemaV1.models.filter {
            $0 != PhotoSweepSchemaV1.AssetEntity.self && $0 != PhotoSweepSchemaV1.WorkflowStateEntity.self
        }
    }

    @Model
    final class AssetEntity {
        @Attribute(.unique) var assetID: String
        var creationDate: Date?
        var contentRevision: String
        @Attribute(.unique) var pointID: UUID
        /// "pending", "vectorized" or "deferred".
        var state: String
        var embeddingModel: String?
        var modelRevision: Int?
        var preprocessing: String?
        var dimensions: Int?
        var generation: Int?
        var vectorContentRevision: String?
        var deferralDetail: String?
        /// Non-optional date sort/filter key for seeding; undated assets have `isDated == false`.
        var seedDate: Date
        var isDated: Bool
        /// Discovery revision in which this asset was last examined (0 = never).
        var examinedRevision: Int
        /// Stable random sort key; empty on stores created before sorting was supported.
        var randomOrder: String = ""

        init(assetID: String, creationDate: Date?, contentRevision: String, pointID: UUID) {
            self.assetID = assetID
            self.creationDate = creationDate
            self.contentRevision = contentRevision
            self.pointID = pointID
            self.state = "pending"
            self.seedDate = creationDate ?? .distantPast
            self.isDated = creationDate != nil
            self.examinedRevision = 0
            self.randomOrder = pointID.uuidString
        }
    }

    @Model
    final class WorkflowStateEntity {
        @Attribute(.unique) var key: String
        var scopeStart: Date
        var scopeEnd: Date
        var threshold: Float
        var isPausedByUser: Bool
        var gateIsOpen: Bool
        var gatePassID: UUID?
        var gateDeferredCount: Int
        var discoveryRevision: Int
        var indexGeneration: Int
        var indexModel: String?
        var indexModelRevision: Int?
        var indexPreprocessing: String?
        var indexDimensions: Int?
        var notifiedPassID: UUID?
        var discoveryOrder: String = "mostRecent"
        var datePreset: String = "last3Years"
        var isOnboardingCompleted: Bool = false

        init(key: String) {
            self.key = key
            self.scopeStart = .distantPast
            self.scopeEnd = .distantPast
            self.threshold = 0
            self.isPausedByUser = false
            self.gateIsOpen = false
            self.gateDeferredCount = 0
            self.discoveryRevision = 0
            self.indexGeneration = 0
        }
    }

}
