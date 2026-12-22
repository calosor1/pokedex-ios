import SwiftUI
import SwiftData

struct CatalogView: View {
    enum Route: Hashable { case scanner(String?) }
    @Environment(\.modelContext) private var context
    @State private var model = CatalogModel()
    @State private var showsTypeFilter = false
    @State private var path: NavigationPath
    private let initialTab: DetailView.DetailTab

    init(initialPath: NavigationPath = NavigationPath(), initialTab: DetailView.DetailTab = .about,
         showsTypeFilter: Bool = false) {
        _path = State(initialValue: initialPath)
        self.initialTab = initialTab
        _showsTypeFilter = State(initialValue: showsTypeFilter)
    }

    var body: some View {
        NavigationStack(path: $path) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Spacer()
                    Menu {
                        Toggle("ID descending", isOn: $model.descending)
                        Toggle("Favorites only", isOn: $model.favoritesOnly)
                        Button("Filter by type", systemImage: "number") { showsTypeFilter = true }
                    } label: {
                        Image(systemName: "slider.horizontal.3").font(.title2).padding(8)
                    }
                    .tint(.black)
                    .accessibilityLabel("Sort and filter")
                }
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Pokédex").font(.largeTitle.bold())
                        Text("Search for a Pokémon by name").foregroundStyle(.gray).font(.subheadline)
                    }
                    Spacer()
                }
                HStack {
                    HStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                        TextField("Which Pokémon are you looking for?", text: $model.searchText)
                            .textFieldStyle(.plain)
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                            .accessibilityIdentifier("pokemonSearch")
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 12)
                    .background(Color(.systemGray6), in: RoundedRectangle(cornerRadius: 15))
                    NavigationLink(value: Route.scanner(nil)) {
                        Image(systemName: "qrcode.viewfinder").font(.largeTitle).padding(5).tint(.black)
                    }
                    .accessibilityLabel("Scan a QR code")
                }
                Spacer()
                ScrollView {
                    LazyVStack(spacing: 30) {
                        ForEach(model.filteredPokemon) { pokemon in
                            NavigationLink(value: pokemon.id) { PokemonCard(pokemon: pokemon) }
                                .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 8)
                }
                .scrollIndicators(.hidden)
                .overlay {
                    if model.isLoading && model.records.isEmpty {
                        ProgressView("Loading Pokémon…")
                    } else if model.filteredPokemon.isEmpty {
                        ContentUnavailableView.search(text: model.searchText)
                    }
                }
                .refreshable { await model.load(context: context, refresh: true) }
                if let error = model.errorMessage {
                    Text(error).font(.footnote).foregroundStyle(.secondary)
                    Button("Try again") { Task { await model.load(context: context, refresh: true) } }
                }
            }
            .padding(.horizontal)
            .padding(.top, 10)
            .navigationDestination(for: Int.self) { DetailView(pokemonID: $0, initialTab: initialTab) }
            .navigationDestination(for: Route.self) { route in
                switch route { case .scanner(let link): ScannerView(initialLink: link) }
            }
            .task { await model.load(context: context) }
            .sheet(isPresented: $showsTypeFilter) { TypeFilterView(selectedTypes: $model.selectedTypes) }
        }
        .tint(.black)
    }
}
