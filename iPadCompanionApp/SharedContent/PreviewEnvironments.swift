/*
See the LICENSE.txt file for this sample’s licensing information.

Abstract:
Preview environments and mock data for SwiftUI previews.
*/

import OSLog
import PeerToPeerMessaging
import SwiftUI

// Create an environment for previews with a mock controller.
struct RobotModelEnvironment: PreviewModifier {
    static func makeSharedContext() async throws -> RobotViewModel {
        RobotViewModel(PeerMessagingController<MockNetworkActor>())
    }

    func body(content: Content, context: RobotViewModel) -> some View {
        content
            .environment(context)
    }
}

extension PreviewTrait where T == Preview.ViewTraits {
    @MainActor static var robotState: Self = .modifier(RobotModelEnvironment())
}

// MARK: - Mock actor
actor MockNetworkActor: PeerMessagingManager {
    // Message events.
    let receivedMessages: AsyncStream<NetworkCommand>
    let receivedMessageContinuation: AsyncStream<NetworkCommand>.Continuation

    // State events.
    let networkUpdateEvents: AsyncStream<NetworkEvent>
    let networkUpdateContinuation: AsyncStream<NetworkEvent>.Continuation

    init() {
        (self.networkUpdateEvents, self.networkUpdateContinuation) = AsyncStream.makeStream(of: NetworkEvent.self)
        (self.receivedMessages, self.receivedMessageContinuation) = AsyncStream.makeStream(of: NetworkCommand.self)
    }

    func send(_ message: NetworkCommand) async {}
    func invalidate() {}
    func start(with id: String) async throws {}
}
