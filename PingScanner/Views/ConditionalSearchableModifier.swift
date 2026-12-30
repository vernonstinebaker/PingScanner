import SwiftUI

struct ConditionalSearchableModifier: ViewModifier {
    let isEnabled: Bool
    @Binding var text: String

    func body(content: Content) -> some View {
        if isEnabled {
            content.searchable(text: $text, prompt: "Filter by IP or status")
        } else {
            content
        }
    }
}
