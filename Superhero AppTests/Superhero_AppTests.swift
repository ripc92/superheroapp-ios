//
//  Superhero_AppTests.swift
//  Superhero AppTests
//
//  Created by Richard Isaac Pérez Caycho on 21/05/2026.

import Testing
@testable import Superhero_App

@Suite("GetSuperheroesUseCase")
struct GetSuperheroesUseCaseTests {

    @Test("when search succeeds then return list of superheroes")
    func searchSucceeds() async throws {
        let superheroes = [
            Superhero.fixture(id: "1", name: "Batman"),
            Superhero.fixture(id: "2", name: "Superman")
        ]
        let repository = MockSuperheroRepository(searchResult: .success(superheroes))
        let useCase = GetSuperheroesUseCase(repository: repository)

        let result = await useCase()

        let value = try result.get()
        #expect(value == superheroes)
        #expect(repository.searchedNames == ["a"])
    }

    @Test("when search fails then return failure")
    func searchFails() async {
        let error = TestError.networkError
        let repository = MockSuperheroRepository(searchResult: .failure(error))
        let useCase = GetSuperheroesUseCase(repository: repository)

        let result = await useCase()

        guard case .failure(let failure) = result else {
            Issue.record("Expected failure")
            return
        }
        #expect(failure as? TestError == error)
        #expect(repository.searchedNames == ["a"])
    }
}

@Suite("SuperheroRepositoryImpl")
struct SuperheroRepositoryImplTests {

    @Test("when search succeeds then cache superheroes")
    func searchSucceedsThenCachesSuperheroes() async throws {
        let dto = SuperheroDto.fixture(id: "1", name: "Batman")
        let api = MockSuperheroApi(searchResponse: .success(
            SearchResponseDto(response: "success", results: [dto], error: nil)
        ))
        let dao = MockSuperheroDao(searchResult: .success([]))
        let repository = SuperheroRepositoryImpl(api: api, superheroDao: dao, token: Self.token)

        let result = await repository.searchSuperheroes(name: "bat")

        let superheroes = try result.get()
        #expect(superheroes.first?.name == "Batman")
        #expect(superheroes.first?.connections.relatives == ["Relative One", "Relative Two (with, comma)"])
        #expect(dao.upsertedSuperheroes.map(\.id) == ["1"])
    }

    @Test("when cached search has results then return cached superheroes")
    func cachedSearchReturnsWithoutCallingApi() async throws {
        let cachedSuperhero = Superhero.fixture(id: "2", name: "Superman")
        let api = MockSuperheroApi()
        let dao = MockSuperheroDao(searchResult: .success([cachedSuperhero]))
        let repository = SuperheroRepositoryImpl(api: api, superheroDao: dao, token: Self.token)

        let result = await repository.searchSuperheroes(name: "super")

        let superheroes = try result.get()
        #expect(superheroes.map(\.name) == ["Superman"])
        #expect(api.searchCalls.isEmpty)
    }

    @Test("when cached search is empty and api fails then return failure")
    func emptyCacheAndApiFailureReturnsFailure() async {
        let api = MockSuperheroApi(searchResponse: .failure(TestError.networkError))
        let dao = MockSuperheroDao(searchResult: .success([]))
        let repository = SuperheroRepositoryImpl(api: api, superheroDao: dao, token: Self.token)

        let result = await repository.searchSuperheroes(name: "super")

        guard case .failure = result else {
            Issue.record("Expected failure")
            return
        }
    }

    @Test("when detail fails then return cached superhero")
    func detailFailureReturnsCachedSuperhero() async throws {
        let cachedSuperhero = Superhero.fixture(id: "3", name: "Wonder Woman")
        let api = MockSuperheroApi(detailResponse: .failure(TestError.networkError))
        let dao = MockSuperheroDao(cachedById: ["3": cachedSuperhero])
        let repository = SuperheroRepositoryImpl(api: api, superheroDao: dao, token: Self.token)

        let result = await repository.getSuperheroById(id: "3")

        let superhero = try result.get()
        #expect(superhero.name == "Wonder Woman")
    }

    private static let token = "test-token"
}

private final class MockSuperheroRepository: SuperheroRepository, @unchecked Sendable {
    var searchedNames: [String] = []
    var requestedIds: [String] = []
    var searchResult: Result<[Superhero], Error>
    var detailResult: Result<Superhero, Error>

    init(
        searchResult: Result<[Superhero], Error> = .success([]),
        detailResult: Result<Superhero, Error> = .success(.fixture())
    ) {
        self.searchResult = searchResult
        self.detailResult = detailResult
    }

    func searchSuperheroes(name: String) async -> Result<[Superhero], Error> {
        searchedNames.append(name)
        return searchResult
    }

    func getSuperheroById(id: String) async -> Result<Superhero, Error> {
        requestedIds.append(id)
        return detailResult
    }
}

private final class MockSuperheroApi: SuperheroApi, @unchecked Sendable {
    var searchCalls: [(token: String, name: String)] = []
    var detailCalls: [(token: String, id: String)] = []
    var searchResponse: Result<SearchResponseDto, Error>
    var detailResponse: Result<SuperheroDto, Error>

    init(
        searchResponse: Result<SearchResponseDto, Error> = .failure(TestError.unexpectedCall),
        detailResponse: Result<SuperheroDto, Error> = .failure(TestError.unexpectedCall)
    ) {
        self.searchResponse = searchResponse
        self.detailResponse = detailResponse
    }

    func searchSuperheroes(token: String, name: String) async throws -> SearchResponseDto {
        searchCalls.append((token, name))
        return try searchResponse.get()
    }

    func getSuperheroDetails(token: String, id: String) async throws -> SuperheroDto {
        detailCalls.append((token, id))
        return try detailResponse.get()
    }
}

private final class MockSuperheroDao: SuperheroDaoProtocol, @unchecked Sendable {
    var searchedQueries: [String] = []
    var requestedIds: [String] = []
    var upsertedSuperheroes: [Superhero] = []
    var upsertedSuperhero: Superhero?
    var searchResult: Result<[Superhero], Error>
    var cachedById: [String: Superhero]

    init(
        searchResult: Result<[Superhero], Error> = .success([]),
        cachedById: [String: Superhero] = [:]
    ) {
        self.searchResult = searchResult
        self.cachedById = cachedById
    }

    func searchSuperheroes(query: String) async throws -> [Superhero] {
        searchedQueries.append(query)
        return try searchResult.get()
    }

    func getSuperheroById(id: String) async throws -> Superhero? {
        requestedIds.append(id)
        return cachedById[id]
    }

    func upsertSuperheroes(_ superheroes: [Superhero]) async throws {
        upsertedSuperheroes = superheroes
    }

    func upsertSuperhero(_ superhero: Superhero) async throws {
        upsertedSuperhero = superhero
    }
}

private enum TestError: Error, Equatable {
    case networkError
    case unexpectedCall
}

private extension Superhero {
    static func fixture(id: String = "1", name: String = "Batman") -> Superhero {
        Superhero(
            id: id,
            name: name,
            imageUrl: "https://example.com/\(id).png",
            powerstats: Powerstats(
                intelligence: "100",
                strength: "90",
                speed: "80",
                durability: "70",
                power: "60",
                combat: "50"
            ),
            biography: Biography(
                fullName: "\(name) Full",
                alterEgos: "No alter egos found.",
                aliases: ["Alias \(name)"],
                placeOfBirth: "Test City",
                firstAppearance: "Test Comics",
                publisher: "Test Publisher",
                alignment: "good"
            ),
            appearance: Appearance(
                gender: "Male",
                race: "Human",
                height: "180 cm",
                weight: "80 kg",
                eyeColor: "Blue",
                hairColor: "Black"
            ),
            work: Work(
                occupation: "Hero",
                base: "Test Base"
            ),
            connections: Connections(
                groupAffiliation: "Test Team",
                relatives: ["Relative One"]
            )
        )
    }
}

private extension SuperheroDto {
    static func fixture(id: String, name: String) -> SuperheroDto {
        SuperheroDto(
            id: id,
            name: name,
            powerstats: PowerstatsDto(
                intelligence: "100",
                strength: "90",
                speed: "80",
                durability: "70",
                power: "60",
                combat: "50"
            ),
            biography: BiographyDto(
                fullName: "\(name) Full",
                alterEgos: "No alter egos found.",
                aliases: ["Alias \(name)"],
                placeOfBirth: "Test City",
                firstAppearance: "Test Comics",
                publisher: "Test Publisher",
                alignment: "good"
            ),
            appearance: AppearanceDto(
                gender: "Male",
                race: "Human",
                height: ["180 cm"],
                weight: ["80 kg"],
                eyeColor: "Blue",
                hairColor: "Black"
            ),
            work: WorkDto(
                occupation: "Hero",
                base: "Test Base"
            ),
            connections: ConnectionsDto(
                groupAffiliation: "Test Team",
                relatives: "Relative One, Relative Two (with, comma)"
            ),
            image: ImageDto(url: "https://example.com/\(id).png")
        )
    }
}
