import SwiftUI

struct ScannerView: View {
    var initialLink: String? = nil
    @State private var model = ScannerModel()
    @State private var showsCamera = false
    @State private var showsLinkEntry = false
    @State private var pokemonLink = ""

    private var headline: String {
        model.detail.map { "It’s\n\($0.pokemon.name)!" } ?? "Who’s\nthat Pokémon?"
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 15) {
                VStack(spacing: 0) {
                    Text(headline)
                        .font(.largeTitle.bold()).foregroundStyle(.yellow)
                        .multilineTextAlignment(.center)
                        .padding().frame(maxWidth: .infinity)
                    ZStack {
                        Image("who_pokemon_3").resizable().scaledToFill()
                        if let detail = model.detail {
                            NavigationLink(value: detail.id) {
                                ScannedPokemonCard(detail: detail)
                            }
                            .buttonStyle(.plain)
                        } else if model.isLoading {
                            ProgressView("Loading…")
                        } else if let error = model.errorMessage {
                            Text(error).foregroundStyle(.yellow).padding()
                        }
                    }
                    .frame(height: 210)
                    .frame(maxWidth: .infinity)
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 24))
                }
                .frame(maxWidth: .infinity)
                .background(.red, in: RoundedRectangle(cornerRadius: 24))
                .clipShape(RoundedRectangle(cornerRadius: 24))
                VStack(spacing: 15) {
                    Text("Summary:").font(.title).multilineTextAlignment(.center)
                    Text(model.detail?.description ?? "Once you scan a code, you’ll find a description of the Pokémon you discovered here!")
                        .font(.headline).multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding()
                }
                .foregroundStyle(.white)
                .padding()
                .frame(maxWidth: .infinity)
                .background(.red, in: RoundedRectangle(cornerRadius: 24))
                Button { showsCamera = true } label: {
                    Label("Scan a QR code", systemImage: "qrcode.viewfinder")
                        .font(.headline).frame(maxWidth: .infinity).padding()
                }
                .buttonStyle(.borderedProminent)
                .tint(.black)
                .disabled(model.isLoading)
                HStack {
                    Button {
                        model.reset()
                        showsCamera = true
                    } label: {
                        Text("Scan again").font(.headline).frame(maxWidth: .infinity).padding(.vertical)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.red)
                    Spacer()
                    Button {
                        model.reset()
                        pokemonLink = ""
                    } label: {
                        Text("Clear").font(.headline).frame(maxWidth: .infinity).padding(.vertical)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.red)
                }
                .foregroundStyle(.white)
                .disabled(model.isLoading)
                Button("Open a Pokémon link") { showsLinkEntry = true }
                    .font(.footnote)
                    .padding(.top, 4)
            }
            .padding()
        }
        .navigationTitle("QR Scanner")
        .navigationBarTitleDisplayMode(.inline)
        .task { if let initialLink { await model.scan(initialLink) } }
        .sheet(isPresented: $showsCamera) {
            CameraSheet { value in
                showsCamera = false
                Task { await model.scan(value) }
            }
        }
        .sheet(isPresented: $showsLinkEntry) {
            NavigationStack {
                Form {
                    TextField("https://mapi.cegeplabs.qc.ca/…", text: $pokemonLink)
                        .keyboardType(.URL).textInputAutocapitalization(.never).autocorrectionDisabled()
                    Button("Look up Pokémon") {
                        showsLinkEntry = false
                        Task { await model.scan(pokemonLink) }
                    }
                    .disabled(pokemonLink.isEmpty || model.isLoading)
                }
                .navigationTitle("Open Pokémon link")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Cancel") { showsLinkEntry = false } }
                }
            }
            .presentationDetents([.medium])
        }
    }
}

private struct ScannedPokemonCard: View {
    let detail: PokemonDetail

    var body: some View {
        HStack(alignment: .center, spacing: 30) {
            PokemonArtwork(pokemon: detail.pokemon).frame(width: 120, height: 120)
            VStack(alignment: .leading, spacing: 8) {
                Text(detail.pokemon.number).font(.subheadline).foregroundStyle(.black)
                Text(detail.pokemon.name).font(.title2.bold()).foregroundStyle(.white)
                Text(detail.species).font(.title3.bold()).foregroundStyle(.white)
                HStack(spacing: 8) {
                    ForEach(detail.pokemon.types) { type in
                        Text(type.name).font(.caption)
                            .padding(.horizontal, 10).padding(.vertical, 6)
                            .background(type.color, in: RoundedRectangle(cornerRadius: 8))
                            .foregroundStyle(.white)
                    }
                }
            }
            .offset(x: 25)
        }
        .padding(.vertical)
    }
}
