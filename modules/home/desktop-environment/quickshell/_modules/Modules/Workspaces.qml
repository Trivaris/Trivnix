import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

Item {
    id: wsRoot
    property var scheme
    property var wsIconOverrides
    property string monitorName: ""
    property string isActiveMonitor
    property real expansionProgress: 1
    property bool showPills: false
    readonly property bool pillsVisible: expansionProgress > 0.01 || showPills

    readonly property var hyprMonitor: Hyprland.monitors.values.find(m => m.name === monitorName) ?? null

    property var wsOffsets: ({})
    property int wsOffset: wsOffsets[monitorName] ?? 0

    Process {
        id: offsetProc
        command: ["hyprctl", "repl", "_G.wsOffsetsJson()"]
        stdout: StdioCollector {
            onStreamFinished: {
                // pull the JSON object out of whatever repl prints around it
                const s = text.indexOf("{"), e = text.lastIndexOf("}")
                if (s < 0 || e < s) return
                try { wsRoot.wsOffsets = JSON.parse(text.slice(s, e + 1)) }
                catch (err) { console.warn("wsOffsets: bad output:", text) }
            }
        }
    }
    Component.onCompleted: offsetProc.running = true

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name.startsWith("monitoradded")
                || event.name.startsWith("monitorremoved")
                || event.name === "configreloaded")
                offsetProc.running = true
        }
    }

    property var persistentIds: [1, 2, 3, 4, 5].map(i => i + wsOffset)

    function getMonitorActiveId() {
        return hyprMonitor?.activeWorkspace?.id ?? -1
    }

    implicitWidth: wsRow.implicitWidth
    implicitHeight: wsRow.implicitHeight

    function getWsData(wsId: int): var {
        var workspace = Hyprland.workspaces.values.find(it => it.id === wsId)
        if (typeof workspace === "undefined") {
            return { text: "", color: scheme.base03 }
        }

        var windows = Hyprland.toplevels.values.filter(it => it.workspace?.id === wsId)
        if (windows.length < 1) {
            return { text: "", color: scheme.base05 }
        }

        const override = wsIconOverrides.find(override => {
            var window = windows.find(window => {
                var className = window.lastIpcObject.class || window.title.toLowerCase()
                var cleanRegex = new RegExp(override.regex.replace(/^\/|\/$/g, ''))
                var found = className.match(cleanRegex)
                return found != null
            })
            return typeof window !== "undefined"
        })

        if (typeof override !== "undefined") return { text: override.text, color: override.color }
        else return { text: "", color: scheme.base05 }
    }

    Timer {
        id: pillVisibilityTimer
        interval: 1500
        onTriggered: wsRoot.showPills = false
    }

    Row {
        id: wsRow
        spacing: 6

        Repeater {
            model: wsRoot.persistentIds

            Rectangle {
                id: wsButton
                width: 35
                height: 35
                radius: 4
                color: {
                    if (wsRoot.expansionProgress < 0.5) return "transparent"
                    if (mouseArea.containsMouse && isActive) return "rgba(255, 255, 255, 0.12)"
                    if (mouseArea.containsMouse) return "rgba(255, 255, 255, 0.08)"
                    return "transparent"
                }

                property int    wsId: modelData
                property var    wsData: wsRoot.getWsData(wsId)
                property bool   isActive: wsRoot.getMonitorActiveId() === wsId
                property string displayedText: wsData.text
                property string displayedColorStr: wsData.color 
                property color  displayedColor: displayedColorStr

                onWsDataChanged: if (wsData.text !== displayedText || wsData.color !== displayedColorStr) iconAnim.restart()

                Rectangle {
                    id: pill
                    anchors {
                        top: parent.top
                        left: parent.left
                        right: parent.right
                    }
                    height: 4 + (31 * wsRoot.expansionProgress)
                    radius: 2 + (2 * wsRoot.expansionProgress)
                    color: wsButton.displayedColor
                    opacity: wsRoot.pillsVisible
                        ? (wsRoot.expansionProgress > 0.01
                        ? (1 - wsRoot.expansionProgress) * (wsButton.isActive ? 1 : 0.45)
                        : (wsButton.isActive ? 1 : 0.45))
                        : 0

                    Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                }

                Text {
                    id: iconText
                    anchors.centerIn: parent
                    text: wsButton.displayedText
                    color: wsButton.displayedColor
                    font.pixelSize: 25
                    font.family: "JetBrains Mono Nerd Font"
                    opacity: wsRoot.expansionProgress
                    scale: 0.8 + (0.2 * wsRoot.expansionProgress)
                    
                    Behavior on color { ColorAnimation { duration: 250; easing.type: Easing.OutCubic } }
                    Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                    Behavior on scale { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
                }

                SequentialAnimation {
                    id: iconAnim
                    NumberAnimation { target: iconText; property: "scale"; to: 0.2; duration: 120; easing.type: Easing.InCubic }
                    ScriptAction {
                        script: {
                            wsButton.displayedText = wsButton.wsData.text
                            wsButton.displayedColorStr = wsButton.wsData.color
                        }
                    }
                    NumberAnimation { target: iconText; property: "scale"; to: 1.0; duration: 180; easing.type: Easing.OutBack }
                }

                MouseArea {
                    id: mouseArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onClicked: Hyprland.dispatch(`hl.dsp.focus({ workspace = "${wsButton.wsId}", on_current_monitor = true })`)
                    onWheel: wheel => {
                        if (wheel.angleDelta.y > 0) Hyprland.dispatch("hl.dsp.focus({ workspace = 'm+1' })")
                        else Hyprland.dispatch("hl.dsp.focus({ workspace = 'm-1' })")
                    }
                }
            }
        }
    }

    Rectangle {
        id: activeSlider

        property int activeId:    wsRoot.getMonitorActiveId()
        property int activeIndex: wsRoot.persistentIds.indexOf(activeId)
        property var activeWsData: activeIndex >= 0 ? wsRoot.getWsData(wsRoot.persistentIds[activeIndex]) : null

        onActiveIdChanged: {
            wsRoot.showPills = true
            pillVisibilityTimer.restart()
        }

        visible: activeIndex >= 0
        opacity: wsRoot.expansionProgress
        color: activeWsData ? activeWsData.color : "transparent"
        x: activeIndex >= 0 ? activeIndex * (35 + wsRow.spacing) : 0
        width: 35
        height: 3
        radius: 2
        anchors.bottom: wsRow.bottom
        anchors.bottomMargin: -2

        Behavior on x     { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
        Behavior on color { ColorAnimation { duration: 300; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
    }
}
