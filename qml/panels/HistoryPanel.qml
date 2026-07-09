import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Calculator 1.0

Pane {
    id: root

    property alias calcViewModel: root._vm
    property var _vm: null

    padding: 12 * AppInfo.dp

    background: Rectangle {
        color: Theme.bgPrimary
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 10 * AppInfo.dp

        // ── Header ───────────────────────────────────────────
        RowLayout {
            Layout.fillWidth: true

            Label {
                text: qsTr("History")
                color: Theme.textPrimary
                font.pixelSize: 18 * AppInfo.dp
                font.weight: Font.Bold
                Layout.fillWidth: true
            }

            Button {
                text: qsTr("Clear All")
                font.pixelSize: 12 * AppInfo.dp
                font.weight: Font.Medium
                implicitHeight: 32 * AppInfo.dp
                implicitWidth: 80 * AppInfo.dp
                background: Rectangle {
                    radius: Theme.borderRadius
                    color: parent.hovered ? "#DA3633" : "#21262D"
                    border.color: Theme.border
                    border.width: 1
                }
                contentItem: Text {
                    text: parent.text
                    color: "#FFFFFF"
                    font: parent.font
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                onClicked: HistoryViewModel.clearHistory()
            }
        }

        // ── History list ───────────────────────────────────────
        ListView {
            id: historyList
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 6 * AppInfo.dp

            model: HistoryViewModel

            delegate: Rectangle {
                id: delegateRoot
                width: historyList.width
                height: 56 * AppInfo.dp
                radius: Theme.borderRadius
                color: mouseArea.containsMouse ? Theme.bgHover : Theme.bgPanel
                border.color: Theme.border
                border.width: 1

                // ── Tap to restore expression ─────────────────────
                MouseArea {
                    id: mouseArea
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: {
                        if (_vm) {
                            _vm.clear()
                            _vm.appendChar(model.expression)
                        }
                    }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 10 * AppInfo.dp
                    spacing: 8 * AppInfo.dp

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        Label {
                            text: model.expression
                            color: Theme.textPrimary
                            font.family: "monospace"
                            font.pixelSize: 14 * AppInfo.dp
                            font.weight: Font.Normal
                            elide: Text.ElideRight
                            maximumLineCount: 1
                            Layout.fillWidth: true
                        }

                        Label {
                            text: "= " + model.result
                            color: Theme.accent
                            font.family: "monospace"
                            font.pixelSize: 13 * AppInfo.dp
                            font.weight: Font.Normal
                            elide: Text.ElideRight
                            maximumLineCount: 1
                            Layout.fillWidth: true
                        }
                    }

                    Label {
                        text: model.timestamp
                        color: Theme.textSecondary
                        font.pixelSize: 10 * AppInfo.dp
                        font.weight: Font.Normal
                        horizontalAlignment: Text.AlignRight
                        verticalAlignment: Text.AlignBottom
                    }
                }

                // ── Delete button (top-right) ──────────────────
                Button {
                    anchors.top: parent.top
                    anchors.right: parent.right
                    anchors.margins: 4 * AppInfo.dp
                    implicitWidth: 24 * AppInfo.dp
                    implicitHeight: 24 * AppInfo.dp
                    flat: true
                    visible: mouseArea.containsMouse

                    background: Rectangle {
                        color: parent.hovered ? "#DA3633" : "transparent"
                        radius: 4
                    }

                    contentItem: Text {
                        text: "✕"
                        color: "#FFFFFF"
                        font.pixelSize: 12 * AppInfo.dp
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    onClicked: {
                        HistoryViewModel.deleteEntry(index)
                    }
                }
            }

            // ── Empty state ────────────────────────────────────
            Label {
                anchors.centerIn: parent
                text: qsTr("No history yet")
                color: Theme.textSecondary
                font.pixelSize: 14 * AppInfo.dp
                visible: historyList.count === 0
            }
        }
    }
}