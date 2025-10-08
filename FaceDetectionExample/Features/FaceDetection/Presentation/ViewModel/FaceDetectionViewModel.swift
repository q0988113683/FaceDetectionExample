//
//  FaceDetectionViewModel.swift
//  FaceDetectionExample
//
//  Created by Polo on 2025/10/6.
//

import AVFoundation
import Combine
import Foundation

final class FaceDetectionViewModel: ObservableObject {

    typealias Step = FaceDirectionStep

    @Published var step: Step = .up
    @Published var progress: [Step: Bool] = [
        .up: false, .upRight: false, .right: false, .rightDown: false,
        .down: false, .downLeft: false, .left: false, .leftUp: false,
        .done: false,
    ]
    @Published var eulerX: CGFloat = 0
    @Published var eulerY: CGFloat = 0
    @Published var eulerZ: CGFloat = 0

    @Published var errorMessage = ""
    @Published var stepMessage = ""

    private let repository: FaceDetectionRepository
    private let useCase: EvaluateFacePoseUseCase
    private var cancellables = Set<AnyCancellable>()

    init(repository: FaceDetectionRepository, useCase: EvaluateFacePoseUseCase)
    {
        self.repository = repository
        self.useCase = useCase
        setupData()
        setupObserver()
    }
    private func setupData() {
        stepMessage = promptText(for: step)
    }
    private func setupObserver() {
        repository.posePublisher
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { _ in },
                receiveValue: { [weak self] pose in
                    guard let strongSelf = self else { return }
                    strongSelf.handle(pose: pose)
                }
            )
            .store(in: &cancellables)
    }

    private func handle(pose: HeadPose) {
        eulerX = pose.eulerX
        eulerY = pose.eulerY
        eulerZ = pose.eulerZ

        let result = useCase.evaluate(pose: pose, currentStep: step)

        if result.didAdvance {
            progress[self.step] = true
            step = result.nextStep
            if step == .done {
                progress[.done] = true
            }
            stepMessage = promptText(for: step)
        }
    }

    private func checkCameraAuthorization() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                DispatchQueue.main.async {
                    guard let strongSelf = self else { return }
                    granted ? strongSelf.startCamera() : (strongSelf.errorMessage = CameraError.deviceNotFound.errorDescription)
                }
            }
        case .authorized:
            startCamera()
        default:
            self.errorMessage = CameraError.deviceNotFound.errorDescription
        }
    }

    func startCamera() {
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        guard status == .authorized else {
            checkCameraAuthorization()
            return
        }
        do {
            try repository.startCamera()
        } catch let cameraError as CameraError {
            errorMessage = cameraError.errorDescription
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func stopCamera() {
        repository.stopCamera()
    }

    func getAVCaptureSession() -> AVCaptureSession {
        repository.session
    }

    private func promptText(for step: FaceDetectionViewModel.Step) -> String {
        switch step {
        case .up: return "請抬頭"
        case .upRight: return "請抬右頭"
        case .right: return "請向右轉頭"
        case .rightDown: return "請向右下轉頭"
        case .down: return "請低頭"
        case .downLeft: return "請低左頭"
        case .left: return "請向左轉頭"
        case .leftUp: return "請向左上轉頭"
        case .done: return "驗證完成"
        }
    }
}
