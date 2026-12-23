import QtQuick
import QtQuick.Controls

Rectangle {
    id: root
    width: 350
    height: 150
    border.color: "#00569b"
    property alias message: title.text
    property alias prompt: textInput.text
    property alias input: textInput
    property alias boutton: acceptButton
    property alias cancel: cancelButton
    Rectangle {
        width: parent.width
        height: 26
        color: "#00569b"
        Text {
            id: title
            color: "#f9f9f9"
            width: parent.width - 20
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            font.pixelSize: 12
            anchors.centerIn: parent
        }
    }

    Rectangle {
        x: 62
        y: 55
        width: 226
        height: 30
        border.color: "black"
        TextInput {
            id: textInput
            anchors.fill: parent
            anchors.margins: 6
            clip: true
            font.pixelSize: 12
        }
    }

    BasicButton {
        id: cancelButton
        x: 70
        y: 109
        text: qsTr("annuler")
        color: "#808080"
    }
    BasicButton {
        id: acceptButton
        x: 185
        y: 109
        text: qsTr("valider")
        color: "#00569b"
    }
}
