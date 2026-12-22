#if DEBUG
import SwiftUI

struct DebugLaunchView: View {
    static func argument(_ name: String) -> String? {
        let arguments = ProcessInfo.processInfo.arguments
        guard let index = arguments.firstIndex(of: name), arguments.indices.contains(index + 1) else { return nil }
        return arguments[index + 1]
    }

    var body: some View {
        var path = NavigationPath()
        let screen = Self.argument("--screen")
        if screen == "scanner" || screen == "scanner-empty" {
            path.append(CatalogView.Route.scanner(Self.argument("--qr-url")))
        } else if screen != "catalog" && screen != "filters" {
            path.append(Int(Self.argument("--pokemon-id") ?? "54") ?? 54)
        }
        return CatalogView(initialPath: path, initialTab: initialTab, showsTypeFilter: screen == "filters")
    }

    private var initialTab: DetailView.DetailTab {
        switch Self.argument("--screen") {
        case "evolutions": .evolutions
        case "statistics": .stats
        default: .about
        }
    }
}
#endif
