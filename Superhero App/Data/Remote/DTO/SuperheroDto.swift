//
//  SuperheroDto.swift
//  Superhero App
//
//  Created by Richard Isaac Pérez Caycho on 21/05/2026.

import Foundation

struct SuperheroDto: Decodable, Sendable {
    let id: String
    let name: String
    let powerstats: PowerstatsDto
    let biography: BiographyDto
    let appearance: AppearanceDto
    let work: WorkDto
    let connections: ConnectionsDto
    let image: ImageDto
}

struct PowerstatsDto: Decodable, Sendable {
    let intelligence: String?
    let strength: String?
    let speed: String?
    let durability: String?
    let power: String?
    let combat: String?
}

struct BiographyDto: Decodable, Sendable {
    let fullName: String?
    let alterEgos: String?
    let aliases: [String]?
    let placeOfBirth: String?
    let firstAppearance: String?
    let publisher: String?
    let alignment: String?

    enum CodingKeys: String, CodingKey {
        case fullName = "full-name"
        case alterEgos = "alter-egos"
        case aliases
        case placeOfBirth = "place-of-birth"
        case firstAppearance = "first-appearance"
        case publisher
        case alignment
    }
}

struct AppearanceDto: Decodable, Sendable {
    let gender: String?
    let race: String?
    let height: [String]?
    let weight: [String]?
    let eyeColor: String?
    let hairColor: String?

    enum CodingKeys: String, CodingKey {
        case gender
        case race
        case height
        case weight
        case eyeColor = "eye-color"
        case hairColor = "hair-color"
    }
}

struct WorkDto: Decodable, Sendable {
    let occupation: String?
    let base: String?
}

struct ConnectionsDto: Decodable, Sendable {
    let groupAffiliation: String?
    let relatives: String?

    enum CodingKeys: String, CodingKey {
        case groupAffiliation = "group-affiliation"
        case relatives
    }
}

struct ImageDto: Decodable, Sendable {
    let url: String
}

extension SuperheroDto {
    nonisolated func toSuperhero() -> Superhero {
        Superhero(
            id: id,
            name: name,
            imageUrl: image.url,
            powerstats: Powerstats(
                intelligence: powerstats.intelligence ?? "unknown",
                strength: powerstats.strength ?? "unknown",
                speed: powerstats.speed ?? "unknown",
                durability: powerstats.durability ?? "unknown",
                power: powerstats.power ?? "unknown",
                combat: powerstats.combat ?? "unknown"
            ),
            biography: Biography(
                fullName: biography.fullName ?? "unknown",
                alterEgos: biography.alterEgos ?? "unknown",
                aliases: biography.aliases ?? [],
                placeOfBirth: biography.placeOfBirth ?? "unknown",
                firstAppearance: biography.firstAppearance ?? "unknown",
                publisher: biography.publisher ?? "unknown",
                alignment: biography.alignment ?? "unknown"
            ),
            appearance: Appearance(
                gender: appearance.gender ?? "unknown",
                race: appearance.race ?? "unknown",
                height: appearance.height?.joined(separator: " / ") ?? "unknown",
                weight: appearance.weight?.joined(separator: " / ") ?? "unknown",
                eyeColor: appearance.eyeColor ?? "unknown",
                hairColor: appearance.hairColor ?? "unknown"
            ),
            work: Work(
                occupation: work.occupation ?? "unknown",
                base: work.base ?? "unknown"
            ),
            connections: Connections(
                groupAffiliation: connections.groupAffiliation ?? "unknown",
                relatives: Self.parseRelatives(connections.relatives)
            )
        )
    }

    nonisolated private static func parseRelatives(_ relatives: String?) -> [String] {
        guard let relatives,
              !relatives.isEmpty,
              relatives != "-",
              relatives.lowercased() != "no relatives found" else {
            return []
        }

        var result: [String] = []
        var current = ""
        var depth = 0

        for character in relatives {
            switch character {
            case "(":
                depth += 1
                current.append(character)
            case ")":
                depth = max(0, depth - 1)
                current.append(character)
            case ",", ";":
                if depth == 0 {
                    let entry = current.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !entry.isEmpty {
                        result.append(entry)
                    }
                    current = ""
                } else {
                    current.append(character)
                }
            default:
                current.append(character)
            }
        }

        let lastEntry = current.trimmingCharacters(in: .whitespacesAndNewlines)
        if !lastEntry.isEmpty {
            result.append(lastEntry)
        }

        return result
    }
}
