import SwiftUI

struct ContentView: View {
    @State private var library = PhotoLibrary()
    @State private var zoom = ZoomController()

    var body: some View {
        Group {
            if library.folderURL != nil {
                PhotoBrowserView(library: library, zoom: zoom, onChangeFolder: library.reset)
            } else {
                FolderPickerView(onFolderSelected: library.loadFolder)
            }
        }
        .frame(minWidth: 900, minHeight: 600)
    }
}
