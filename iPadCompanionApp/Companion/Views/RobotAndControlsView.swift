/*
See the LICENSE.txt file for this sample’s licensing information.

Abstract:
A view that combines the robot display and control panel in the Companion app target.
*/

import PeerToPeerMessaging
import SwiftUI

/// Creates a view with the controls and robot.
struct RobotAndControlsView: View {
    @Environment(PeerMessagingController<Server<NetworkCommand>>.self) var serverController
    @Environment(RobotViewModel.self) var robotViewModel

    var shape: RoundedRectangle { RoundedRectangle(cornerRadius: 20) }

    var body: some View {
        VStack {
            HStack {
                // The control panel for the robot.
                ControlPanelView()

                Divider()
                    .padding()

                HStack {
                    Spacer()
                    // The 3D robot view.
                    RobotView()
                        .padding()
                    Spacer()
                }
            }
        }
        .buttonSizing(.flexible)
        .buttonStyle(.glass)
        .padding()
        .containerShape(shape)
        .background(shape.fill(.thinMaterial))
        .task(handleRobotEvents)
    }

    /// Observe incoming messages.
    private func handleRobotEvents() async {
        for await case .robotEvent(let event) in serverController.incomingMessages {
            robotViewModel.handleRobotEvent(event)
        }
    }
}

#Preview(traits: .robotState) {
    RobotAndControlsView()
        .environment(PeerMessagingController<Server<NetworkCommand>>())
}

