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
    font.pixelSize: 18 * AppInfo.dp
    font.weight: Font.Normal
    verticalAlignment: TextInput.AlignVCenter
    horizontalAlignment: Text.AlignRight
    leftPadding: 14 * AppInfo.dp
    rightPadding: 14 * AppInfo.dp
    topPadding: 10 * AppInfo.dp
    bottomPadding: 10 * AppInfo.dp
    selectByMouse: true

    background: Rectangle {
        color: Theme.bgPanel
        radius: Theme.borderRadius
        border.color: root.activeFocus ? Theme.borderFocus : Theme.border
        border.width: root.activeFocus ? 2 : 1
    }

    // ── Scroll to end when text changes ─────────────────────
    onTextChanged: {
        if (cursorPosition < text.length)
            cursorPosition = text.length;
    }
}