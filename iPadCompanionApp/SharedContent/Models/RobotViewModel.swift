/*
See the LICENSE.txt file for this sample’s licensing information.

Abstract:
View model managing robot state and appearance configuration.
*/

import OSLog
import PeerToPeerMessaging
import RealityKit
import RealityKitContent
import SwiftUI

@MainActor
@Observable
final class RobotViewModel {
    private let logger = Logger(subsystem: "com.apple-samplecode.SharedContent", category: "RobotViewModel")
    /// Closure for sending messages.
    private let sendMessage: (NetworkCommand) async -> Void

    /// The entire robot entity.
    let robotEntity: Entity = Entity()

    /// The parameter name in Reality Composer Pro to update when colors update.
    private let materialColorParameterName = "mat_color"
    private let robotSceneName = "full_robot"

    init<Manager: PeerMessagingManager>(_ controller: PeerMessagingController<Manager>) where Manager.Message == NetworkCommand {
        self.sendMessage = { message in
            await controller.send(message)
        }
    }

    // MARK: Colors
    let colors: [Color] = [.white, .pink, .orange, .yellow, .green, .teal, .blue, .purple, .black]

    /// The index of the selected color of the robot. Update the robot appearance when it's set.
     private(set) var selectedColorIndex: Int = 0 {
        didSet {
            updateRobotAppearance(with: selectedColorIndex)
        }
    }

    /// Sets the robot color based on the user interaction. Updates the local state and sends it to the peer.
    func syncNewSelectedColor(of index: Int) {
        Task {
            await sendMessage(.robotEvent(.colorChange(colorIndex: index)))
            self.selectedColorIndex = index
        }
    }

    // MARK: Audio
    /// The entity that contains the audio sample.
     let audioEntity = Entity()
    /// The name of the audio source.
    let audioName: String = "FunkySynth.m4a"

    /// The gain value of the audio source, received from a message.
    private var receivedGain: Audio.Decibel = .zero
    /// Use a getter and setter to handle slider updates while preventing redundant network messages when receiving updates.
    var gain: Audio.Decibel {
        get {
            receivedGain
        }
        set {
            Task {
                await sendMessage(.robotEvent(.gain(level: newValue)))
                receivedGain = newValue
            }
        }
    }

    // MARK: Windows
     private(set) var isOpenInVolume: Bool = false
    /// Updates the volume visibility and sends a message.
    func toggleVolumeVisibility() {
        Task {
            let updatedVisibility = !isOpenInVolume
            await sendMessage(.robotEvent(.volumeVisibility(updatedVisibility)))
            self.isOpenInVolume = updatedVisibility
        }
    }

    /// Reset the state of the configurator.
    func reset() {
        self.selectedColorIndex = 0
        self.isOpenInVolume = false
        self.receivedGain = .zero
    }
}

// MARK: Loading entities and updating appearance
extension RobotViewModel {
    /// Load the robot entity and set its appearance to the selected color.
    func load() async {
        async let loadedEntity = loadEntityFromRCPro(fromSceneNamed: robotSceneName)
        if let loadedEntity = await loadedEntity {
            robotEntity.addChild(loadedEntity)
            updateRobotAppearance(with: selectedColorIndex)
        }
    }

    /// Load entities from Reality Composer Pro with a given name and scene.
    private func loadEntityFromRCPro(fromSceneNamed sceneName: String) async -> Entity? {
        do {
            let scene = try await Entity(named: "scenes/\(sceneName)", in: RealityKitContent.realityKitContentBundle)
            let entity = scene.findEntity(named: "Root")
            return entity
        } catch {
            logger.log("\tEncountered error: \(error.localizedDescription)")
            return nil
        }
    }

    /// Updates the mesh with the new material color by setting the `materialColorParameterName` value.
    private func updateRobotAppearance(with colorIndex: Int) {
        robotEntity.forEachDescendant(withComponent: ModelComponent.self) {entity, modelComponent in
            do {
                for index in 0..<modelComponent.materials.count {
                    guard var material = modelComponent.materials[index] as? ShaderGraphMaterial else { continue }

                    // Change the material color.
                    // The material parameter is an `Int` and corresponds to a `Color`.
                    if material.parameterNames.contains(materialColorParameterName) {
                        try material.setParameter(name: materialColorParameterName,
                                                  value: .color(UIColor(colors[colorIndex])))
                    }
                    // Set the material on the entity.
                    entity.components[ModelComponent.self]?.materials[index] = material
                }
            } catch {
                logger.log("Unable to update robot appearance.")
            }
        }
    }
}

// MARK: Handling events
extension RobotViewModel {
    /// Handle an incoming message by updating the local state. This ensures messages aren't sent while receiving a message.
     func handleRobotEvent(_ event: NetworkCommand.RobotEvent) {
        switch event {
        case .colorChange(colorIndex: let colorIndex):
            self.selectedColorIndex = colorIndex
        case .gain(level: let level):
            self.receivedGain = level
        case .volumeVisibility(let isVisible):
            self.isOpenInVolume = isVisible
        }
    }
}

// MARK: Audio setup
extension RobotViewModel {

    /// Sets up the audio entity with a `SpatialAudioComponent` and plays the audio.
     func setupAudio() async {
        self.robotEntity.addChild(audioEntity)
        /// The focus for the directivity of the spatial audio.
        let focus: Double = 0.5

        // Load the audio source and set its configuration.
        guard let audio = try? await AudioFileResource(
            named: audioName,
            in: Bundle.main,
            configuration: AudioFileResource.Configuration(shouldLoop: true)
        ) else {
            // Handle the error if the audio file fails to load.
            logger.log("Failed to load audio file.")
            return
        }

        // Add a `SpatialAudioComponent` to the entity that emits in the forward direction.
        self.audioEntity.spatialAudio = SpatialAudioComponent(directivity: .beam(focus: focus))

        // Set the entity to play audio.
        audioEntity.playAudio(audio)
    }
}
