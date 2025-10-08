//
//  FaceAnimationView.swift
//  FaceDetectionExample
//
//  Created by Polo on 2025/10/6.
//
import SwiftUI

struct FaceAnimationView: View {

    var yaw: Double    // -30...30
    var pitch: Double  // -20...20
    var roll: Double   // -15...15
    
    var body: some View {
        ZStack {
            CircleView()
            VStack(spacing: 12) {
                FaceView3DView(yaw: yaw, pitch: pitch, roll: roll)
            }
        }
        .frame(width: 300, height: 300)
        .background(Color.clear.edgesIgnoringSafeArea(.all))
    }
}
