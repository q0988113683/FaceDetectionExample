//
//  FaceView.swift
//  FaceDetectionExample
//
//  Created by Polo on 2025/10/6.
//


import SwiftUI

struct FaceView2DView: View {
    var body: some View {
        ZStack {
            Circle()
                .stroke(lineWidth: 6)
                .foregroundStyle(.white.opacity(1))
                .frame(width: 120, height: 120)

            VStack(spacing: 10) {
                HStack(spacing: 20) {
                    Circle().fill(Color.white).frame(width: 10, height: 20)
                    Circle().fill(Color.white).frame(width: 10, height: 20)
                }
                Arc(startAngle: .degrees(20), endAngle: .degrees(160), clockwise: false)
                    .stroke(Color.white.opacity(0.8), lineWidth: 6)
                    .frame(width: 50, height: 30)
            }
        }
    }
}
