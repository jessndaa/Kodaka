/* code whriten by jessy ndaya */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../Material" as Ma
import QtQuick.Window
import QtQuick.Dialogs
import "../Material/Tool" as Tl
import "MainApp.js" as Js
import QtCore
import QtQml
ApplicationWindow {
    id:root
    visible: true
    width: 1000
    height: 700

    property url currentFile: ""            // empty: the project was never saved
    property alias recentFile: saveState.recentFile
    property bool closingConfirmed: false
    property url pendingFile: Utility.argFile  // project to open once the page is loaded
    property bool ready: false              // the workspace page is loaded
    readonly property string projectName: {
        var path = currentFile.toString()
        return path === "" ? "sans titre" : decodeURIComponent(path.substring(path.lastIndexOf("/") + 1))
    }

    x : (Screen.width/2) - (width/2)
    y : 30
    title: "Kodaka Studio - " + projectName

    Settings{
        id:saveState
        property url recentFile
    }

    //for the tests
    readonly property alias consoleWindow: consoles
    readonly property var api: Js
    property string lastError

    function showError(message){
        lastError = message
        errorDialog.text = message
        errorDialog.open()
    }

    MessageDialog{
        id: errorDialog
        title: "Kodaka Studio"
        buttons: MessageDialog.Ok
    }

    //button to leave the help page
    Rectangle{
        width: 50
        height:50
        x:10
        y:10
        z:2
        color: "#ff0e7f"
        visible: stack.depth>2
        Text {
            text: "<"
            anchors.centerIn: parent
            font.pixelSize: 20
            color: "white"
        }
        MouseArea{
            anchors.fill: parent
            onClicked: {
                stack.pop()
                webengine.visible= true
            }
        }
    }

    // implement the backGround style and make the window more visible
    background: Rectangle{
        Image {
            anchors.fill: parent
            source: "../Material/Tool/deafault/bg.png"
        }
        color: "#efefef"
    }

    //the welcome window design and moving prospect
    Ma.OpenDialog{
        id:welcomeDialog
        anchors.centerIn: Overlay.overlay
        z:5
        btnNew.onClicked: {
            welcomeDialog.close()
        }
        btnOpen.onClicked: {
            if(checkReady()) fileDialog.open()
        }
        btnRecent.onClicked: {
            if(!checkReady()) return
            if(root.recentFile.toString() === "") showLabel("Il n'y a pas de fichier récent")
            else Js.openFile(root.recentFile)
        }
        btnExemple.onClicked: {
            swipIndex = 1
        }
        back.onClicked: {
            swipIndex=0
        }
        exListe.onClicked: openExample("Liste.kdk")
        exMultiplication.onClicked: openExample("table_de_multiplication.kdk")
        exDivers.onClicked: openExample("divers.kdk")
        exHelloWord.onClicked: openExample("hello_kodaka.kdk")
        exTabSin.onClicked: openExample("table_de_sinus.kdk")
        onAboutToShow: {
            swipIndex = 0
            error_label.visible = false
        }
        function showLabel(message){
            error_label.text = message
            error_label.visible = true
        }
        function checkReady(){
            if(!root.ready) showLabel("Attendez la fin du chargement...")
            return root.ready
        }
        function openExample(name){
            if(checkReady()) Js.openFile(Utility.exampleFile(name), true)
        }
    }

    // icons that open the folder of the compiled program
    CompileBadge{
        id:exeDir
        z:2
        y: 10
        x:parent.width-width-10
        icon: Qt.resolvedUrl("../Material/Tool/deafault/exe_.png")
    }
    CompileBadge{
        id:apkDir
        z:2
        y: 10
        x:parent.width-width-10
        icon: Qt.resolvedUrl("../Material/Tool/deafault/Android_.png")
    }

    //plateform style file dialogue
    FileDialogue{
        id:fileDialog
        onAccepted: Js.openFile(selectedFile)
    }
    FileDialogue{
        id:kdkImportFileDialog
        onAccepted: Js.importFile(selectedFile)
    }
    FileDialogue{
        id:saveDialoge
        fileMode: FileDialog.SaveFile
        onAccepted: Js.saveProject(selectedFile)
    }
    FileDialogue{
        id:compileDialogue
        label: "Windows"
        extension: "exe"
        fileMode: FileDialog.SaveFile
        onAccepted: Js.compileExe(selectedFile)
    }
    FileDialogue{
        id:androidCompileDialogue
        label: "Android"
        extension: "apk"
        fileMode: FileDialog.SaveFile
        onAccepted: Js.compileApk(selectedFile)
    }
    FileDialogue{
        id:saveJSDialogue
        label: "JavaScript"
        extension: "js"
        fileMode: FileDialog.SaveFile
        onAccepted: Js.exportTo("JavaScript", selectedFile)
    }
    FileDialogue{
        id:savePythonDialogue
        label: "Python"
        extension: "py"
        fileMode: FileDialog.SaveFile
        onAccepted: Js.exportTo("Python", selectedFile)
    }
    FileDialogue{
        id:savePHPDialogue
        label: "PHP"
        extension: "php"
        fileMode: FileDialog.SaveFile
        onAccepted: Js.exportTo("PHP", selectedFile)
    }

    StackView {
        id: stack
        initialItem: loadingLogo
        anchors.fill: parent
    }

    /*implement the timer indicator to enter to the man app
     * show codaka groupe for any one who open the Application
     */
    Timer{
        id:timer
        interval: 4000
        running: true
        onTriggered: {
            stack.push(main)
            toolbar.visible = true
            webengine.open()
            //a project given on the command line replaces the welcome window
            if(Utility.argFile.toString() === "") welcomeDialog.open()
        }
    }

    // componant of every widget style and show the Application main (aka AppCore) and design
    Component{
        id:main
        Item{
            // Session Menu style
            Ma.SessionMenu{
                height: parent.height
                x:0
                onNewClicked: Js.newProject()
                onOpenClicked: fileDialog.open()
                onRunClicked: Js.runprograme()
                onAndroidClicked: {
                    apkDir.hide()
                    exeDir.hide()
                    androidCompileDialogue.open()
                }
                onExeClicked: {
                    exeDir.hide()
                    apkDir.hide()
                    compileDialogue.open()
                }
                onSaveClicked:{
                    if(root.currentFile.toString() === "") saveDialoge.open()
                    else Js.saveProject(root.currentFile)
                }
                onHelpClicked: {
                    stack.push(doc)
                    webengine.visible= false
                }
            }
            //loading resouce... engine is load
            Tl.LoaderDesign{
                visible: !root.ready
            }
        }
    }

    // code implement applicatons main and studio :: the web engine view
    // cotent of the blockly workSpace
    Ma.WebEngineCorps{
        id:webengine
        width: parent.width * 0.8
        height: parent.height * 0.92
        anchors.centerIn: parent
        url: Qt.resolvedUrl("../Block/AppCore/index.html")
        opacity: 0
        onLoaded: {
            root.ready = true
            if(root.pendingFile.toString() !== "") Js.openFile(root.pendingFile)
            root.pendingFile = ""
        }
        onCrashed: {
            root.ready = false
            //the page comes back empty: it must not be saved over the project
            root.pendingFile = root.currentFile
            root.currentFile = ""
            root.showError(qsTr("L'espace de travail s'est arrêté et va être rechargé."))
        }
    }
    Component{
        id:loadingLogo
        Rectangle{
            color: "white"
            width: root.width
            height: root.height
            Image {
                source: "icons/logo kdk (2).png"
                anchors.centerIn: parent
                width: parent.width * 0.30
                height: parent.height * 0.30
                fillMode: Image.PreserveAspectFit
            }
        }
    }

    // implement the kodaka console
    KodakaConsole{
        id:consoles
        x: root.x + (root.width - width)/2
        y: root.y + (root.height - height)/2
        visible: false
    }

    // the project is saved before the window really closes
    onClosing: function(close){
        if(closingConfirmed || !ready) return
        close.accepted = false
        if(quitTimer.running) return
        quitTimer.start()
        Js.saveBeforeQuit(function(error){
            if(closingConfirmed) return
            quitTimer.stop()
            closingConfirmed = true
            if(error === "") root.close()
            else showError(qsTr("Le projet n'a pas été enregistré : %1\nFermez à nouveau la fenêtre pour quitter quand même.").arg(error))
        })
    }
    //never keep the window open because the page does not answer
    Timer{
        id: quitTimer
        interval: 5000
        onTriggered: {
            closingConfirmed = true
            root.close()
        }
    }

    Component{
        id:doc
        Item{
            LicencingWindow{}
        }
    }

    // implente the codaka menu
    Ma.Menu{
        id:appMenu
        height: root.height
        onOpenClicked: {
            appMenu.close()
            fileDialog.open()
        }
        onNewClicked: {
            appMenu.close()
            Js.newProject()
        }
        onSaveClicked: {
            appMenu.close()
            saveDialoge.open()
        }
        onKdkImportCliked: {
            appMenu.close()
            kdkImportFileDialog.open()
        }
        onPythonExportCliked: {
            appMenu.close()
            savePythonDialogue.open()
        }
        onJsExportCliked: {
            appMenu.close()
            saveJSDialogue.open()
        }
        onPhpExportCliked: {
            appMenu.close()
            savePHPDialogue.open()
        }
    }
    //implement the ToolBar that content minimize, maximum and close action
    header: ToolBar{
        id:toolbar
        visible: false
        Ma.ToolBar{
            width: parent.width
            height: parent.height
            window.onCloseCliked: {
               root.close()
            }
            window.onMaximizeCliked: {
                if(root.visibility === Window.Maximized) root.showNormal()
                else root.showMaximized()
            }
            window.onMinimizeClicked: {
                root.showMinimized()
            }
        }

        Text {
            text: root.title
            color: "white"
            x:100
            font.pixelSize: 13
            anchors.verticalCenter: parent.verticalCenter
        }
        ToolButton{
            id:menu1
            Image {
                source: "../Material/Tool/deafault/menu.png"
                anchors.centerIn: parent
            }
            onClicked: appMenu.open()
        }
    }
}
