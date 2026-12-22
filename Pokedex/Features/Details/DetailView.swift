import SwiftUI
import SwiftData

struct DetailView: View {
    let pokemonID: Int
    @Environment(\.modelContext) private var context
    @State private var model = DetailModel()
    @State private var selectedTab = DetailTab.about
    @State private var isFavorite = false
    @State private var favoriteError: String?

    enum DetailTab: String, CaseIterable {
        case about = "About"
        case stats = "Statistics"
        case evolutions = "Evolutions"
    }

    init(pokemonID: Int, initialTab: DetailTab = .about) {
        self.pokemonID = pokemonID
        _selectedTab = State(initialValue: initialTab)
    }

    var body: some View {
        Group {
            if let detail = model.detail {
                content(detail)
            } else if model.isLoading {
                ProgressView("Loading…")
            } else {
                ContentUnavailableView {
                    Label("Unable to load Pokémon", systemImage: "wifi.exclamationmark")
                } description: {
                    Text(model.errorMessage ?? "This Pokémon is unavailable.")
                } actions: {
                    Button("Try again") { Task { await model.load(id: pokemonID) } }
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .task(id: pokemonID) {
            await model.load(id: pokemonID)
            isFavorite = (try? PokemonStore(context: context).isFavorite(id: pokemonID)) ?? false
        }
        .alert("Favorites", isPresented: Binding(get: { favoriteError != nil }, set: { if !$0 { favoriteError = nil } })) {
            Button("Close", role: .cancel) { favoriteError = nil }
        } message: { Text(favoriteError ?? "") }
    }

    private func content(_ detail: PokemonDetail) -> some View {
        VStack(spacing: 0) {
            Text(detail.pokemon.name)
                .font(.system(size: 72, weight: .bold))
                .foregroundStyle(.white.opacity(0.2))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .padding(.horizontal, 16)
                .padding(.top, 40)
            HStack(spacing: 16) {
                PokemonArtwork(pokemon: detail.pokemon).frame(width: 120, height: 120)
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(detail.pokemon.number).font(.subheadline).foregroundStyle(.black)
                        Button {
                            do { isFavorite = try PokemonStore(context: context).toggleFavorite(detail.pokemon) }
                            catch { favoriteError = "Unable to save this favorite." }
                        } label: {
                            Image(systemName: isFavorite ? "heart.fill" : "heart").foregroundStyle(.red)
                        }
                        .accessibilityLabel(isFavorite ? "Remove from favorites" : "Add to favorites")
                    }
                    Text(detail.pokemon.name)
                        .font(.title.bold())
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    HStack(spacing: 6) {
                        ForEach(detail.pokemon.types) { TypeBadge(type: $0) }
                    }
                }
            }
            .padding(.top)
            .padding(.bottom)
            Spacer()
            HStack(spacing: 0) {
                ForEach(DetailTab.allCases, id: \.self) { tab in
                    Button { selectedTab = tab } label: {
                        Text(tab.rawValue)
                            .font(.subheadline.weight(selectedTab == tab ? .semibold : .regular))
                            .foregroundStyle(.white.opacity(selectedTab == tab ? 1 : 0.55))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                    .accessibilityAddTraits(selectedTab == tab ? .isSelected : [])
                }
            }
            ScrollView {
                Group {
                    switch selectedTab {
                    case .about: AboutTab(detail: detail)
                    case .stats: StatisticsTab(detail: detail)
                    case .evolutions: EvolutionTab(detail: detail)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.background, in: UnevenRoundedRectangle(topLeadingRadius: 24, topTrailingRadius: 24))
            .ignoresSafeArea(edges: .bottom)
        }
        .background(detail.pokemon.primaryType.gradient.ignoresSafeArea())
    }
}
