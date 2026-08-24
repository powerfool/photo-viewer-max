import AppKit

enum KeyboardShortcutHandler {
    private static let leftArrow: UInt16 = 123
    private static let rightArrow: UInt16 = 124
    private static let space: UInt16 = 49
    private static let deleteKey: UInt16 = 51

    static func install(library: PhotoLibrary, zoom: ZoomController) -> Any? {
        NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            if let characters = event.charactersIgnoringModifiers?.lowercased() {
                switch characters {
                case "p":
                    library.setCurrentStatus(.flagged)
                    return nil
                case "u":
                    library.setCurrentStatus(.none)
                    return nil
                case "x":
                    library.setCurrentStatus(.rejected)
                    return nil
                case "z":
                    library.cycleCurrentStatus()
                    return nil
                case "+", "=":
                    zoom.zoomIn()
                    return nil
                case "-":
                    zoom.zoomOut()
                    return nil
                default:
                    break
                }
            }

            switch event.keyCode {
            case leftArrow:
                library.previous()
                return nil
            case rightArrow:
                library.next()
                return nil
            case space:
                zoom.toggleFit()
                return nil
            case deleteKey:
                library.setCurrentStatus(.rejected)
                return nil
            default:
                return event
            }
        }
    }
}
