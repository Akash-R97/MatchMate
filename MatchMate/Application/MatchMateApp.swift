import SwiftUI

@main
struct MatchMateApp: App {
    private let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: AppDependencies.makeMatchListViewModel(persistenceController: persistenceController))
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
