/*
See the LICENSE.txt file for this sample’s licensing information.

Abstract:
Window view that displays the robot in `RobotConfigurationExperience`.
*/

import PeerToPeerMessaging
import SwiftUI

struct RobotWindowView: View {
    @Environment(PeerMessagingController<Client<NetworkCommand>>.self) var clientController
    @Environment(RobotViewModel.self) var robotViewModel

    var body: some View {
        VStack {
            // If the robot volume is open, don't show it in the window.
            if !robotViewModel.isOpenInVolume {
                // If the volume isn't open, show a smaller view of it in the window.
                RobotView()
            }
            // Show the color configuration panel.
            RobotConfigurationPanel()
                .scaledToFit()
                .padding()

            showVolumeButton
        }
        .padding()
        .task(receiveRobotMessages)
    }
    
    /// Observe incoming messages.
    private func receiveRobotMessages() async {
        for await case .robotEvent(let event) in clientController.incomingMessages {
            robotViewModel.handleRobotEvent(event)
        }
    }

    /// If the robot volume is open, use the button to close the volume; otherwise, open it.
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
}

#Preview(traits: .robotState) {
    RobotWindowView()
        .environment(PeerMessagingController<Client<NetworkCommand>>())
}
