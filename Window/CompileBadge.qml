import QtQuick

// Round button shown after a compilation: opens the folder of the result
Rectangle{
    id: badge
    property alias icon: image.source
    property url file
    width: 60
    height: width
    radius: width/2
    color: "#ff0e7f"
    visible: false
    Image {
        id: image
        anchors.centerIn: parent
        fillMode: Image.PreserveAspectFit
        width: parent.width * .50
        height: parent.height * .50
    }
    MouseArea{
        anchors.fill: parent
        onClicked: Utility.showInFolder(badge.file)
    }
    ColorAnimation {
        id: animation
        target: badge
        property: "color"
        from: "#ff0e7f"
        to: "#1fffa3"
        duration: 2000
        easing.type: Easing.InBounce
    }
    function show(compiled){
        file = compiled
        visible = true
        animation.restart()
    }
    function hide(){
        visible = false
    }
}
