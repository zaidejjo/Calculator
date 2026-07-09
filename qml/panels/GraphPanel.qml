import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtGraphs
import Calculator 1.0

Pane {
    id: root

    padding: 0

    background: Rectangle {
        color: Theme.bgPrimary
    }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        // ── Sidebar: function list ────────────────────────────
        Pane {
            id: sidebar
            Layout.preferredWidth: 180 * AppInfo.dp
            Layout.minimumWidth: 140 * AppInfo.dp
            Layout.fillHeight: true
            padding: 8 * AppInfo.dp

            background: Rectangle {
                color: Theme.bgPanel
                border.color: Theme.border
                border.width: 1
            }

            ColumnLayout {
                anchors.fill: parent
                spacing: 6 * AppInfo.dp

                // ── Header ────────────────────────────────────
                Label {
                    text: qsTr("Functions")
                    color: Theme.textPrimary
                    font.pixelSize: 14 * AppInfo.dp
                    font.weight: Font.Bold
                }

                // ── Add function input ─────────────────────────
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 4 * AppInfo.dp

                    TextField {
                        id: functionInput
                        Layout.fillWidth: true
                        placeholderText: qsTr("f(x) = ...")
                        placeholderTextColor: Theme.textSecondary
                        color: Theme.textPrimary
                        font.family: "monospace"
                        font.pixelSize: 12 * AppInfo.dp
                        font.weight: Font.Normal
                        leftPadding: 8 * AppInfo.dp
                        rightPadding: 8 * AppInfo.dp
                        topPadding: 6 * AppInfo.dp
                        bottomPadding: 6 * AppInfo.dp
                        background: Rectangle {
                            color: Theme.bgButton
                            radius: Theme.borderRadius
                            border.color: parent.activeFocus ? Theme.accent : Theme.border
                            border.width: parent.activeFocus ? 2 : 1
                        }
                        onAccepted: {
                            var text = functionInput.text.trim()
                            if (text.length > 0) {
                                GraphViewModel.addFunction(text)
                                functionInput.text = ""
                            }
                        }
                    }

                    Button {
                        implicitWidth: 32 * AppInfo.dp
                        implicitHeight: 32 * AppInfo.dp
                        text: "+"
                        font.pixelSize: 16 * AppInfo.dp
                        font.weight: Font.Bold
                        background: Rectangle {
                            color: parent.hovered ? Theme.bgHover : Theme.bgButton
                            radius: Theme.borderRadius
                            border.color: Theme.border
                            border.width: 1
                        }
                        contentItem: Text {
                            text: parent.text
                            color: Theme.accent
                            font: parent.font
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        onClicked: {
                            var text = functionInput.text.trim()
                            if (text.length > 0) {
                                GraphViewModel.addFunction(text)
                                functionInput.text = ""
                            }
                        }
                    }
                }

                // ── Function list ──────────────────────────────
                ListView {
                    id: functionList
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    spacing: 4 * AppInfo.dp
                    model: GraphViewModel.functions

                    delegate: Rectangle {
                        id: funcDelegate
                        width: functionList.width
                        height: 40 * AppInfo.dp
                        radius: Theme.borderRadius
                        color: mouseArea.containsMouse ? Theme.bgHover : "transparent"
                        border.color: Theme.border
                        border.width: 1

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 6 * AppInfo.dp
                            spacing: 6 * AppInfo.dp

                            // ── Visibility toggle ──────────────
                            Rectangle {
                                implicitWidth: 16 * AppInfo.dp
                                implicitHeight: 16 * AppInfo.dp
                                radius: 3
                                color: model.modelData.visible ? model.modelData.color : Theme.bgButton
                                border.color: model.modelData.color
                                border.width: 2

                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: GraphViewModel.toggleFunction(index)
                                }

                                Text {
                                    anchors.centerIn: parent
                                    text: "✓"
                                    color: "#FFFFFF"
                                    font.pixelSize: 10 * AppInfo.dp
                                    visible: model.modelData.visible
                                }
                            }

                            // ── Expression label ───────────────
                            Label {
                                text: model.modelData.expression
                                color: model.modelData.visible ? Theme.textPrimary : Theme.textSecondary
                                font.family: "monospace"
                                font.pixelSize: 11 * AppInfo.dp
                                font.weight: Font.Normal
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }

                            // ── Remove button ──────────────────
                            Button {
                                implicitWidth: 20 * AppInfo.dp
                                implicitHeight: 20 * AppInfo.dp
                                flat: true
                                visible: mouseArea ? mouseArea.containsMouse : false
                                background: Rectangle {
                                    color: parent.hovered ? "#DA3633" : "transparent"
                                    radius: 3
                                }
                                contentItem: Text {
                                    text: "✕"
                                    color: "#FFFFFF"
                                    font.pixelSize: 10 * AppInfo.dp
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                                onClicked: GraphViewModel.removeFunction(index)
                            }
                        }

                        MouseArea {
                            id: mouseArea
                            anchors.fill: parent
                            hoverEnabled: true
                        }
                    }

                    // ── Empty state ────────────────────────────
                    Label {
                        anchors.centerIn: parent
                        text: qsTr("Add a function to begin")
                        color: Theme.textSecondary
                        font.pixelSize: 12 * AppInfo.dp
                        visible: functionList.count === 0
                    }
                }

                // ── Viewport controls ──────────────────────────
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 4 * AppInfo.dp

                    Button {
                        text: qsTr("⟲")
                        font.pixelSize: 14 * AppInfo.dp
                        implicitHeight: 28 * AppInfo.dp
                        Layout.fillWidth: true
                        background: Rectangle {
                            color: parent.hovered ? Theme.bgHover : Theme.bgButton
                            radius: Theme.borderRadius
                            border.color: Theme.border
                            border.width: 1
                        }
                        contentItem: Text {
                            text: parent.text
                            color: Theme.textPrimary
                            font: parent.font
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        onClicked: GraphViewModel.resetView()
                    }
                    Button {
                        text: qsTr("+")
                        font.pixelSize: 14 * AppInfo.dp
                        implicitHeight: 28 * AppInfo.dp
                        Layout.fillWidth: true
                        background: Rectangle {
                            color: parent.hovered ? Theme.bgHover : Theme.bgButton
                            radius: Theme.borderRadius
                            border.color: Theme.border
                            border.width: 1
                        }
                        contentItem: Text {
                            text: parent.text
                            color: Theme.textPrimary
                            font: parent.font
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        onClicked: GraphViewModel.zoomIn()
                    }
                    Button {
                        text: qsTr("−")
                        font.pixelSize: 14 * AppInfo.dp
                        implicitHeight: 28 * AppInfo.dp
                        Layout.fillWidth: true
                        background: Rectangle {
                            color: parent.hovered ? Theme.bgHover : Theme.bgButton
                            radius: Theme.borderRadius
                            border.color: Theme.border
                            border.width: 1
                        }
                        contentItem: Text {
                            text: parent.text
                            color: Theme.textPrimary
                            font: parent.font
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        onClicked: GraphViewModel.zoomOut()
                    }
                }
            }
        }

        // ── Graph canvas ───────────────────────────────────────
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true

            GraphsView {
                id: graphsView
                anchors.fill: parent
                anchors.margins: 8 * AppInfo.dp

                // ── Use native pan/zoom for smooth GPU-accelerated interaction ──
                panStyle: GraphsView.PanStyle.Drag
                zoomStyle: GraphsView.ZoomStyle.Pinch

                axisX: ValueAxis {
                    id: axisX
                    min: GraphViewModel.xMin
                    max: GraphViewModel.xMax
                    tickInterval: Math.ceil((GraphViewModel.xMax - GraphViewModel.xMin) / 10)
                    subTickCount: 4
                    labelDecimals: 1
                    titleText: "x"
                }

                axisY: ValueAxis {
                    id: axisY
                    min: GraphViewModel.yMin
                    max: GraphViewModel.yMax
                    tickInterval: Math.ceil((GraphViewModel.yMax - GraphViewModel.yMin) / 10)
                    subTickCount: 4
                    labelDecimals: 1
                    titleText: "y"
                }

                theme: GraphsTheme {
                    colorScheme: GraphsTheme.ColorScheme.Dark
                    backgroundColor: Theme.bgPrimary
                    plotAreaBackgroundColor: Theme.bgPrimary
                    gridVisible: true
                    grid.mainColor: "#1C2128"
                    grid.subColor: "#161B22"
                    grid.mainWidth: 1.0
                    grid.subWidth: 0.5
                    axisX.labelTextColor: Theme.textSecondary
                    axisY.labelTextColor: Theme.textSecondary
                    labelTextColor: Theme.textSecondary
                }

                // ── Dynamic series from ViewModel data ─────────
                Repeater {
                    id: seriesRepeater
                    model: GraphViewModel.sampledData

                    LineSeries {
                        width: 2
                        pointDelegate: null

                        Instantiator {
                            model: model.modelData
                            XYPoint {
                                x: model.modelData.x
                                y: model.modelData.y
                            }
                        }
                    }
                }

                // ── Gesture handlers ────────────────────────────

                // Pinch zoom (mobile) — track cumulative scale
                PinchHandler {
                    id: pinchHandler
                    target: null
                    property real cumulativeScale: 1.0
                    onScaleChanged: function(delta) {
                        cumulativeScale *= delta
                        if (cumulativeScale > 1.05) {
                            GraphViewModel.zoomIn()
                            cumulativeScale = 1.0
                        } else if (cumulativeScale < 0.95) {
                            GraphViewModel.zoomOut()
                            cumulativeScale = 1.0
                        }
                    }
                    onActiveChanged: {
                        if (!active)
                            cumulativeScale = 1.0
                    }
                }

                // Drag to pan — debounced via native panStyle above
                DragHandler {
                    id: dragHandler
                    target: null
                    onTranslationChanged: {
                        var dx = -translation.x / graphsView.width
                        var dy = -translation.y / graphsView.height
                        GraphViewModel.pan(dx, dy)
                    }
                }

                // Mouse wheel zoom
                WheelHandler {
                    id: wheelHandler
                    target: null
                    onWheel: function(event) {
                        if (event.angleDelta.y > 0) {
                            GraphViewModel.zoomIn()
                        } else {
                            GraphViewModel.zoomOut()
                        }
                    }
                }
            }
        }
    }
}