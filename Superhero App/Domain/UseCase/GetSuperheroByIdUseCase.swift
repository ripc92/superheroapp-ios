//
//  GetSuperheroByIdUseCase.swift
//  Superhero App
//
//  Created by Richard Isaac Pérez Caycho on 21/05/2026.

struct GetSuperheroByIdUseCase: Sendable {
    private let repository: any SuperheroRepository

    nonisolated init(repository: any SuperheroRepository) {
        self.repository = repository
    }

    nonisolated func callAsFunction(id: String) async -> Result<Superhero, Error> {
        await repository.getSuperheroById(id: id)
    }
}
