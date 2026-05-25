//
//  Superhero.swift
//  Superhero App
//
//  Created by Richard Isaac Pérez Caycho on 20/05/2026.

struct Superhero: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let imageUrl: String
    let powerstats: Powerstats
    let biography: Biography
    let appearance: Appearance
    let work: Work
    let connections: Connections
}

struct Powerstats: Hashable, Sendable {
    let intelligence: String
    let strength: String
    let speed: String
    let durability: String
    let power: String
    let combat: String
}

struct Biography: Hashable, Sendable {
    let fullName: String
    let alterEgos: String
    let aliases: [String]
    let placeOfBirth: String
    let firstAppearance: String
    let publisher: String
    let alignment: String
}

struct Appearance: Hashable, Sendable {
    let gender: String
    let race: String
    let height: String
    let weight: String
    let eyeColor: String
    let hairColor: String
}

struct Work: Hashable, Sendable {
    let occupation: String
    let base: String
}

struct Connections: Hashable, Sendable {
    let groupAffiliation: String
    let relatives: [String]
}
