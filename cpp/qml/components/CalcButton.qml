import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Calculator 1.0

Button {
    id: root

    property bool isOperator: false
    property bool isFunction: false
    property bool isEquals: false
    property bool isClear: false
    property bool isDelete: false

    Layout.fillWidth: true
    Layout.fillHeight: true
    Layout.minimumWidth: 48 * AppInfo.dp
    Layout.minimumHeight: 44 * AppInfo.dp

    font.family: "monospace"
    font.weight: Font.Normal

    // ── Background color logic ──────────────────────────────
    background: Rectangle {
        radius: Theme.borderRadius
        color: {
            if (root.isEquals)  return Theme.accent;
            if (root.isClear)   return Theme.btnClear;
            if (root.isDelete)  return Theme.btnClear;
            if (root.isOperator || root.isFunction) return Theme.btnOperator;
            return root.down ? Theme.bgActive : (root.hovered ? Theme.bgHover : Theme.btnNumber);
        }
        border.color: root.activeFocus ? Theme.borderFocus : Theme.border
        border.width: root.activeFocus ? 2 : 1
    }

    // ── Text color logic ────────────────────────────────────
    contentItem: Text {
        text: root.text
        font.family: "monospace"
        font.weight: Font.Normal
        font.pixelSize: root.isFunction ? 13 * AppInfo.dp : 17 * AppInfo.dp
        color: {
            if (root.isEquals)  return Theme.btnTextEquals;
            if (root.isClear || root.isDelete) return "#FFFFFF";
            if (root.isOperator) return Theme.btnTextOperator;
            return Theme.btnTextNumber;
        }
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // ── Hover / press feedback ──────────────────────────────
    hoverEnabled: true

    // ── Tap sound / haptic placeholder ──────────────────────
    onClicked: {
        // Future: haptic feedback on mobile
    }
}