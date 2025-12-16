/*
See the LICENSE.txt file for this sample’s licensing information.

Abstract:
Main application entry point for the `RobotConfigurationExperience` app.
*/

import PeerToPeerMessaging
import SwiftUI

@main
struct RobotConfigurationExperienceApp: App {
    @Environment(\.openWindow) var openWindow
    @Environment(\.dismissWindow) var dismissWindow
    @State private var clientController: PeerMessagingController<Client<NetworkCommand>>
    @State private var robotViewModel: RobotViewModel

    let robotVolumeID: String = "robotVolume"

    init() {
        let clientController = PeerMessagingController<Client<NetworkCommand>>()
        let robotViewModel = RobotViewModel(clientController)

        self.clientController = clientController
        self.robotViewModel = robotViewModel
    }

    var body: some Scene {
        WindowGroup {
            ClientContentView()
                .environment(robotViewModel)
                .environment(clientController)
            
        }
        .onChange(of: robotViewModel.isOpenInVolume) { _, newValue in
            toggleWindowPresentation(newValue)
        }

        // The robot volume view.
        WindowGroup(id: robotVolumeID) {
            RobotView()
                .environment(robotViewModel)
                .volumeBaseplateVisibility(.visible)
                .onDisappear {
                    // Ensure it hasn't been closed programmatically.
                    if robotViewModel.isOpenInVolume {
                        robotViewModel.toggleVolumeVisibility()
                    }
                }
        }
        .windowStyle(.volumetric)
        .defaultLaunchBehavior(.suppressed)
    }

    /// Open or close the volume depending on the `isOpenInVolume` variable.
    private func toggleWindowPresentation(_ isOpen: Bool) {
        if isOpen {
            openWindow(id: robotVolumeID)
        } else {
            dismissWindow(id: robotVolumeID)
        }
    }
}
