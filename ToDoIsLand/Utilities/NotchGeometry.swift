import AppKit

struct NotchGeometry {
    struct NotchFrame {
        let rect: CGRect
        let width: CGFloat
        let height: CGFloat
    }

    static func notchFrame(for screen: NSScreen = NSScreen.main ?? NSScreen.screens[0]) -> NotchFrame {
        let screenFrame = screen.frame

        if screen.safeAreaInsets.top > 0 {
            let notchHeight = screen.safeAreaInsets.top
            let leftWidth = screen.auxiliaryTopLeftArea?.width ?? 0
            let rightWidth = screen.auxiliaryTopRightArea?.width ?? 0
            let notchWidth = screenFrame.width - leftWidth - rightWidth

            let rect = CGRect(
                x: screenFrame.origin.x + leftWidth,
                y: screenFrame.origin.y + screenFrame.height - notchHeight,
                width: notchWidth,
                height: notchHeight
            )
            return NotchFrame(rect: rect, width: notchWidth, height: notchHeight)
        } else {
            let defaultWidth: CGFloat = 200
            let defaultHeight: CGFloat = 32
            let rect = CGRect(
                x: screenFrame.origin.x + (screenFrame.width - defaultWidth) / 2,
                y: screenFrame.origin.y + screenFrame.height - defaultHeight,
                width: defaultWidth,
                height: defaultHeight
            )
            return NotchFrame(rect: rect, width: defaultWidth, height: defaultHeight)
        }
    }
}
