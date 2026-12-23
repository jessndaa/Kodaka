import QtQuick

RoundedButtonForm {
    id:root
    signal click
    mouse.onClicked: {
        root.click()
    }
}
