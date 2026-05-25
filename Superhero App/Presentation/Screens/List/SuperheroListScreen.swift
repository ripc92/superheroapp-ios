//
//  SuperheroListScreen.swift
//  Superhero App
//
//  Created by Richard Isaac Pérez Caycho on 21/05/2026.

import SwiftUI

struct SuperheroListScreen: View {
    @StateObject private var viewModel: SuperheroListViewModel
    @FocusState private var isSearchFocused: Bool
    @State private var isSearchFieldVisible = true

    let onSuperheroClick: (String) -> Void

    init(
        getSuperheroesUseCase: GetSuperheroesUseCase,
        onSuperheroClick: @escaping (String) -> Void
    ) {
        _viewModel = StateObject(
            wrappedValue: SuperheroListViewModel(
                getSuperheroesUseCase: getSuperheroesUseCase
            )
        )
        self.onSuperheroClick = onSuperheroClick
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 0) {
                    SearchField(
                        search: $viewModel.searchText,
                        isFocused: $isSearchFocused,
                        onSearch: viewModel.search
                    )
                    .id(SearchAnchor.id)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 12)
                    .background(
                        SearchVisibilityReader()
                            .onPreferenceChange(SearchVisibilityPreferenceKey.self) { isVisible in
                                withAnimation(.easeInOut(duration: 0.18)) {
                                    isSearchFieldVisible = isVisible
                                }
                            }
                    )

                    content
                }
            }
            .background(EmeraldHeroColor.backgroundMain.ignoresSafeArea())
            .coordinateSpace(name: SearchVisibilityReader.coordinateSpaceName)
            .scrollDismissesKeyboard(.interactively)
            .onChange(of: isSearchFocused) { _, isFocused in
                guard isFocused else { return }
                withAnimation(.snappy(duration: 0.25)) {
                    proxy.scrollTo(SearchAnchor.id, anchor: .top)
                }
            }
            .toolbar {
                if !isSearchFieldVisible {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            withAnimation(.snappy(duration: 0.25)) {
                                proxy.scrollTo(SearchAnchor.id, anchor: .top)
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) {
                                isSearchFocused = true
                            }
                        } label: {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(EmeraldHeroColor.tealSecondary)
                        }
                        .accessibilityLabel("Ir a buscar")
                    }
                }
            }
        }
        .navigationTitle("Superheroes")
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.uiState {
        case .loading:
            ProgressView()
                .tint(EmeraldHeroColor.tealSecondary)
                .frame(maxWidth: .infinity)
                .padding(.top, 80)
        case .success(let superheroes):
            if superheroes.isEmpty {
                EmptyState()
            } else {
                SuperheroList(
                    superheroes: superheroes,
                    onSuperheroClick: onSuperheroClick
                )
            }
        case .error(let message):
            ErrorState(message: message, onRetry: viewModel.retry)
        }
    }
}

private struct SuperheroList: View {
    let superheroes: [Superhero]
    let onSuperheroClick: (String) -> Void

    var body: some View {
        LazyVStack(spacing: 0) {
            ForEach(superheroes) { superhero in
                SuperheroItem(
                    superhero: superhero,
                    onSuperheroClick: onSuperheroClick
                )
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
            }
        }
        .padding(.bottom, 16)
        .background(EmeraldHeroColor.backgroundMain)
    }
}

private enum SearchAnchor {
    static let id = "search-field"
}

private struct SearchVisibilityReader: View {
    static let coordinateSpaceName = "list-scroll"

    var body: some View {
        GeometryReader { proxy in
            let frame = proxy.frame(in: .named(Self.coordinateSpaceName))

            return Color.clear.preference(
                key: SearchVisibilityPreferenceKey.self,
                value: frame.maxY > 10
            )
        }
    }
}

private struct SearchVisibilityPreferenceKey: PreferenceKey {
    static var defaultValue = true

    static func reduce(value: inout Bool, nextValue: () -> Bool) {
        value = nextValue()
    }
}

private struct SearchField: View {
    @Binding var search: String
    let isFocused: FocusState<Bool>.Binding
    let onSearch: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            TextField("Buscar heroe...", text: $search)
                .textInputAutocapitalization(.words)
                .submitLabel(.search)
                .foregroundStyle(EmeraldHeroColor.textPrimary)
                .tint(EmeraldHeroColor.tealSecondary)
                .focused(isFocused)
                .onSubmit(onSearch)

            Button(action: onSearch) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(EmeraldHeroColor.tealSecondary)
                    .frame(width: 32, height: 32)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Buscar")
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(EmeraldHeroColor.backgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(EmeraldHeroColor.borderSutil, lineWidth: 1)
        }
    }
}

private struct EmptyState: View {
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 32, weight: .semibold))
                .foregroundStyle(EmeraldHeroColor.tealSecondary)

            Text("No se encontraron heroes")
                .font(.headline)
                .foregroundStyle(EmeraldHeroColor.textPrimary)

            Text("Prueba con otro nombre o publisher.")
                .font(.subheadline)
                .foregroundStyle(EmeraldHeroColor.textSecondary)
        }
        .multilineTextAlignment(.center)
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private struct ErrorState: View {
    let message: String
    let onRetry: () -> Void

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 30, weight: .semibold))
                .foregroundStyle(EmeraldHeroColor.statusError)

            Text(message)
                .font(.body)
                .foregroundStyle(EmeraldHeroColor.statusError)

            Button(action: onRetry) {
                Label("Reintentar", systemImage: "arrow.clockwise")
                    .font(.callout.weight(.semibold))
            }
            .buttonStyle(.borderedProminent)
            .tint(EmeraldHeroColor.emeraldPrimary)
        }
        .multilineTextAlignment(.center)
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private struct SuperheroItem: View {
    let superhero: Superhero
    let onSuperheroClick: (String) -> Void

    var body: some View {
        Button {
            onSuperheroClick(superhero.id)
        } label: {
            HStack(spacing: 16) {
                AsyncHeroImage(urlString: superhero.imageUrl, contentMode: .fill)
                    .frame(width: 80, height: 80)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                VStack(alignment: .leading, spacing: 5) {
                    Text(superhero.name)
                        .font(.headline)
                        .foregroundStyle(EmeraldHeroColor.textPrimary)
                        .lineLimit(1)

                    Text(superhero.biography.publisher)
                        .font(.caption)
                        .foregroundStyle(EmeraldHeroColor.textSecondary)
                        .lineLimit(1)

                    HStack(spacing: 5) {
                        Image(systemName: "bolt.fill")
                            .font(.system(size: 11, weight: .bold))
                        Text("Power: \(superhero.powerstats.power)")
                            .font(.caption2.weight(.medium))
                    }
                    .foregroundStyle(EmeraldHeroColor.goldImpact.opacity(0.85))
                }

                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(EmeraldHeroColor.textSecondary.opacity(0.7))
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(EmeraldHeroColor.backgroundCard)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(EmeraldHeroColor.borderSutil.opacity(0.5), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
    }
}
