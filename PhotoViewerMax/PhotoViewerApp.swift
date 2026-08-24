import SwiftUI

@main
struct PhotoViewerApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .commands {
            CommandMenu("Photo") {
                Text("Flag — P")
                Text("Unflag — U")
                Text("Reject — X or Delete")
                Text("Cycle Flag Status — Z")
                Text("Previous / Next — ← / →")
                Text("Toggle Zoom — Space")
                Text("Zoom In / Out — + / -")
            }
        }
    }
}
