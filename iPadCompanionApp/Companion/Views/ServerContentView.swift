/*
See the LICENSE.txt file for this sample’s licensing information.

Abstract:
Main content view for the server interface in the Companion app target.
*/

import SwiftUI
import PeerToPeerMessaging

struct ServerContentView: View {
    @Environment(PeerMessagingController<Server<NetworkCommand>>.self) var serverController
    @Environment(RobotViewModel.self) var robotViewModel
    /// The network task to cancel the `NetworkListener`.
    @State private var networkTask: Task<Void, Error>?
    /// Provide the server with a device ID; clients have a default ID.
    @State private var serverID: Int?

    var body: some View {
        switch serverController.connectionState {
        case .connected:
            // Show the controls and robot.
            RobotAndControlsView()

        case .waitingForConnection:
            // Display a button to cancel the `NetworkListener`.
            currentlyListeningView

        case .connecting:
            // Display a progress indicator while the connection progresses.
            connectingView

        default:
            // Start the `NetworkListener`.
            startListeningView
        }
    }

    /// The view that appears while a `NetworkListener` connects to an incoming connection.
    var connectingView: some View {
        VStack {
            Text("Connecting")
            ProgressView()
        }
    }

    /// The view that appears while a `NetworkListener` listens for incoming connections.
    var currentlyListeningView: some View {
        VStack {
            ProgressView()
            Text("Listening for incoming connections with ID:  \(serverID?.description ?? "N/A")")
            // If the `NetworkListener` is active, canceling the task stops it.
            Button("Stop listener") {
                networkTask?.cancel()
                networkTask = nil
            }
            .buttonStyle(.glass)
        }
    }

    var startListeningView: some View {
        VStack {
            if let errorMessage = serverController.errorMessage {
                Text(errorMessage)
                Divider()
            }

            HStack {
                Text("Enter the ID of the device to connect to: ")
                TextField(value: $serverID, format: .number) {
                    Text("ID")
                }
                .keyboardType(.numberPad)
                .frame(maxWidth: 200)
                .textFieldStyle(.roundedBorder)
            }
            Button("Start listening for incoming connections with ID: \(serverID?.description ?? "N/A")") {
                guard let id = serverID else { return }
                // As long as the state isn't currently connecting, start the connection.
                guard serverController.connectionState != .connecting else { return }
                networkTask = serverController.start(with: id.description)
            }
            .buttonStyle(.glass)
            .disabled(serverID == nil)
        }
        .padding()
        .onAppear {
            // Reset the state of the robot view.
            // In a production app, you can send messages updating other devices with local changes if needed.
            robotViewModel.reset()
        }
    }
}
#Preview {
    ServerContentView()
        .environment(PeerMessagingController<Server<NetworkCommand>>())
}
