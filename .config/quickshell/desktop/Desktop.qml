import Quickshell
import Quickshell.Wayland
import "Tailscale"

ShellRoot {
    TailscaleWidget {
        positionTop: 10
        positionRight: 10
        widgetLayer: WlrLayer.Bottom
    }
}
