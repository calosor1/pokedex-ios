import SwiftUI

struct PokemonCard: View {
    let pokemon: Pokemon

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text(pokemon.number).font(.caption.bold())
                    if pokemon.isFavorite { Image(systemName: "heart.fill").foregroundStyle(.red) }
                }
                .foregroundStyle(.black)
                Text(pokemon.name)
                    .font(.title.bold())
                    .foregroundStyle(.white)
                    .padding(.bottom)
                HStack {
                    ForEach(pokemon.types) { TypeBadge(type: $0) }
                }
            }
            Spacer()
            PokemonArtwork(pokemon: pokemon)
                .frame(width: 150, height: 150)
                .offset(y: -30)
        }
        .padding(.horizontal)
        .background {
            RoundedRectangle(cornerRadius: 20)
                .fill(LinearGradient(colors: [pokemon.primaryType.color.opacity(0.58), pokemon.primaryType.color],
                                     startPoint: .top, endPoint: .bottom))
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(pokemon.number), \(pokemon.name), \(pokemon.types.map(\.name).joined(separator: ", "))")
    }
}

struct PokemonArtwork: View {
    let pokemon: Pokemon

    var body: some View {
        AsyncImage(url: pokemon.imageURL) { phase in
            switch phase {
            case .empty: ProgressView()
            case .success(let image): image.resizable().scaledToFit()
            case .failure: Image(systemName: "questionmark.circle").font(.largeTitle).foregroundStyle(.white.opacity(0.7))
            @unknown default: EmptyView()
            }
        }
        .accessibilityHidden(true)
    }
}

struct TypeBadge: View {
    let type: PokemonType

    var body: some View {
        HStack(spacing: 0) {
            Image(type.rawValue).resizable().scaledToFit().frame(width: 20, height: 20)
            Text(type.name)
        }
        .padding(.horizontal, 5)
        .padding(.vertical, 5)
        .background(type.color)
        .foregroundStyle(.white)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

extension Pokemon {
    var primaryType: PokemonType { types.first ?? .normal }
}

extension PokemonType {
    var color: Color { Color(rawValue) }
    var gradient: LinearGradient {
        LinearGradient(colors: [color.opacity(0.6), color], startPoint: .top, endPoint: .bottom)
    }
}
