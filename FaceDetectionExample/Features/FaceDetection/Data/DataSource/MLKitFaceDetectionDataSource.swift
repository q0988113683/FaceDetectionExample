//
//  MLKitFaceDetectionDataSource.swift
//  FaceDetectionExample
//
//  Created by Polo on 2025/10/6.
//

import AVFoundation
import Combine
import Foundation
import MLKitFaceDetection
import MLKitVision

final class MLKitFaceDetectionDataSource {

    private let detector: FaceDetector
    
    init() {
        let options = FaceDetectorOptions()
        options.performanceMode = .fast
        options.landmarkMode = .none
        options.classificationMode = .none
        options.contourMode = .none
        options.minFaceSize = 0.15
        options.isTrackingEnabled = true
        self.detector = FaceDetector.faceDetector(options: options)
    }
    
    func process(sampleBuffer: CMSampleBuffer, cameraPosition: AVCaptureDevice.Position) -> AnyPublisher<HeadPose?, Never> {
        let visionImage = VisionImage(buffer: sampleBuffer)
        visionImage.orientation = imageOrientation(deviceOrientation: .portrait, cameraPosition: cameraPosition)

        return Future<HeadPose?, Never> { [weak self] promise in
            guard let strongSelf = self else { return }
            strongSelf.detector.process(visionImage) { faces, error in
                if let error = error {
                    print("ML Kit error: \(error.localizedDescription)")
                    promise(.success(nil))
                    return
                }
                
                guard let face = faces?.first else {
                    promise(.success(nil))
                    return
                }
                
                let pose = HeadPose(
                    eulerX: face.hasHeadEulerAngleX ? CGFloat(face.headEulerAngleX) : 0,
                    eulerY: face.hasHeadEulerAngleY ? CGFloat(face.headEulerAngleY) : 0,
                    eulerZ: face.hasHeadEulerAngleZ ? CGFloat(face.headEulerAngleZ) : 0
                )
                promise(.success(pose))
            }
        }
        .eraseToAnyPublisher()
    }

    private func imageOrientation(
        deviceOrientation: UIDeviceOrientation,
        cameraPosition: AVCaptureDevice.Position
    ) -> UIImage.Orientation {
        switch deviceOrientation {
        case .portrait:
            return cameraPosition == .front ? .leftMirrored : .right
        case .landscapeLeft:
            return cameraPosition == .front ? .downMirrored : .up
        case .portraitUpsideDown:
            return cameraPosition == .front ? .rightMirrored : .left
        case .landscapeRight:
            return cameraPosition == .front ? .upMirrored : .down
        default:
            return .up
        }
    }
}
