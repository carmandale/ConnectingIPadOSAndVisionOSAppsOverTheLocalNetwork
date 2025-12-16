/*
See the LICENSE.txt file for this sample’s licensing information.

Abstract:
Main content view for the client interface in `RobotConfigurationExperience`.
*/

import PeerToPeerMessaging
import SwiftUI

struct ClientContentView: View {
    @Environment(PeerMessagingController<Client<NetworkCommand>>.self) var clientController
    @Environment(RobotViewModel.self) var robotViewModel
    /// The network task to cancel the `NetworkBrowser`.
    @State private var networkTask: Task<Void, Error>?
    /// Client has a default random ID.
    @State private var clientID: Int = Int.random(in: 0...9000)

    var body: some View {

        switch clientController.connectionState {
        case .connected:
            // Show the main robot view.
            RobotWindowView()
                .task {
                    // Send a handshake to signal the client to start receiving messages.
                    // The listner won't receive any inbound streams until the first message is sent.
                    // Sending this guarantees the inbound streams will be found immediately.
                    await clientController.send(.handshake)
                }

        case .waitingForConnection:
            // Display a button to cancel the `NetworkBrowser`.
            currentlyBrowsingView

        case .connecting:
            // Display a progress indicator while the connection progresses.
            connectingView

        default:
            // Start the `NetworkBrowser`.
            startBrowsingView
        }
    }

    /// The view that appears while the `NetworkBrowser` connects to an endpoint.
    var connectingView: some View {
        VStack {
            Text("Connecting")
            ProgressView()
        }
    }

    /// The view that appears when the `NetworkBrowser` searches for servers.
    var currentlyBrowsingView: some View {
        VStack {
            ProgressView()
            Text("Browsing for servers with ID: \(clientID.description)")
            // If the browser is active, canceling the task stops it.
            Button("Stop browsing") {
                networkTask?.cancel()
                networkTask = nil
            }
        }
    }

    /// The view that appears when the `NetworkBrowser` isn't currently active.
    var startBrowsingView: some View {
        VStack {
            if let errorMessage = clientController.errorMessage {
                Text(errorMessage)
                Divider()
            }

            Text("Device ID: \(clientID.description)")
            
            Button("Start browsing for devices with ID: \(clientID.description)") {
                // As long as the state isn't currently connecting, start the connection.
                guard clientController.connectionState != .connecting else { return }
                networkTask = clientController.start(with: clientID.description)
            }

        }
        .padding()
        .onAppear {
            // Reset the state of the robot view.
            // In a production app, you can send messages updating other devices with local changes if needed.
            robotViewModel.reset()
        }
    }
}

#Preview(windowStyle: .automatic) {
    ClientContentView()
        .environment(PeerMessagingController<Client<NetworkCommand>>())
}
