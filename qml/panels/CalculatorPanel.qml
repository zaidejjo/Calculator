import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Calculator 1.0

Pane {
    id: root

    property alias calcViewModel: root._vm
    property var _vm: null

    padding: 10 * AppInfo.dp

    background: Rectangle {
        color: Theme.bgPrimary
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 8 * AppInfo.dp

        // ── Display area ────────────────────────────────────
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4 * AppInfo.dp

            ExpressionInput {
                id: expressionInput
                calcViewModel: _vm
                Layout.fillWidth: true
                Layout.preferredHeight: 44 * AppInfo.dp
                text: _vm ? _vm.expression : ""
            }

            ResultDisplay {
                id: resultDisplay
                calcViewModel: _vm
                Layout.fillWidth: true
            }
        }

        // ── Separator ────────────────────────────────────────
        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: Theme.border
        }

        // ── Button grid ──────────────────────────────────────
        GridLayout {
            id: buttonGrid
            Layout.fillWidth: true
            Layout.fillHeight: true
            columns: 5
            rowSpacing: 6 * AppInfo.dp
            columnSpacing: 6 * AppInfo.dp

            // ── Row 1: Trig / special functions ──────────────
            CalcButton {
                text: "sin"
                isFunction: true
                onClicked: _vm.appendChar("sin(")
            }
            CalcButton {
                text: "cos"
                isFunction: true
                onClicked: _vm.appendChar("cos(")
            }
            CalcButton {
                text: "tan"
                isFunction: true
                onClicked: _vm.appendChar("tan(")
            }
            CalcButton {
                text: "log"
                isFunction: true
                onClicked: _vm.appendChar("log(")
            }
            CalcButton {
                text: "ln"
                isFunction: true
                onClicked: _vm.appendChar("ln(")
            }

            // ── Row 2: More functions ────────────────────────
            CalcButton {
                text: "√"
                isFunction: true
                onClicked: _vm.appendChar("sqrt(")
            }
            CalcButton {
                text: "abs"
                isFunction: true
                onClicked: _vm.appendChar("abs(")
            }
            CalcButton {
                text: "x²"
                isFunction: true
                onClicked: _vm.appendChar("^2")
            }
            CalcButton {
                text: "xʸ"
                isFunction: true
                onClicked: _vm.appendChar("^")
            }
            CalcButton {
                text: "π"
                isFunction: true
                onClicked: _vm.appendChar("pi")
            }

            // ── Row 3: Memory / clear row ────────────────────
            CalcButton {
                text: "C"
                isClear: true
                onClicked: _vm.clear()
            }
            CalcButton {
                text: "⌫"
                isDelete: true
                onClicked: _vm.backspace()
            }
            CalcButton {
                text: "%"
                isOperator: true
                onClicked: _vm.appendChar("%")
            }
            CalcButton {
                text: "("
                isOperator: true
                onClicked: _vm.appendChar("(")
            }
            CalcButton {
                text: ")"
                isOperator: true
                onClicked: _vm.appendChar(")")
            }

            // ── Row 4: 7 8 9 ÷ ───────────────────────────────
            CalcButton {
                text: "7"
                onClicked: _vm.appendChar("7")
            }
            CalcButton {
                text: "8"
                onClicked: _vm.appendChar("8")
            }
            CalcButton {
                text: "9"
                onClicked: _vm.appendChar("9")
            }
            CalcButton {
                text: "÷"
                isOperator: true
                onClicked: _vm.appendChar("/")
            }
            CalcButton {
                text: "C"
                isClear: true
                visible: false  // spacer
                enabled: false
            }

            // ── Row 5: 4 5 6 × ───────────────────────────────
            CalcButton {
                text: "4"
                onClicked: _vm.appendChar("4")
            }
            CalcButton {
                text: "5"
                onClicked: _vm.appendChar("5")
            }
            CalcButton {
                text: "6"
                onClicked: _vm.appendChar("6")
            }
            CalcButton {
                text: "×"
                isOperator: true
                onClicked: _vm.appendChar("*")
            }
            CalcButton {
                text: "⌫"
                isDelete: true
                visible: false  // spacer
                enabled: false
            }

            // ── Row 6: 1 2 3 − ───────────────────────────────
            CalcButton {
                text: "1"
                onClicked: _vm.appendChar("1")
            }
            CalcButton {
                text: "2"
                onClicked: _vm.appendChar("2")
            }
            CalcButton {
                text: "3"
                onClicked: _vm.appendChar("3")
            }
            CalcButton {
                text: "−"
                isOperator: true
                onClicked: _vm.appendChar("-")
            }
            CalcButton {
                text: "⌫"
                isDelete: true
                visible: false  // spacer
                enabled: false
            }

            // ── Row 7: 0 . ± + = ─────────────────────────────
            CalcButton {
                text: "0"
                Layout.columnSpan: 1
                onClicked: _vm.appendChar("0")
            }
            CalcButton {
                text: "."
                onClicked: _vm.appendChar(".")
            }
            CalcButton {
                text: "±"
                isOperator: true
                onClicked: _vm.appendChar("(-")
            }
            CalcButton {
                text: "+"
                isOperator: true
                onClicked: _vm.appendChar("+")
            }
            CalcButton {
                text: "="
                isEquals: true
                Layout.columnSpan: 1
                onClicked: _vm.evaluate()
            }
        }
    }
}