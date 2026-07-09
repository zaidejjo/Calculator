import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Calculator 1.0

TextField {
    id: root

    property alias calcViewModel: root._vm

    property var _vm: null

    readOnly: true
    placeholderText: qsTr("Enter expression...")
    placeholderTextColor: Theme.textSecondary
    color: Theme.textPrimary
    font.family: "monospace"
    font.pixelSize: 20 * AppInfo.dp
    font.weight: Font.Normal
    verticalAlignment: TextInput.AlignVCenter
    horizontalAlignment: Text.AlignRight
    leftPadding: 16 * AppInfo.dp
    rightPadding: 16 * AppInfo.dp
    topPadding: 12 * AppInfo.dp
    bottomPadding: 12 * AppInfo.dp
    selectByMouse: true

    background: Rectangle {
        color: Theme.bgPanel
        radius: Theme.borderRadius
        border.color: root.activeFocus ? Theme.accent : Theme.border
        border.width: root.activeFocus ? 2 : 1
    }

    // ── Scroll to end when text changes ─────────────────────
    onTextChanged: {
        if (cursorPosition < text.length)
            cursorPosition = text.length;
    }
}