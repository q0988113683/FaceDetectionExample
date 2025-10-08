//
//  MLKitFaceDetectionRepository.swift
//  FaceDetectionExample
//
//  Created by Polo on 2025/10/7.
//

import AVFoundation
import Combine
import Foundation

final class MLKitFaceDetectionRepository: FaceDetectionRepository {
   
    
    
    private let dataSource: MLKitFaceDetectionDataSource
    private var cancellables = Set<AnyCancellable>()
    private let cameraService: CameraService
    private let fpsTimeInterval = 1.0 / 10.0
    
    private let poseSubject = PassthroughSubject<HeadPose, Error>()
    var posePublisher: AnyPublisher<HeadPose, Error> {
        poseSubject.eraseToAnyPublisher()
    }
    
    var session: AVCaptureSession {
        cameraService.session
    }
    
    init(dataSource: MLKitFaceDetectionDataSource, cameraService: CameraService)
    {
        self.dataSource = dataSource
        self.cameraService = cameraService
        setupObserver()
    }
    
    func setupObserver() {
        
        cameraService.sampleBufferPublisher
                .throttle(for: .seconds(fpsTimeInterval), scheduler: DispatchQueue.global(qos: .userInitiated), latest: true)
                .flatMap { [weak self] sampleBuffer -> AnyPublisher<HeadPose?, Never> in
                    guard let strongSelf = self else { return Empty<HeadPose?, Never>().eraseToAnyPublisher() }
                    return strongSelf.dataSource.process(sampleBuffer: sampleBuffer, cameraPosition: .front)
                }
                .compactMap { $0 }
                .replaceError(with: HeadPose.zero)
                .sink { [weak self] pose in
                    guard let strongSelf = self else { return }
                    strongSelf.poseSubject.send(pose)
                }
                .store(in: &cancellables)
    }

    func startCamera() throws {
        try cameraService.start(position: .front)
    }
    
    func stopCamera() {
        cameraService.stop()
    }
}
