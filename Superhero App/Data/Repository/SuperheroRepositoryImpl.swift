//
//  SuperheroRepositoryImpl.swift
//  Superhero App
//
//  Created by Richard Isaac Pérez Caycho on 21/05/2026.

import Foundation

actor SuperheroRepositoryImpl: SuperheroRepository {
    private let api: any SuperheroApi
    private let superheroDao: any SuperheroDaoProtocol
    private let token: String

    init(api: any SuperheroApi, superheroDao: any SuperheroDaoProtocol, token: String) {
        self.api = api
        self.superheroDao = superheroDao
        self.token = token
    }

    func searchSuperheroes(name: String) async -> Result<[Superhero], Error> {
        do {
            let cachedSuperheroes = try await superheroDao.searchSuperheroes(query: name)
            if !cachedSuperheroes.isEmpty {
                return .success(cachedSuperheroes)
            }

            let response = try await api.searchSuperheroes(token: token, name: name)
            guard response.response == "success" else {
                return .failure(SuperheroRepositoryError.errorFetchingSuperheroes(response.error))
            }

            let superheroes = response.results?.map { $0.toSuperhero() } ?? []
            try await superheroDao.upsertSuperheroes(superheroes)
            return .success(superheroes)
        } catch {
            return .failure(error)
        }
    }

    func getSuperheroById(id: String) async -> Result<Superhero, Error> {
        do {
            let dto = try await api.getSuperheroDetails(token: token, id: id)
            let superhero = dto.toSuperhero()
            try await superheroDao.upsertSuperhero(superhero)
            return .success(superhero)
        } catch {
            do {
                if let cachedSuperhero = try await superheroDao.getSuperheroById(id: id) {
                    return .success(cachedSuperhero)
                }
                return .failure(error)
            } catch {
                return .failure(error)
            }
        }
    }
}

enum SuperheroRepositoryError: LocalizedError {
    case errorFetchingSuperheroes(String?)

    var errorDescription: String? {
        switch self {
        case .errorFetchingSuperheroes(let message):
            message ?? "No se pudieron obtener superheroes"
        }
    }
}
