import QtQuick
import QtCore
import QtQuick.Dialogs

// Dialog of the platform to choose a file; "extension" is the type of the file
FileDialog {
    id: fileDialog
    property string extension: "kdk"
    property string label: "Kodaka"
    fileMode: FileDialog.OpenFile
    nameFilters: [label + " (*." + extension + ")"]
    defaultSuffix: extension
    currentFolder: StandardPaths.writableLocation(StandardPaths.DocumentsLocation)
}
