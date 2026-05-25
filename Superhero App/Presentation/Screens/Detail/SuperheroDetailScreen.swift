//
//  SuperheroDetailScreen.swift
//  Superhero App
//
//  Created by Richard Isaac Pérez Caycho on 21/05/2026.

import SwiftUI

struct SuperheroDetailScreen: View {
    @StateObject private var viewModel: SuperheroDetailViewModel
    @State private var navigationTitleText = ""

    init(superheroId: String, getSuperheroByIdUseCase: GetSuperheroByIdUseCase) {
        _viewModel = StateObject(
            wrappedValue: SuperheroDetailViewModel(
                superheroId: superheroId,
                getSuperheroByIdUseCase: getSuperheroByIdUseCase
            )
        )
    }

    var body: some View {
        ZStack {
            EmeraldHeroColor.backgroundMain
                .ignoresSafeArea()

            content
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle(self.navigationTitleText)
    }
 
    @ViewBuilder
    private var content: some View {
        switch viewModel.uiState {
        case .loading:
            ProgressView()
                .tint(EmeraldHeroColor.tealSecondary)
        case .success(let superhero):
            SuperheroDetailContent(superhero: superhero) { title in
                guard title != navigationTitleText else { return }
                
                withAnimation {
                    navigationTitleText = title
                }
            }
        case .error(let message):
            Text(message)
                .font(.body)
                .foregroundStyle(EmeraldHeroColor.statusError)
                .multilineTextAlignment(.center)
                .padding(24)
        }
    }
}

private struct SuperheroDetailContent: View {
    let superhero: Superhero
    let onNavigationTitleChange: (String) -> Void
    private let expandedHeaderHeight: CGFloat = 350

    var body: some View {
        ZStack(alignment: .top) {
            ScrollView {
                ParallaxHeroImage(
                    imageUrl: superhero.imageUrl,
                    height: expandedHeaderHeight
                )
                .frame(height: expandedHeaderHeight)

                VStack(alignment: .leading, spacing: 0) {
                    Text(superhero.name)
                        .font(.largeTitle.weight(.regular))
                        .foregroundStyle(EmeraldHeroColor.textPrimary)
                        .padding(.top, 18)
                        .background {
                            TitlePositionReader()
                                .onPreferenceChange(TitlePositionPreferenceKey.self) { titleMinY in
                                    self.onNavigationTitleChange(titleMinY < 32 ? superhero.name : "")
                                }
                        }

                    Text(superhero.biography.publisher)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(EmeraldHeroColor.tealSecondary)
                        .padding(.top, 2)

                    InfoCard(title: "Biografia") {
                        DetailRow(label: "Nombre real", value: superhero.biography.fullName)
                        DetailRow(label: "Alias", value: aliasesText)
                        DetailRow(label: "Lugar de nacimiento", value: superhero.biography.placeOfBirth)
                        DetailRow(label: "Primera aparicion", value: superhero.biography.firstAppearance)
                        DetailRow(label: "Bando", value: superhero.biography.alignment.capitalized)
                    }
                    .padding(.top, 24)

                    InfoCard(title: "Apariencia") {
                        HStack(alignment: .top, spacing: 18) {
                            VStack(alignment: .leading, spacing: 0) {
                                DetailRow(label: "Genero", value: superhero.appearance.gender)
                                DetailRow(label: "Raza", value: superhero.appearance.race)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)

                            VStack(alignment: .leading, spacing: 0) {
                                DetailRow(label: "Ojos", value: superhero.appearance.eyeColor)
                                DetailRow(label: "Cabello", value: superhero.appearance.hairColor)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }

                        DetailRow(label: "Altura", value: superhero.appearance.height)
                        DetailRow(label: "Peso", value: superhero.appearance.weight)
                    }
                    .padding(.top, 16)

                    InfoCard(title: "Estadisticas de Poder") {
                        PowerStatItem(label: "Inteligencia", value: superhero.powerstats.intelligence)
                        PowerStatItem(label: "Fuerza", value: superhero.powerstats.strength)
                        PowerStatItem(label: "Velocidad", value: superhero.powerstats.speed)
                        PowerStatItem(label: "Durabilidad", value: superhero.powerstats.durability)
                        PowerStatItem(label: "Poder", value: superhero.powerstats.power)
                        PowerStatItem(label: "Combate", value: superhero.powerstats.combat)
                    }
                    .padding(.top, 16)

                    InfoCard(title: "Trabajo y Conexiones") {
                        DetailRow(label: "Ocupacion", value: superhero.work.occupation)
                        DetailRow(label: "Base", value: superhero.work.base)
                        DetailRow(label: "Grupos", value: superhero.connections.groupAffiliation)

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Familiares")
                                .font(.caption.weight(.medium))
                                .foregroundStyle(EmeraldHeroColor.textSecondary.opacity(0.7))

                            if superhero.connections.relatives.isEmpty {
                                Text("Ninguno")
                                    .font(.body)
                                    .foregroundStyle(EmeraldHeroColor.textPrimary)
                            } else {
                                ForEach(superhero.connections.relatives, id: \.self) { relative in
                                    Text("* \(relative)")
                                        .font(.body)
                                        .foregroundStyle(EmeraldHeroColor.textPrimary)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                        }
                        .padding(.vertical, 2)
                    }
                    .padding(.top, 16)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 32)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(EmeraldHeroColor.backgroundMain)
                .offset(y: -24)
            }
            .coordinateSpace(name: "detail-scroll")
        }
        .ignoresSafeArea(edges: .top)
        .contentShape(Rectangle())
    }

    private var aliasesText: String {
        let aliases = superhero.biography.aliases
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty && $0 != "-" }

        return aliases.isEmpty ? "Ninguno" : aliases.joined(separator: ", ")
    }
}

private struct ParallaxHeroImage: View {
    let imageUrl: String
    let height: CGFloat

    var body: some View {
        GeometryReader { proxy in
            let minY = proxy.frame(in: .named("detail-scroll")).minY
            let pullDown = max(minY, 0)
            let scrollUp = max(-minY, 0)

            ZStack(alignment: .bottomLeading) {
                AsyncHeroImage(urlString: imageUrl, contentMode: .fill)
                    .frame(height: height + pullDown)
                    .frame(maxWidth: .infinity)
                    .clipped()
                    .offset(y: minY > 0 ? -pullDown : scrollUp * 0.42)

                LinearGradient(
                    colors: [
                        .clear,
                        EmeraldHeroColor.backgroundMain.opacity(0.28),
                        EmeraldHeroColor.backgroundMain
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )

            }
            .frame(height: height + pullDown)
            .offset(y: -pullDown)
            .allowsHitTesting(false)
        }
        .frame(height: height)
    }
}

private struct TitlePositionReader: View {
    var body: some View {
        GeometryReader { proxy in
            Color.clear.preference(
                key: TitlePositionPreferenceKey.self,
                value: proxy.frame(in: .named("detail-scroll")).minY
            )
        }
    }
}

private struct TitlePositionPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = .greatestFiniteMagnitude

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

private struct InfoCard<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
                .foregroundStyle(EmeraldHeroColor.textPrimary)

            content
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(EmeraldHeroColor.backgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(EmeraldHeroColor.borderSutil.opacity(0.3), lineWidth: 1)
        }
    }
}

private struct DetailRow: View {
    let label: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label)
                .font(.caption.weight(.medium))
                .foregroundStyle(EmeraldHeroColor.textSecondary.opacity(0.7))

            Text(value)
                .font(.body)
                .foregroundStyle(EmeraldHeroColor.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 2)
    }
}

private struct PowerStatItem: View {
    let label: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(label)
                    .font(.body)
                    .foregroundStyle(EmeraldHeroColor.textSecondary)

                Spacer(minLength: 12)

                Text(displayValue)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(EmeraldHeroColor.goldImpact)
            }

            ProgressView(value: progress)
                .progressViewStyle(.linear)
                .tint(EmeraldHeroColor.goldImpact)
                .scaleEffect(x: 1, y: 1.25, anchor: .center)
                .background(EmeraldHeroColor.borderSutil.opacity(0.25))
                .clipShape(Capsule())
        }
        .padding(.vertical, 6)
    }

    private var displayValue: String {
        if value == "unknown" || value == "null" {
            return "0"
        }
        return value
    }

    private var progress: Double {
        let number = Double(value) ?? 0
        return min(max(number / 100, 0), 1)
    }
}
