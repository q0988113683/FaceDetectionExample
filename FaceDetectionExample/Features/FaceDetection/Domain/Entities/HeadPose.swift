//
//  HeadPose.swift
//  FaceDetectionExample
//
//  Created by Polo on 2025/10/6.
//

import Foundation

struct HeadPose {
    let eulerX: CGFloat
    let eulerY: CGFloat
    let eulerZ: CGFloat
    static let zero = HeadPose(eulerX: 0.0, eulerY: 0.0, eulerZ: 0.0)
}
