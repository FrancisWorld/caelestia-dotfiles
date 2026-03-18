import Quickshell.Io

JsonObject {
    property bool enabled: true
    property bool startDaemon: true
    property int maxShown: 8
    property bool vimKeybinds: true
    property bool includeImages: true
    property bool closeOnSelect: true
    property bool autoRefresh: true
    property int staleMs: 3000
    property int debounceMs: 140
    property int searchWindow: 250
    property int visiblePollMs: 1200
    property Sizes sizes: Sizes {}

    component Sizes: JsonObject {
        property int width: 720
        property int itemHeight: 72
    }
}
