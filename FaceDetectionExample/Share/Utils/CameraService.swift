//
//  CameraService.swift
//  FaceDetectionExample
//
//  Created by Polo on 2025/10/8.
//

import AVFoundation
import Combine

protocol CameraService {
    var session: AVCaptureSession { get }
    var sampleBufferPublisher: AnyPublisher<CMSampleBuffer, Never> { get }
    func start(position: AVCaptureDevice.Position) throws
    func stop()
}

