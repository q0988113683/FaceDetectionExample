//
//  EvaluateFacePoseUseCase.swift
//  FaceDetectionExample
//
//  Created by Polo on 2025/10/6.
//

import Foundation

final class EvaluateFacePoseUseCase {
    private let upThreshold: CGFloat = 10
    private let downThreshold: CGFloat = -10
    private let rightThreshold: CGFloat = 10
    private let leftThreshold: CGFloat = -10
    private let stableFramesNeeded = 8
    
    private var stableCounter = 0
    
    func evaluate(pose: HeadPose, currentStep: FaceDirectionStep) -> (nextStep: FaceDirectionStep, didAdvance: Bool) {
        let satisfied = isPoseSatisfied(pose, for: currentStep)
        
        if satisfied {
            stableCounter += 1
            if stableCounter >= stableFramesNeeded {
                resetStability()
                let next = nextStep(from: currentStep)
                return (next, true)
            }
        } else {
            resetStability()
        }
        
        return (currentStep, false)
    }
    
    private func isPoseSatisfied(_ pose: HeadPose, for step: FaceDirectionStep) -> Bool {
        switch step {
        case .up:
            return pose.eulerX >= upThreshold
        case .upRight:
            return pose.eulerX >= upThreshold && pose.eulerY >= rightThreshold
        case .right:
            return pose.eulerY >= rightThreshold
        case .rightDown:
            return pose.eulerY >= rightThreshold && pose.eulerX <= downThreshold
        case .down:
            return pose.eulerX <= downThreshold
        case .downLeft:
            return pose.eulerX <= downThreshold && pose.eulerY <= leftThreshold
        case .left:
            return pose.eulerY <= leftThreshold
        case .leftUp:
            return pose.eulerY <= leftThreshold && pose.eulerX >= upThreshold
        case .done:
            return true
        }
    }
    
    private func nextStep(from step: FaceDirectionStep) -> FaceDirectionStep {
        guard let nextStep = FaceDirectionStep(rawValue: step.rawValue + 1) else {
            return .done
        }
        return nextStep
    }
    
    private func resetStability() {
        stableCounter = 0
    }
}
