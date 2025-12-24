import SwiftUI

extension View {
    @ViewBuilder
    func numberPadIfAvailable() -> some View {
        #if canImport(UIKit)
        self.keyboardType(.numberPad)
        #else
        self
        #endif
    }
}
