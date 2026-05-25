//
//  AppContainer.swift
//  Superhero App
//
//  Created by Richard Isaac Pérez Caycho on 21/05/2026.

import Foundation
import SwiftData

struct AppContainer {
    let modelContainer: ModelContainer
    let getSuperheroesUseCase: GetSuperheroesUseCase
    let getSuperheroByIdUseCase: GetSuperheroByIdUseCase

    init(inMemory: Bool = false) throws {
        if let scenario = Self.uiTestScenario {
            let modelContainer = try Self.makeModelContainer(inMemory: true)
            let repository = UITestSuperheroRepository(scenario: scenario)

            self.modelContainer = modelContainer
            self.getSuperheroesUseCase = GetSuperheroesUseCase(repository: repository)
            self.getSuperheroByIdUseCase = GetSuperheroByIdUseCase(repository: repository)
            return
        }

        let modelContainer = try Self.makeModelContainer(inMemory: inMemory)
        let api = URLSessionSuperheroApi()
        let superheroDao = SuperheroDao(modelContainer: modelContainer)
        let repository = SuperheroRepositoryImpl(
            api: api,
            superheroDao: superheroDao,
            token: LocalSecrets.superheroApiToken
        )

        self.modelContainer = modelContainer
        self.getSuperheroesUseCase = GetSuperheroesUseCase(repository: repository)
        self.getSuperheroByIdUseCase = GetSuperheroByIdUseCase(repository: repository)
    }

    private static func makeModelContainer(inMemory: Bool) throws -> ModelContainer {
        let schema = Schema([
            SuperheroEntity.self,
        ])
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: inMemory
        )
        return try ModelContainer(for: schema, configurations: [modelConfiguration])
    }

    private static var uiTestScenario: UITestScenario? {
        guard ProcessInfo.processInfo.environment["SUPERHERO_UI_TESTING"] == "1",
              let rawScenario = ProcessInfo.processInfo.environment["SUPERHERO_UI_TEST_SCENARIO"] else {
            return nil
        }

        return UITestScenario(rawValue: rawScenario)
    }
}
