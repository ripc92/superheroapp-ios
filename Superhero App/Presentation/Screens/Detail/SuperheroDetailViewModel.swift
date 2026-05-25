//
//  SuperheroDetailViewModel.swift
//  Superhero App
//
//  Created by Richard Isaac Pérez Caycho on 21/05/2026.

import Combine
import Foundation

@MainActor
final class SuperheroDetailViewModel: ObservableObject {
    @Published private(set) var uiState: SuperheroDetailUiState = .loading

    private let superheroId: String
    private let getSuperheroByIdUseCase: GetSuperheroByIdUseCase

    init(superheroId: String, getSuperheroByIdUseCase: GetSuperheroByIdUseCase) {
        self.superheroId = superheroId
        self.getSuperheroByIdUseCase = getSuperheroByIdUseCase
        fetchSuperheroDetails()
    }

    private func fetchSuperheroDetails() {
        Task {
            uiState = .loading
            let result = await getSuperheroByIdUseCase(id: superheroId)
            switch result {
            case .success(let superhero):
                uiState = .success(superhero)
            case .failure(let error):
                uiState = .error(error.localizedDescription)
            }
        }
    }
}

enum SuperheroDetailUiState {
    case loading
    case success(Superhero)
    case error(String)
}
