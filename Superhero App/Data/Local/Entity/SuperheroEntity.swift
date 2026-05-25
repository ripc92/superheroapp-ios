//
//  SuperheroEntity.swift
//  Superhero App
//
//  Created by Richard Isaac Pérez Caycho on 21/05/2026.

import Foundation
import SwiftData

@Model
final class SuperheroEntity {
    @Attribute(.unique) var id: String
    var name: String
    var imageUrl: String
    var intelligence: String
    var strength: String
    var speed: String
    var durability: String
    var power: String
    var combat: String
    var fullName: String
    var alterEgos: String
    var aliases: String = ""
    var placeOfBirth: String = "unknown"
    var firstAppearance: String
    var publisher: String
    var alignment: String
    var gender: String = "unknown"
    var race: String = "unknown"
    var height: String = "unknown"
    var weight: String = "unknown"
    var eyeColor: String = "unknown"
    var hairColor: String = "unknown"
    var occupation: String = "unknown"
    var base: String = "unknown"
    var groupAffiliation: String = "unknown"
    var relatives: String = ""

    init(
        id: String,
        name: String,
        imageUrl: String,
        intelligence: String,
        strength: String,
        speed: String,
        durability: String,
        power: String,
        combat: String,
        fullName: String,
        alterEgos: String,
        aliases: String,
        placeOfBirth: String,
        firstAppearance: String,
        publisher: String,
        alignment: String,
        gender: String,
        race: String,
        height: String,
        weight: String,
        eyeColor: String,
        hairColor: String,
        occupation: String,
        base: String,
        groupAffiliation: String,
        relatives: String
    ) {
        self.id = id
        self.name = name
        self.imageUrl = imageUrl
        self.intelligence = intelligence
        self.strength = strength
        self.speed = speed
        self.durability = durability
        self.power = power
        self.combat = combat
        self.fullName = fullName
        self.alterEgos = alterEgos
        self.aliases = aliases
        self.placeOfBirth = placeOfBirth
        self.firstAppearance = firstAppearance
        self.publisher = publisher
        self.alignment = alignment
        self.gender = gender
        self.race = race
        self.height = height
        self.weight = weight
        self.eyeColor = eyeColor
        self.hairColor = hairColor
        self.occupation = occupation
        self.base = base
        self.groupAffiliation = groupAffiliation
        self.relatives = relatives
    }
}

extension SuperheroEntity {
    convenience init(superhero: Superhero) {
        self.init(
            id: superhero.id,
            name: superhero.name,
            imageUrl: superhero.imageUrl,
            intelligence: superhero.powerstats.intelligence,
            strength: superhero.powerstats.strength,
            speed: superhero.powerstats.speed,
            durability: superhero.powerstats.durability,
            power: superhero.powerstats.power,
            combat: superhero.powerstats.combat,
            fullName: superhero.biography.fullName,
            alterEgos: superhero.biography.alterEgos,
            aliases: superhero.biography.aliases.joined(separator: ","),
            placeOfBirth: superhero.biography.placeOfBirth,
            firstAppearance: superhero.biography.firstAppearance,
            publisher: superhero.biography.publisher,
            alignment: superhero.biography.alignment,
            gender: superhero.appearance.gender,
            race: superhero.appearance.race,
            height: superhero.appearance.height,
            weight: superhero.appearance.weight,
            eyeColor: superhero.appearance.eyeColor,
            hairColor: superhero.appearance.hairColor,
            occupation: superhero.work.occupation,
            base: superhero.work.base,
            groupAffiliation: superhero.connections.groupAffiliation,
            relatives: superhero.connections.relatives.joined(separator: ";;")
        )
    }

    func toSuperhero() -> Superhero {
        Superhero(
            id: id,
            name: name,
            imageUrl: imageUrl,
            powerstats: Powerstats(
                intelligence: intelligence,
                strength: strength,
                speed: speed,
                durability: durability,
                power: power,
                combat: combat
            ),
            biography: Biography(
                fullName: fullName,
                alterEgos: alterEgos,
                aliases: aliases.split(separator: ",").map(String.init).filter { !$0.isEmpty },
                placeOfBirth: placeOfBirth,
                firstAppearance: firstAppearance,
                publisher: publisher,
                alignment: alignment
            ),
            appearance: Appearance(
                gender: gender,
                race: race,
                height: height,
                weight: weight,
                eyeColor: eyeColor,
                hairColor: hairColor
            ),
            work: Work(
                occupation: occupation,
                base: base
            ),
            connections: Connections(
                groupAffiliation: groupAffiliation,
                relatives: relatives.components(separatedBy: ";;").filter { !$0.isEmpty }
            )
        )
    }

    func update(with superhero: Superhero) {
        name = superhero.name
        imageUrl = superhero.imageUrl
        intelligence = superhero.powerstats.intelligence
        strength = superhero.powerstats.strength
        speed = superhero.powerstats.speed
        durability = superhero.powerstats.durability
        power = superhero.powerstats.power
        combat = superhero.powerstats.combat
        fullName = superhero.biography.fullName
        alterEgos = superhero.biography.alterEgos
        aliases = superhero.biography.aliases.joined(separator: ",")
        placeOfBirth = superhero.biography.placeOfBirth
        firstAppearance = superhero.biography.firstAppearance
        publisher = superhero.biography.publisher
        alignment = superhero.biography.alignment
        gender = superhero.appearance.gender
        race = superhero.appearance.race
        height = superhero.appearance.height
        weight = superhero.appearance.weight
        eyeColor = superhero.appearance.eyeColor
        hairColor = superhero.appearance.hairColor
        occupation = superhero.work.occupation
        base = superhero.work.base
        groupAffiliation = superhero.connections.groupAffiliation
        relatives = superhero.connections.relatives.joined(separator: ";;")
    }
}
