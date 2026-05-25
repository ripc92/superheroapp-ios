import SwiftUI
import SwiftData

struct ContentView: View {
    let appContainer: AppContainer
    @State private var path: [Screen] = []

    var body: some View {
        NavigationStack(path: $path) {
            SuperheroListScreen(
                getSuperheroesUseCase: appContainer.getSuperheroesUseCase,
                onSuperheroClick: { id in
                    path.append(.detail(id: id))
                }
            )
            .navigationDestination(for: Screen.self) { screen in
                switch screen {
                case .detail(let id):
                    SuperheroDetailScreen(
                        superheroId: id,
                        getSuperheroByIdUseCase: appContainer.getSuperheroByIdUseCase
                    )
                }
            }
        }
    }
}

#Preview("Content") {
    let appContainer = try! AppContainer(inMemory: true)
    ContentView(appContainer: appContainer)
        .modelContainer(appContainer.modelContainer)
}
