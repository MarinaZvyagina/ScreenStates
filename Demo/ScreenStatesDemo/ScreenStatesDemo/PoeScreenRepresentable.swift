import SwiftUI
import UIKit

/// Hosts the UIKit `PoeViewController` (inside a `UINavigationController`
/// for a matching nav bar) so it can sit alongside the other screens in
/// the demo's `TabView` -- the same bridge `KyloRenScreenRepresentable`
/// uses.
struct PoeScreenRepresentable: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UINavigationController {
        UINavigationController(rootViewController: PoeViewController())
    }

    func updateUIViewController(_ uiViewController: UINavigationController, context: Context) {}
}
