import QtQuick

AlertDialogueForm {
    id: root
    signal accept
    signal reject
    boutton.onClicked: accept()
    cancel.onClicked: reject()
    input.onAccepted: accept()
    input.Keys.onEscapePressed: reject()
    onVisibleChanged: {
        if(visible){
            input.forceActiveFocus()
            input.selectAll()
        }
    }
}
