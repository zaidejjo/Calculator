import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Calculator 1.0

Pane {
    id: root

    property alias calcViewModel: root._vm
    property var _vm: null

    implicitHeight: 64 * AppInfo.dp
    padding: 0

    background: Rectangle {
        color: Theme.bgPanel
        radius: Theme.borderRadius
        border.color: Theme.border
        border.width: 1
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 10 * AppInfo.dp
        spacing: 2

        // ── Error message (if any) ──────────────────────────
        Label {
            id: errorLabel
            text: _vm ? _vm.errorMessage : ""
            color: Theme.error
            font.family: "monospace"
            font.pixelSize: 12 * AppInfo.dp
            font.weight: Font.Normal
            visible: text.length > 0
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignRight
            elide: Text.ElideRight
            maximumLineCount: 1
        }

        // ── Result value ────────────────────────────────────
        Label {
            id: resultLabel
            text: _vm ? _vm.result : "0"
            color: {
                if (_vm && _vm.errorMessage.length > 0) return Theme.error;
                return Theme.accent;
            }
            font.family: "sans-serif"
            font.pixelSize: 28 * AppInfo.dp
            font.weight: Font.Bold
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignRight
            elide: Text.ElideRight
            maximumLineCount: 1
        }
    }
}