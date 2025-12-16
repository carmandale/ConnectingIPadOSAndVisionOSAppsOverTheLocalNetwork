/*
See the LICENSE.txt file for this sample’s licensing information.

Abstract:
View that displays the 3D robot model with RealityKit.
*/

import RealityKit
import RealityKitContent
import SwiftUI

/// A view that shows a robot and plays spatial audio.
struct RobotView: View {
    @Environment(RobotViewModel.self) var robotViewModel
    let smallRobotScale = SIMD3<Float>(repeating: 0.3)
    let largeRobotScale = SIMD3<Float>(repeating: 1)

    var body: some View {
        RealityView { content in
            await robotViewModel.load()
            content.add(robotViewModel.robotEntity)

#if os(visionOS)
            // On visionOS, scale the robot smaller when in the window and larger when in the volume.
            if !robotViewModel.isOpenInVolume {
                robotViewModel.robotEntity.scale = smallRobotScale
            } else {
                robotViewModel.robotEntity.scale = largeRobotScale
            }
            // Load and configure the audio on the robot.
            // This is done only for visionOS to mitigate both devices playing the music simultaneously.
            await robotViewModel.setupAudio()
#endif
        } update: { content in
            // Update the audio volume when the gain property changes.
            robotViewModel.audioEntity.spatialAudio?.gain = robotViewModel.gain
        }
        .realityViewLayoutBehavior(.fixedSize)
    }
}

#Preview(traits: .robotState) {
    RobotView()
}
