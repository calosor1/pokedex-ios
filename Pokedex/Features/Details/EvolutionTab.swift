import SwiftUI

struct EvolutionTab: View {
    let detail: PokemonDetail
    @State private var model = EvolutionModel()

    var body: some View {
        VStack(spacing: 32) {
            if model.isLoading {
                ProgressView("Loading evolutions…").frame(maxWidth: .infinity)
            } else if let error = model.errorMessage {
                Text(error).foregroundStyle(.secondary)
                Button("Try again") { Task { await model.load(detail: detail) } }
            } else {
                ForEach(model.pokemons) { pokemon in
                    NavigationLink(value: pokemon.id) {
                        PokemonCard(pokemon: pokemon)
                            .shadow(color: pokemon.primaryType.color.opacity(0.35), radius: 6, y: 8)
                    }
                    .buttonStyle(.plain)
                }
                if model.pokemons.count == 1 {
                    Text("This Pokémon has no evolutions.").foregroundStyle(.secondary)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 44)
        .padding(.bottom, 40)
        .task(id: detail.id) { await model.load(detail: detail) }
    }
}
