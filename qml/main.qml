import QtQuick
import QtQuick.Controls

ApplicationWindow {
    id: window
    visible: true
    title: "Calculator Suite"
    width: 1200
    height: 800
    color: "#0D1117"

    Label {
        anchors.centerIn: parent
        text: "Calculator Suite"
        color: "#E6EDF3"
        font.pixelSize: 24
    }
}