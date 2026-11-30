import SwiftUI

// MARK: - Text+init(whatsNewText:)

extension Text {
    
    /// Creates a new instance of `Text` from a `WhatsNew.Text` instance
    /// - Parameter whatsNewText: The WhatsNew Text
    init(
        whatsNewText: WhatsNew.Text
    ) {
        self.init(AttributedString(whatsNewText.attributedString))
    }
    
}
