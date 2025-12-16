/*
See the LICENSE.txt file for this sample’s licensing information.

Abstract:
Configuration panel view for customizing robot appearance and properties.
*/

import SwiftUI
import RealityKit
import RealityKitContent

/// Displays a panel with different colors to change the body of the robot.
struct RobotConfigurationPanel: View {
    @Environment(RobotViewModel.self) var robotViewModel

    var body: some View {
        VStack {
            Text("Body Colors")
                .padding()
                .bold()
            HStack {
                ForEach(Array(zip(robotViewModel.colors, 0...)), id: \.1) { (color, index) in
                    RoundedRectangle(cornerRadius: 10)
                        .fill(color)
                        .stroke((index == robotViewModel.selectedColorIndex ? Color.blue : Color.clear), lineWidth: 6)
                        .shadow(color: .black.opacity(0.4), radius: 2)
                        .hoverEffect()
                        .onTapGesture {
                            // Update the selected color and send a message to the other device.
                            robotViewModel.syncNewSelectedColor(of: index)
                        }
                        .aspectRatio(1, contentMode: .fit)
                }
            }
            .padding()
        }
    }
}

#Preview(traits: .robotState) {
    RobotConfigurationPanel()
}

