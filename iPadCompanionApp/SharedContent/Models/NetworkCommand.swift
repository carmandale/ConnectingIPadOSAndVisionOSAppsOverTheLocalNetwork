/*
See the LICENSE.txt file for this sample’s licensing information.

Abstract:
Command to send over the network connection to update state.
*/

import PeerToPeerMessaging
import RealityKit

/// Defines all messages exchanged between the client and server.
public enum NetworkCommand: PeerToPeerMessage {
    /// The client sends a handshake to initiate bidirectional communication.
    case handshake
    /// App state synchronization events.
    case robotEvent(RobotEvent)

    /// Events that sync the robot appearance and audio between devices.
    public enum RobotEvent: PeerToPeerMessage {
        /// Robot color selection change. Sets the material parameter of the shader graph.
        case colorChange(colorIndex: Int)
        /// Spatial audio gain change, which also correlates to the volume.
        case gain(level: Audio.Decibel)
        /// Volume visibility change. The robot is either in the window or in the volume.
        case volumeVisibility(Bool)
    }
}
