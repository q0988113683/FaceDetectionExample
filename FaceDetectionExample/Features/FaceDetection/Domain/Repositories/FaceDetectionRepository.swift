//
//  FaceDetectionRepository.swift
//  FaceDetectionExample
//
//  Created by Polo on 2025/10/6.
//

import Foundation
import Combine
import AVFoundation

protocol FaceDetectionRepository {
    var posePublisher: AnyPublisher<HeadPose, Error> { get }
    var session: AVCaptureSession { get }
    func startCamera() throws
    func stopCamera()
}
