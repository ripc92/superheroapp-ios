//
//  SuperheroApi.swift
//  Superhero App
//
//  Created by Richard Isaac Pérez Caycho on 21/05/2026.

import Foundation

protocol SuperheroApi: Sendable {
    func searchSuperheroes(token: String, name: String) async throws -> SearchResponseDto
    func getSuperheroDetails(token: String, id: String) async throws -> SuperheroDto
}

struct URLSessionSuperheroApi: SuperheroApi {
    static let baseURL = URL(string: "https://superheroapi.com/api/")!

    private let session: URLSession
    private let decoder: JSONDecoder

    init(session: URLSession = .shared, decoder: JSONDecoder = JSONDecoder()) {
        self.session = session
        self.decoder = decoder
    }

    func searchSuperheroes(token: String, name: String) async throws -> SearchResponseDto {
        try await get(pathComponents: [token, "search", name])
    }

    func getSuperheroDetails(token: String, id: String) async throws -> SuperheroDto {
        try await get(pathComponents: [token, id])
    }

    private func get<T: Decodable>(pathComponents: [String]) async throws -> T {
        var url = Self.baseURL
        for component in pathComponents {
            url.append(path: component)
        }

        let (data, response) = try await session.data(from: url)
        guard let httpResponse = response as? HTTPURLResponse,
              (200..<300).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }

        return try decoder.decode(T.self, from: data)
    }
}
