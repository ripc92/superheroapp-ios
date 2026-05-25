//
//  SuperheroRepository.swift
//  Superhero App
//
//  Created by Richard Isaac Pérez Caycho on 21/05/2026.

protocol SuperheroRepository: Sendable {
    func searchSuperheroes(name: String) async -> Result<[Superhero], Error>
    func getSuperheroById(id: String) async -> Result<Superhero, Error>
}
