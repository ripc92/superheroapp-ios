//
//  LocalSecrets.swift
//  Superhero App
//

import Foundation

enum LocalSecrets {
    static var superheroApiToken: String {
        GeneratedSecrets.superheroApiToken
    }
}
