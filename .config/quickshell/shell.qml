import Quickshell
import "bar"
import "desktop"
ShellRoot {
    Variants {
        model: Quickshell.screens

        Bar {
            required property var modelData
            screen: modelData
        }
    }

    Desktop {}
}
