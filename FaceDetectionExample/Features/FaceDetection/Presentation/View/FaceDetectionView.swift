//
//  ContentView.swift
//  FaceDetectionExample
//
//  Created by Polo on 2025/10/5.
//

import SwiftUI
import AVFoundation

struct FaceDetectionView: View {

    @StateObject private var viewModel: FaceDetectionViewModel
    
    init() {
        let repository = MLKitFaceDetectionRepository(dataSource: MLKitFaceDetectionDataSource(), cameraService: CameraCapture())
        let useCase = EvaluateFacePoseUseCase()
        _viewModel = StateObject(wrappedValue: FaceDetectionViewModel(repository: repository, useCase: useCase))
    }
    
    var body: some View {
        ZStack {
            CameraPreviewView(session: viewModel.getAVCaptureSession())
                .ignoresSafeArea()
            CircleLineView(progress: viewModel.step.rawValue - 1)
            FaceAnimationView(yaw: viewModel.eulerY, pitch: viewModel.eulerX, roll: -viewModel.eulerZ)
            messageView
        }
        .onAppear {
            viewModel.startCamera()
        }
        .onDisappear {
            viewModel.stopCamera()
        }
    }
    
    private var messageView: some View {
        VStack {
            Text(viewModel.errorMessage)
                .padding(.top, 40)
            Spacer()
            Text(viewModel.stepMessage)
                .padding(.bottom, 40)
        }
        .foregroundStyle(.white)
        .shadow(radius: 4)
    }
}

#Preview {
    FaceDetectionView()
}
