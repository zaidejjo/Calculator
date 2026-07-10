pragma Singleton
import QtQuick

QtObject {
    readonly property color bgPrimary:     "#0D1117"
    readonly property color bgPanel:       "#161B22"
    readonly property color bgButton:      "#21262D"
    readonly property color bgHover:       "#30363D"
    readonly property color bgActive:      "#1C2128"

    readonly property color textPrimary:   "#E6EDF3"
    readonly property color textSecondary: "#8B949E"
    readonly property color accent:        "#4AD9FF"
    readonly property color accentAlt:     "#4AD9D9"
    readonly property color error:         "#FF6B6B"
    readonly property color success:       "#6BCB77"

    readonly property color border:        "#30363D"
    readonly property color borderFocus:   "#4AD9FF"
    readonly property real borderRadius:    12
    readonly property real spacing:         8

    readonly property font fontMono: Qt.font({ family: "monospace", pixelSize: 18 })
    readonly property font fontDisplay: Qt.font({ family: "sans-serif", pixelSize: 28, weight: Font.Bold })

    // ── Button-specific colors ────────────────────────────────
    readonly property color btnNumber:     "#21262D"
    readonly property color btnOperator:   "#30363D"
    readonly property color btnFunction:   "#30363D"
    readonly property color btnClear:      "#DA3633"
    readonly property color btnEquals:     "#4AD9FF"
    readonly property color btnTextNumber: "#E6EDF3"
    readonly property color btnTextOperator: "#4AD9FF"
    readonly property color btnTextEquals: "#0D1117"
}