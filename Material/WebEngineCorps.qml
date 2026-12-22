import QtQuick
import QtWebEngine
import "Tool" as Tl
Item {
    id: root
    property alias url: engine.url
    property alias engine: engine
    //pending dialog of the page, which waits until it gets an answer
    property var request: null
    signal loaded
    signal crashed
    WebEngineView {
        id:engine
        anchors.fill: parent

        onLoadingChanged: function(info){
            if(info.status === WebEngineView.LoadSucceededStatus) root.loaded()
        }
        onRenderProcessTerminated: {
            root.request = null
            alertDialogue.visible = false
            root.crashed()
            Qt.callLater(engine.reload)
        }
        //Blockly asks for the names of the variables with prompt(); the alerts
        //and the confirmations keep the standard dialogs
        onJavaScriptDialogRequested: function(request){
            if(request.type !== JavaScriptDialogRequest.DialogTypePrompt) return
            request.accepted = true
            root.request = request
            alertDialogue.message = request.message
            alertDialogue.prompt = request.defaultText
            alertDialogue.visible = true
        }
    }
    Tl.AlertDialogue{
        id:alertDialogue
        visible: false
        anchors.centerIn: parent
        onAccept: {
            alertDialogue.visible = false
            root.request.dialogAccept(prompt)
            root.request = null
        }
        onReject: {
            alertDialogue.visible = false
            root.request.dialogReject()
            root.request = null
        }
    }
    Behavior on opacity {
        NumberAnimation{
            easing{
                type:Easing.InOutBounce
                period: 1.0
            }

            duration: 1000
        }
    }
    function open(){
        opacity = 1.0
    }
}
