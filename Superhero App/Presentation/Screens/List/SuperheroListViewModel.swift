//
//  SuperheroListViewModel.swift
//  Superhero App
//
//  Created by Richard Isaac Pérez Caycho on 21/05/2026.

import Combine
import Foundation

@MainActor
final class SuperheroListViewModel: ObservableObject {
    @Published private(set) var uiState: SuperheroListUiState = .loading
    @Published var searchText = ""

    private let getSuperheroesUseCase: GetSuperheroesUseCase
    private var fetchTask: Task<Void, Never>?
    private let defaultQuery = "a"

    init(getSuperheroesUseCase: GetSuperheroesUseCase) {
        self.getSuperheroesUseCase = getSuperheroesUseCase
        fetchSuperheroes()
    }

    deinit {
        fetchTask?.cancel()
    }

    func search() {
        fetchSuperheroes(query: searchText)
    }

    func retry() {
        fetchSuperheroes(query: searchText)
    }

    func fetchSuperheroes(query: String? = nil) {
        let normalizedQuery = (query ?? defaultQuery)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let effectiveQuery = normalizedQuery.isEmpty ? defaultQuery : normalizedQuery

        fetchTask?.cancel()
        fetchTask = Task {
            uiState = .loading
            let result = await getSuperheroesUseCase(query: effectiveQuery)
            guard !Task.isCancelled else { return }

            switch result {
            case .success(let superheroes):
                uiState = .success(superheroes)
            case .failure(let error):
                uiState = .error(error.localizedDescription)
            }
        }
    }
}

enum SuperheroListUiState {
    case loading
    case success([Superhero])
    case error(String)
}
