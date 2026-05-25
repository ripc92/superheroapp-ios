//
//  GetSuperheroesUseCase.swift
//  Superhero App
//
//  Created by Richard Isaac Pérez Caycho on 21/05/2026.

struct GetSuperheroesUseCase: Sendable {
    private let repository: any SuperheroRepository

    init(repository: any SuperheroRepository) {
        self.repository = repository
    }

    func callAsFunction(query: String = "a") async -> Result<[Superhero], Error> {
        await repository.searchSuperheroes(name: query)
    }
}
