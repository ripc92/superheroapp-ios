//
//  UITestSuperheroRepository.swift
//  Superhero App
//
//  Created by Richard Isaac Pérez Caycho on 22/05/2026.

import Foundation

enum UITestScenario: String {
    case populated
    case empty
    case error
}

actor UITestSuperheroRepository: SuperheroRepository {
    private let scenario: UITestScenario
    private let superheroes: [Superhero]

    init(scenario: UITestScenario) {
        self.scenario = scenario
        self.superheroes = [
            Superhero(
                id: "69",
                name: "Batman",
                imageUrl: "https://example.com/batman.png",
                powerstats: Powerstats(
                    intelligence: "100",
                    strength: "26",
                    speed: "27",
                    durability: "50",
                    power: "47",
                    combat: "100"
                ),
                biography: Biography(
                    fullName: "Bruce Wayne",
                    alterEgos: "No alter egos",
                    aliases: ["The Dark Knight", "Caped Crusader"],
                    placeOfBirth: "Crest Hill, Bristol Township",
                    firstAppearance: "Detective Comics #27",
                    publisher: "DC Comics",
                    alignment: "good"
                ),
                appearance: Appearance(
                    gender: "Male",
                    race: "Human",
                    height: "6'2 / 188 cm",
                    weight: "210 lb / 95 kg",
                    eyeColor: "Blue",
                    hairColor: "Black"
                ),
                work: Work(
                    occupation: "Businessman",
                    base: "Batcave, Gotham City"
                ),
                connections: Connections(
                    groupAffiliation: "Batman Family, Justice League",
                    relatives: ["Thomas Wayne (father)", "Martha Wayne (mother)"]
                )
            ),
            Superhero(
                id: "644",
                name: "Superman",
                imageUrl: "https://example.com/superman.png",
                powerstats: Powerstats(
                    intelligence: "94",
                    strength: "100",
                    speed: "100",
                    durability: "100",
                    power: "100",
                    combat: "64"
                ),
                biography: Biography(
                    fullName: "Clark Kent",
                    alterEgos: "No alter egos",
                    aliases: ["Man of Steel"],
                    placeOfBirth: "Krypton",
                    firstAppearance: "Action Comics #1",
                    publisher: "DC Comics",
                    alignment: "good"
                ),
                appearance: Appearance(
                    gender: "Male",
                    race: "Kryptonian",
                    height: "6'3 / 191 cm",
                    weight: "225 lb / 101 kg",
                    eyeColor: "Blue",
                    hairColor: "Black"
                ),
                work: Work(
                    occupation: "Reporter",
                    base: "Metropolis"
                ),
                connections: Connections(
                    groupAffiliation: "Justice League",
                    relatives: ["Jor-El (father)", "Lara Lor-Van (mother)"]
                )
            )
        ]
    }

    func searchSuperheroes(name: String) async -> Result<[Superhero], Error> {
        switch scenario {
        case .populated:
            .success(superheroes)
        case .empty:
            .success([])
        case .error:
            .failure(UITestRepositoryError.searchFailed)
        }
    }

    func getSuperheroById(id: String) async -> Result<Superhero, Error> {
        guard let superhero = superheroes.first(where: { $0.id == id }) else {
            return .failure(UITestRepositoryError.notFound)
        }

        return .success(superhero)
    }
}

enum UITestRepositoryError: LocalizedError {
    case searchFailed
    case notFound

    var errorDescription: String? {
        switch self {
        case .searchFailed:
            "No se pudieron obtener superheroes"
        case .notFound:
            "Superheroe no encontrado"
        }
    }
}
