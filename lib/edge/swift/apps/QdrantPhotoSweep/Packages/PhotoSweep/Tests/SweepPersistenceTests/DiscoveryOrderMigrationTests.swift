import Foundation
import SwiftData
import Testing
import SweepDomain
@testable import SweepPersistence

@Suite struct DiscoveryOrderMigrationTests {
    private func createOldStore(at url: URL) throws {
        let schema = Schema(versionedSchema: PhotoSweepSchemaV1.self)
        let container = try ModelContainer(for: schema, configurations: ModelConfiguration(schema: schema, url: url))
        let context = ModelContext(container)
        let workflow = PhotoSweepSchemaV1.WorkflowStateEntity(key: "workflow")
        workflow.threshold = 0.92
        workflow.scopeEnd = .distantFuture
        workflow.discoveryRevision = 1
        workflow.indexGeneration = 1
        context.insert(workflow)
        let asset = PhotoSweepSchemaV1.AssetEntity(assetID: "existing", creationDate: Date(), contentRevision: "r1", pointID: UUID())
        asset.state = "vectorized"
        asset.generation = 1
        context.insert(asset)
        try context.save()
    }

    @Test func oldStoreMigratesWithDefaultOrderAndKeepsAssets() async throws {
        let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appending(path: "metadata.store")
        try createOldStore(at: url)
        let store = SwiftDataMetadataStore(container: try MetadataStoreFactory.makeContainer(storeURL: url))
        #expect(try await store.loadWorkflowState()?.discoveryOrder == .mostRecent)
        #expect(try await store.assets([AssetID("existing")]).count == 1)
        let state = try await store.changeDiscoveryOrder(.random)
        #expect(try await store.nextSeed(revision: state.discoveryRevision, scope: state.scope, generation: state.indexGeneration)?.id == AssetID("existing"))
    }
}
