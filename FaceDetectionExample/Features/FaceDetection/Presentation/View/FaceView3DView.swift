//
//  FaceView3D.swift
//  FaceDetectionExample
//
//  Created by Polo on 2025/10/6.
//

import SwiftUI

struct FaceView3DView: View {
    // 左右擺頭（Yaw）、上下俯仰（Pitch）、Z 軸滾轉（Roll）
    var yaw: Double    // -30...30
    var pitch: Double  // -20...20
    var roll: Double   // -15...15
    var perspective: CGFloat = 1.0 // 0~1 越大透視越明顯

    var body: some View {
        FaceView2DView()
            // 先做俯仰（X 軸）
            .rotation3DEffect(.degrees(pitch),
                              axis: (x: 1, y: 0, z: 0),
                              anchor: .center,
                              perspective: perspective)
            // 再做左右（Y 軸）
            .rotation3DEffect(.degrees(yaw),
                              axis: (x: 0, y: 1, z: 0),
                              anchor: .center,
                              perspective: perspective)
            // 最後做 Z 軸滾轉
            .rotationEffect(.degrees(roll))
            .animation(.interpolatingSpring(stiffness: 220, damping: 22), value: yaw)
            .animation(.interpolatingSpring(stiffness: 220, damping: 22), value: pitch)
            .animation(.interpolatingSpring(stiffness: 220, damping: 22), value: roll)
    }
}
