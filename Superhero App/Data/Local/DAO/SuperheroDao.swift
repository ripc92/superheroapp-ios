//
//  SuperheroDao.swift
//  Superhero App
//
//  Created by Richard Isaac Pérez Caycho on 21/05/2026.

import Foundation
import SwiftData

protocol SuperheroDaoProtocol: Sendable {
    func searchSuperheroes(query: String) async throws -> [Superhero]
    func getSuperheroById(id: String) async throws -> Superhero?
    func upsertSuperheroes(_ superheroes: [Superhero]) async throws
    func upsertSuperhero(_ superhero: Superhero) async throws
}

actor SuperheroDao: SuperheroDaoProtocol {
    private let modelContainer: ModelContainer

    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
    }

    func searchSuperheroes(query: String) async throws -> [Superhero] {
        let context = ModelContext(modelContainer)
        let descriptor = FetchDescriptor<SuperheroEntity>(
            sortBy: [SortDescriptor(\.name)]
        )
        let entities = try context.fetch(descriptor)
        let normalizedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        guard !normalizedQuery.isEmpty else {
            return entities.map { $0.toSuperhero() }
        }

        return entities.filter { entity in
            entity.name.localizedCaseInsensitiveContains(normalizedQuery) ||
            entity.fullName.localizedCaseInsensitiveContains(normalizedQuery) ||
            entity.alterEgos.localizedCaseInsensitiveContains(normalizedQuery)
        }.map { $0.toSuperhero() }
    }

    func getSuperheroById(id: String) async throws -> Superhero? {
        let context = ModelContext(modelContainer)
        var descriptor = FetchDescriptor<SuperheroEntity>(
            predicate: #Predicate { $0.id == id }
        )
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first?.toSuperhero()
    }

    func upsertSuperheroes(_ superheroes: [Superhero]) async throws {
        let context = ModelContext(modelContainer)
        for superhero in superheroes {
            try upsert(superhero, in: context)
        }
        try context.save()
    }

    func upsertSuperhero(_ superhero: Superhero) async throws {
        let context = ModelContext(modelContainer)
        try upsert(superhero, in: context)
        try context.save()
    }

    private func upsert(_ superhero: Superhero, in context: ModelContext) throws {
        let superheroId = superhero.id
        var descriptor = FetchDescriptor<SuperheroEntity>(
            predicate: #Predicate { $0.id == superheroId }
        )
        descriptor.fetchLimit = 1

        if let entity = try context.fetch(descriptor).first {
            entity.update(with: superhero)
        } else {
            context.insert(SuperheroEntity(superhero: superhero))
        }
    }
}
