/**
 * Created by Jessy NDAYA on 8/20/2017.
 * last update 10/20/2017.
 */
// This file is included by MainApp.qml and uses its ids (root, webengine, ...).

// Calls a function of Block/AppCore/js/core.js in the workspace page. The page
// answers later: whatever needs the answer goes in done(value).
function callWorkSpace(script, done, failed){
    webengine.engine.runJavaScript(script, function(result){
        if(result && result.ok){
            if(done) done(result.value)
        }
        else{
            var error = result ? result.error : qsTr("l'espace de travail ne répond pas")
            if(failed) failed(error)
            else root.showError(error)
        }
    })
}

// run the program in the KODAKA console
function runprograme(){
    callWorkSpace("exportCode('JavaScript')", function(code){
        consoles.start(code)
    })
}

// initialize a new project
function newProject(){
    callWorkSpace("clearWorkSpace()", function(){
        root.currentFile = ""
    })
}

// replace the workspace by the content of a file; done() is optional.
// The current file changes only when the project is loaded, so that a damaged
// file can never be overwritten by an empty workspace.
function openFile(file, isExample){
    var text = Utility.readFile(file)
    if(text === ""){
        root.showError(Utility.errorString || qsTr("Le fichier est vide."))
        return
    }
    callWorkSpace("loadWorkSpace(" + JSON.stringify(text) + ")", function(){
        root.currentFile = isExample ? "" : file
        if(!isExample) root.recentFile = file
        welcomeDialog.close()
    })
}

// add the blocks of a file to the workspace
function importFile(file){
    var text = Utility.readFile(file)
    if(text === ""){
        root.showError(Utility.errorString || qsTr("Le fichier est vide."))
        return
    }
    callWorkSpace("importWorkSpace(" + JSON.stringify(text) + ")")
}

// save the workspace (kdk files contain the xml of the blocks)
function saveProject(file, done, failed){
    callWorkSpace("getWorkSpaceText()", function(xml){
        if(Utility.saveFile(file, xml)){
            root.currentFile = file
            root.recentFile = file
            root.closingConfirmed = false
            if(done) done()
        }
        else if(failed) failed(Utility.errorString)
        else root.showError(Utility.errorString)
    }, failed)
}

// language: "JavaScript", "Python" or "PHP"
function exportTo(language, file){
    callWorkSpace("exportCode('" + language + "')", function(code){
        if(language === "Python") code = "# -*- coding: utf-8 -*-\n" + code
        else if(language === "PHP") code = "<?php\n" + code + "\n?>"
        if(!Utility.saveFile(file, code)) root.showError(Utility.errorString)
    })
}

function compileExe(file){
    callWorkSpace("exportCode('JavaScript')", function(code){
        if(Utility.compileApp(file, code)) exeDir.show(file)
        else root.showError(Utility.errorString)
    })
}

function compileApk(file){
    callWorkSpace("exportCode('JavaScript')", function(code){
        if(Utility.toAndroidApk(file, code)) apkDir.show(file)
        else root.showError(Utility.errorString)
    })
}

// Automatic save before leaving. finished(error) is always called; error is
// empty when everything went well.
function saveBeforeQuit(finished){
    var failed = function(error){ finished(error) }
    if(root.currentFile.toString() !== ""){
        saveProject(root.currentFile, function(){ finished("") }, failed)
        return
    }
    callWorkSpace("isWorkSpaceEmpty()", function(empty){
        if(empty) finished("")
        else saveProject(Utility.autosaveFile, function(){ finished("") }, failed)
    }, failed)
}
