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

    implicitWidth: 64 * AppInfo.dp
    implicitHeight: 56 * AppInfo.dp

    font.family: "monospace"
    font.weight: Font.Normal

    // ── Background color logic ──────────────────────────────
    background: Rectangle {
        radius: Theme.borderRadius
        color: {
            if (root.isEquals)  return Theme.accent;
            if (root.isClear)   return "#DA3633";
            if (root.isDelete)  return "#DA3633";
            if (root.isOperator || root.isFunction) return "#30363D";
            return root.down ? Theme.bgActive : (root.hovered ? Theme.bgHover : Theme.bgButton);
        }
        border.color: Theme.border
        border.width: 1
    }

    // ── Text color logic ────────────────────────────────────
    contentItem: Text {
        text: root.text
        font.family: "monospace"
        font.weight: Font.Normal
        font.pixelSize: root.isFunction ? 14 * AppInfo.dp : 18 * AppInfo.dp
        color: {
            if (root.isEquals)  return "#0D1117";
            if (root.isClear || root.isDelete) return "#FFFFFF";
            return Theme.textPrimary;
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