import SwiftUI
import SwiftData

@main
struct Superhero_AppApp: App {
    private let appContainer: AppContainer

    init() {
        do {
            appContainer = try AppContainer()
        } catch {
            fatalError("Could not create AppContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView(appContainer: appContainer)
                .preferredColorScheme(.dark)
        }
        .modelContainer(appContainer.modelContainer)
    }
}
