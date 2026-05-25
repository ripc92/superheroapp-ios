//
//  AsyncHeroImage.swift
//  Superhero App
//
//  Created by Richard Isaac Pérez Caycho on 21/05/2026.

import SwiftUI

struct AsyncHeroImage: View {
    let urlString: String
    let contentMode: ContentMode

    var body: some View {
        AsyncImage(url: URL(string: urlString)) { phase in
            switch phase {
            case .empty:
                ZStack {
                    EmeraldHeroColor.backgroundCardActive
                    ProgressView()
                        .tint(EmeraldHeroColor.tealSecondary)
                }
            case .success(let image):
                image
                    .resizable()
                    .aspectRatio(contentMode: contentMode)
            case .failure:
                ZStack {
                    EmeraldHeroColor.backgroundCardActive
                    Image(systemName: "person.crop.square")
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundStyle(EmeraldHeroColor.textSecondary)
                }
            @unknown default:
                EmeraldHeroColor.backgroundCardActive
            }
        }
    }
}
