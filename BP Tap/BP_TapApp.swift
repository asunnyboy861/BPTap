import SwiftUI
import SwiftData

@main
struct BP_TapApp: App {
    @StateObject private var purchaseManager = PurchaseManager.shared

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(purchaseManager)
                .task {
                    _ = await HealthKitService.shared.requestAuthorization()
                }
        }
        .modelContainer(for: BPReading.self)
    }
}
