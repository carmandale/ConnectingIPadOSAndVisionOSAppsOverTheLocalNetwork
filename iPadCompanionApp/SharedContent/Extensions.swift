/*
See the LICENSE.txt file for this sample’s licensing information.

Abstract:
Extension methods for RealityKit Entity.
*/

import RealityKit

extension Entity {
    /// Recursive search of children looking for any descendants with a specific component and calling a closure with them.
    func forEachDescendant<T: Component>(withComponent componentClass: T.Type, _ closure: (Entity, T) -> Void) {
        for child in children {
            if let component = child.components[componentClass] {
                closure(child, component)
            }
            child.forEachDescendant(withComponent: componentClass, closure)
        }
    }
}
