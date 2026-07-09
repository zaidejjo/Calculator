import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Calculator 1.0

ApplicationWindow {
    id: window
    visible: true
    title: "Calculator Suite"
    width: 420 * AppInfo.dp
    height: 760 * AppInfo.dp
    minimumWidth: 340 * AppInfo.dp
    minimumHeight: 600 * AppInfo.dp
    color: Theme.bgPrimary

    // ── ViewModel instances ─────────────────────────────────
    readonly property var calcVM: CalculatorViewModel {}

    // ── Main layout ─────────────────────────────────────────
    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // ── Tab bar ─────────────────────────────────────────
        TabBar {
            id: tabBar
            Layout.fillWidth: true
            Layout.preferredHeight: 44 * AppInfo.dp
            background: Rectangle {
                color: Theme.bgPanel
                border.color: Theme.border
                border.width: 1
            }

            TabButton {
                text: qsTr("Calculator")
                font.pixelSize: 14 * AppInfo.dp
                font.weight: Font.Medium
            }
            TabButton {
                text: qsTr("Graph")
                font.pixelSize: 14 * AppInfo.dp
                font.weight: Font.Medium
                enabled: false  // Phase 2.5
            }
            TabButton {
                text: qsTr("History")
                font.pixelSize: 14 * AppInfo.dp
                font.weight: Font.Medium
                enabled: false  // Phase 2.6
            }
        }

        // ── Stack of panels ─────────────────────────────────
        StackLayout {
            id: stackLayout
            Layout.fillWidth: true
            Layout.fillHeight: true
            currentIndex: tabBar.currentIndex

            CalculatorPanel {
                id: calculatorPanel
                calcViewModel: calcViewModel
            }

            // GraphPanel placeholder
            Pane {
                background: Rectangle { color: Theme.bgPrimary }
                Label {
                    anchors.centerIn: parent
                    text: qsTr("Graph Panel — Coming Soon")
                    color: Theme.textSecondary
                    font.pixelSize: 16 * AppInfo.dp
                }
            }

            // HistoryPanel placeholder
            Pane {
                background: Rectangle { color: Theme.bgPrimary }
                Label {
                    anchors.centerIn: parent
                    text: qsTr("History Panel — Coming Soon")
                    color: Theme.textSecondary
                    font.pixelSize: 16 * AppInfo.dp
                }
            }
        }
    }
}