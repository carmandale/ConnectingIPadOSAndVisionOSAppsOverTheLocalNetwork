/*
See the LICENSE.txt file for this sample’s licensing information.

Abstract:
Main application entry point for the `Companion` app target.
*/

import SwiftUI
import PeerToPeerMessaging

@main
struct CompanionApp: App {
    @State private var serverController: PeerMessagingController<Server<NetworkCommand>>
    @State private var robotViewModel: RobotViewModel

    init() {
        let serverController = PeerMessagingController<Server<NetworkCommand>>()
        let robotViewModel = RobotViewModel(serverController)

        self.serverController = serverController
        self.robotViewModel = robotViewModel
    }

    var body: some Scene {
        WindowGroup {
            ServerContentView()
                .environment(serverController)
                .environment(robotViewModel)
                .ignoresSafeArea()
        }
    }
}
