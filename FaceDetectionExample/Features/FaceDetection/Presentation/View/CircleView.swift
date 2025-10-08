//
//  CircleView.swift
//  FaceDetectionExample
//
//  Created by Polo on 2025/10/6.
//

import SwiftUI

struct CircleView: View {
    @State private var activeIndex = 0
    private let tickCount = 60
    
    var body: some View {
        // Outer tick marks
        ZStack {
            Circle()
                .strokeBorder(lineWidth: 2)
                .foregroundStyle(.clear)
                .overlay(
                    ZStack {
                        ForEach(0..<tickCount, id: \.self) { i in
                            Capsule()
                                .fill(Color.white)
                                .frame(width: 3,
                                       height: i == activeIndex ? 48 : 10)
                                .offset(y: -150)
                                .rotationEffect(.degrees(Double(i) * 6))
                                .animation(.easeInOut(duration: 1.5), value: activeIndex)
                        }
                    }
                )
        }
        .onAppear {
            startLoop()
        }
    }
    
    private func startLoop() {
        Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { timer in
            withAnimation {
                activeIndex = (activeIndex + 1) % tickCount
            }
        }
    }
}

#Preview {
    CircleView()
}
