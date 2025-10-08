//
//  CircleDottedView.swift
//  FaceDetectionExample
//
//  Created by Polo on 2025/10/6.
//

import SwiftUI

struct CircleLineView: View {
    var progress = -1
    private let lineWidth: CGFloat = 8
    private let dashCount = 8
    private var dashFraction: CGFloat { 1 / CGFloat(2 * dashCount) }
    
    var body: some View {
        ZStack {
            ForEach(0..<dashCount, id: \.self) { i in
                Circle()
                    .trim(from: CGFloat(i) / CGFloat(dashCount),
                          to: CGFloat(i) / CGFloat(dashCount) + dashFraction)
                    .stroke(progress >= i ? Color.orange : Color.clear,
                            style: StrokeStyle(lineWidth: lineWidth,
                                               lineCap: .round))
                    .rotationEffect(.degrees(-100))
            }
        }.scaleEffect(0.9)
    }
}

#Preview {
    CircleView()
}
