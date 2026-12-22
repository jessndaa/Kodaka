import QtQuick
import QtQuick.Window
import QtWebEngine
import "Emoji.js" as Emoji

// Window that runs a program and shows its messages and its questions
Window{
    id:root
    width: 400
    height: 458
    title: qsTr("Kodaka Console")
    modality: Qt.WindowModal
    flags: Qt.Dialog | Qt.FramelessWindowHint
    property string code
    //question of the program that waits for an answer
    property var request: null
    readonly property int maxMessages: 500
    readonly property alias messages: theModel

    function start(program){
        stop()
        code = program
        visible = true
        requestActivate()
        engineLoader.active = true
    }

    // Destroying the page also ends a program that never stops by itself
    function stop(){
        request = null
        engineLoader.active = false
        theModel.clear()
    }

    function append(message, isQuestion, answer){
        //a program can write forever: keep only the last messages
        if(theModel.count >= maxMessages) theModel.remove(0)
        theModel.append({"message": message, "isQuestion": isQuestion,
                         "answer": answer, "answered": false})
        list.positionViewAtEnd()
    }

    function reply(index, answer){
        if(!request) return
        theModel.setProperty(index, "answer", answer)
        theModel.setProperty(index, "answered", true)
        var pending = request
        request = null
        pending.dialogAccept(answer)
    }

    onVisibleChanged: if(!visible) stop()

    // Own profile: the program never shares a process with the workspace, so
    // an endless loop cannot freeze the editor
    WebEngineProfilePrototype{
        id: consoleProfile      // without a storage name: nothing is kept on disk
    }

    Loader{
        id: engineLoader
        active: false
        anchors.fill: consCont
        sourceComponent: WebEngineView{
            id: consoleEngine
            profile: consoleProfile.instance()
            //the keyboard belongs to the answers typed in the list
            settings.focusOnNavigationEnabled: false
            url: Qt.resolvedUrl("html/index.html")
            onLoadingChanged: function(info){
                if(info.status === WebEngineView.LoadSucceededStatus)
                    runJavaScript("run(" + JSON.stringify(root.code) + ")")
            }
            onJavaScriptDialogRequested: function(request){
                request.accepted = true
                if(request.type === JavaScriptDialogRequest.DialogTypePrompt){
                    root.request = request
                    root.append(request.message, true, request.defaultText)
                }
                else{
                    root.append(request.message, false, "")
                    request.dialogAccept()
                }
            }
        }
    }

    Rectangle {
        id:conBar
        width: parent.width
        height: 28
        color: "#003556"
        z: 1
        DragHandler{
            target: null
            onActiveChanged: if(active) root.startSystemMove()
        }
        Text {
            anchors.centerIn: parent
            color: "#ffffff"
            text: root.title
            font.pixelSize: 12
        }
        Text {
            width: 40
            height: parent.height
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            color: "#ffffff"
            text: "X"
            font.pixelSize: 12
            MouseArea{
                anchors.fill: parent
                onClicked: root.close()
            }
        }
    }
    Item {
        id:consCont
        anchors.top: conBar.bottom
        anchors.bottom: parent.bottom
        width: parent.width

        Image {
            anchors.fill: parent
            source: "../Material/Tool/deafault/bgconsole.png"
            fillMode: Image.PreserveAspectCrop
        }
        ListModel {
            id: theModel
        }
        ListView {
            id: list
            anchors.fill: parent
            anchors.topMargin: 10
            anchors.bottomMargin: 25
            clip: true
            model: theModel
            delegate: messageDelegate
            spacing: 10
        }
        Component {
            id: messageDelegate
            Item {
                id: wrapper
                required property int index
                required property string message
                required property bool isQuestion
                required property string answer
                required property bool answered
                readonly property string emoji: isQuestion ? "" : Emoji.single(message)

                width: ListView.view.width
                height: box.height

                Rectangle{
                    id: box
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: parent.width * 0.80
                    height: wrapper.emoji !== "" ? 40
                          : wrapper.isQuestion ? label.height + editor.height + 26
                          : label.height + 30
                    color: wrapper.emoji !== "" ? "#00a4d9"
                         : wrapper.isQuestion ? "#231f20" : "#e52784"

                    Image {
                        anchors.centerIn: parent
                        width: 35
                        height: 35
                        visible: wrapper.emoji !== ""
                        source: visible ? "consoleView/images/" + wrapper.emoji : ""
                        fillMode: Image.PreserveAspectFit
                    }
                    Text {
                        id: label
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: wrapper.isQuestion ? 8 : 15
                        width: parent.width * 0.85
                        visible: wrapper.emoji === ""
                        color: "white"
                        font.pixelSize: wrapper.isQuestion ? 12 : 16
                        textFormat: Text.StyledText
                        text: Emoji.toRichText(wrapper.message, "consoleView/images")
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.Wrap
                    }
                    Rectangle{
                        anchors.fill: editor
                        border.color: "white"
                        color: "transparent"
                        visible: editor.visible
                    }
                    TextInput{
                        id: editor
                        anchors.top: label.bottom
                        anchors.topMargin: 8
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: parent.width * 0.85
                        height: 24
                        visible: wrapper.isQuestion
                        readOnly: wrapper.answered
                        clip: true
                        color: "white"
                        font.pixelSize: 12
                        horizontalAlignment: TextInput.AlignHCenter
                        verticalAlignment: TextInput.AlignVCenter
                        onAccepted: if(!wrapper.answered) root.reply(wrapper.index, text)
                        //called later: the list places its items in the window
                        //only after their creation
                        function takeFocus(){ forceActiveFocus() }
                        Component.onCompleted: {
                            text = wrapper.answer
                            if(wrapper.isQuestion && !wrapper.answered)
                                Qt.callLater(editor.takeFocus)
                        }
                    }
                }

                //animation a chaque ajout dans la liste
                ListView.onAdd: appear.start()
                NumberAnimation {
                    id: appear
                    target: wrapper; property: "scale"; from: 0; to: 1; duration: 250
                    easing.type: Easing.InOutBounce
                }
            }
        }
    }
}
