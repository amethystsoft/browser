//
//  MainBackground.swift
//  Browser
//
//  Created by Mia Koring on 27.11.24.
//

import SwiftUI

struct BackgroundView<C: View>: View {
    let content: C
    let background: AngularGradient
    @Environment(\.accessibilityReduceMotion) var reduceMotion

    init(_ background: AngularGradient? = nil, shouldRotate: Bool = true, @ViewBuilder content: () -> C) {
        self.content = content()
        self.background = background ?? AngularGradient(stops:[.init(color: .myPurple, location: 0), .init(color: .myPurple.mix(with: .mainColorMix, by: 0.07), location: 0.5), .init(color: .myPurple, location: 1)], center: .center)
    }

    var body: some View {
        ZStack {
            background
            content
        }
    }
}

#Preview {
    BackgroundView(nil, shouldRotate: true) {
        Text("Test")
    }
}
