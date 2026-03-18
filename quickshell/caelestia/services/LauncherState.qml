pragma Singleton

import Quickshell

Singleton {
    id: root

    property string requestedQuery: ""
    property string forcedMode: ""

    function request(query: string): void {
        requestedQuery = query;
    }

    function clear(): void {
        requestedQuery = "";
        forcedMode = "";
    }
}
