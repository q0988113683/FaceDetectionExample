//
//  CameraCapture.swift
//  FaceDetectionExample
//
//  Created by Polo on 2025/10/5.
//
import Foundation
import AVFoundation
import Combine

enum CameraError: Error {
    case deviceNotFound
    case cannotAddInput
    case cannotAddOutput
    
    var errorDescription: String {
        switch self {
        case .deviceNotFound:
            return "找不到相機裝置"
        case .cannotAddInput:
            return "無法加入相機輸入"
        case .cannotAddOutput:
            return "無法加入相機輸出"
        }
    }
}

final class CameraCapture: NSObject, CameraService {
   
    let session: AVCaptureSession
    
    private let sessionQueue = DispatchQueue(label: "camera.session.queue")
    private let sampleBufferOutputQueue = DispatchQueue(label: "camera.session.samplebufferqueue")
    
    private let subject = PassthroughSubject<CMSampleBuffer, Never>()
    var sampleBufferPublisher: AnyPublisher<CMSampleBuffer, Never> {
        subject.eraseToAnyPublisher()
    }
    
    override init() {
        self.session = AVCaptureSession()
        super.init()
    }
    
    func start(position: AVCaptureDevice.Position = .front) throws {
        try setupCaptureSessionInput(position: position)
        try setupCaptureSessionOutput()
        startSession()
    }
    
    private func startSession() {
        sessionQueue.async { [session] in
            session.startRunning()
        }
    }
    
    func setupCaptureSessionOutput() throws {
        session.beginConfiguration()
        session.sessionPreset = .high
        
        let videoOutput = AVCaptureVideoDataOutput()
        
        videoOutput.videoSettings = [
            kCVPixelBufferPixelFormatTypeKey as String:
                kCVPixelFormatType_32BGRA
        ]
        videoOutput.alwaysDiscardsLateVideoFrames = true
        videoOutput.setSampleBufferDelegate(self, queue: sampleBufferOutputQueue)
        guard session.canAddOutput(videoOutput) else {
            throw CameraError.cannotAddOutput
        }
        session.addOutput(videoOutput)
        session.commitConfiguration()
    }
    
    func setupCaptureSessionInput(position: AVCaptureDevice.Position = .front) throws {
        guard let device = captureDevice(for: position) else {
            throw CameraError.deviceNotFound
        }
        
        let input = try AVCaptureDeviceInput(device: device)
        guard session.canAddInput(input) else {
            throw CameraError.cannotAddInput
        }
        session.addInput(input)
        session.commitConfiguration()
    }
    
    func stop() {
        sessionQueue.async { [session] in
            session.stopRunning()
        }
    }
    
    private func captureDevice(for position: AVCaptureDevice.Position) -> AVCaptureDevice? {
        let discoverySession = AVCaptureDevice.DiscoverySession(
            deviceTypes: [.builtInWideAngleCamera],
            mediaType: .video,
            position: .unspecified
        )
        return discoverySession.devices.first { $0.position == position }
        
    }
}

extension CameraCapture: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput,
                       didOutput sampleBuffer: CMSampleBuffer,
                       from connection: AVCaptureConnection) {
        subject.send(sampleBuffer) 
    }
}
