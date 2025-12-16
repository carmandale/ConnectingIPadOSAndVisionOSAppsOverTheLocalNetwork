/*
See the LICENSE.txt file for this sample’s licensing information.

Abstract:
Control panel view for robot configuration in the Companion app target.
*/

import SwiftUI
import PeerToPeerMessaging

/// A panel with the different controls for the robot.
struct ControlPanelView: View {
    @Environment(RobotViewModel.self) var robotViewModel

    var body: some View {
        VStack {
            Text("Robot Control Panel")
                .bold()
            Divider()
                .padding()
            VStack {
                // Color change panel.
                RobotConfigurationPanel()
                    .environment(robotViewModel)
                    .scaledToFit()

                // Show or hide the volume that contains the model.
                showVolumeButton

                // Controls for spatial audio volume.
                spatialAudioControls
            }
        }
        .padding()
    }

    /// If the robot volume is open, use the button to close the volume; otherwise, tap to open the volume.
    var showVolumeButton: some View {
        Button {
            robotViewModel.toggleVolumeVisibility()
        } label: {
            if robotViewModel.isOpenInVolume {
                Label("Close robot volume", systemImage: "eye.slash")
            } else {
                Label("Open robot in volume", systemImage: "eye")
            }
        }
    }

    /// The controls for the spatial audio volume.
    var spatialAudioControls: some View {
        VStack {
            @Bindable var robotViewModel = robotViewModel
            HStack {
                Text("Apple Vision Pro spatial audio level")
                Spacer()
                Text(robotViewModel.gain.formatted(.number.precision(.fractionLength(.zero))) + "dB")
                    .monospacedDigit()
            }

            /// The audio slider, with a range of `-60` to `0`.
            Slider(value: $robotViewModel.gain, in: -60 ... 0)
        }
    }

}

#Preview(traits: .robotState) {
    ControlPanelView()
}
