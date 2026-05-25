//
//  SearchResponseDto.swift
//  Superhero App
//
//  Created by Richard Isaac Pérez Caycho on 21/05/2026.

struct SearchResponseDto: Decodable, Sendable {
    let response: String
    let results: [SuperheroDto]?
    let error: String?
}
