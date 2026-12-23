import QtQuick
import QtQuick.Window
import QtTest

TestCase {
    id: test
    name: "Kodaka"
    when: true
    property var app
    property var page
    property var consoleWindow

    function find(item, name){
        if(!item) return null
        for(var i = 0; i < item.data.length; i++){
            var child = item.data[i]
            if(!child) continue
            if(child.toString().indexOf(name) === 0) return child
            var found = child.data !== undefined ? find(child, name) : null
            if(found) return found
        }
        return null
    }

    // runs JavaScript in the workspace page and waits for the value
    function js(script){
        var result = {done: false}
        page.engine.runJavaScript(script, function(value){
            result.value = value
            result.done = true
        })
        tryVerify(function(){ return result.done }, 10000, script)
        return result.value
    }

    function exportOf(language){
        var result = js("exportCode('" + language + "')")
        verify(result.ok, language + ": " + result.error)
        return result.value
    }

    function openExample(name){
        app.api.openFile(Utility.exampleFile(name), true)
        wait(0)
        tryVerify(function(){ return !js("isWorkSpaceEmpty()").value }, 5000, name)
    }

    function messageCount(){ return consoleWindow.messages.count }

    function initTestCase(){
        var component = Qt.createComponent("qrc:/Window/MainApp.qml")
        compare(component.status, Component.Ready, component.errorString())
        app = component.createObject(null)
        tryVerify(function(){ return app.ready }, 30000, "workspace page")
        page = find(app.contentItem, "WebEngineCorps")
        verify(page)
        consoleWindow = app.consoleWindow
        verify(consoleWindow)
    }

    function init(){
        js("clearWorkSpace()")
        app.currentFile = ""
        app.lastError = ""
    }

    function cleanup(){
        consoleWindow.close()
    }

    function test_files_data(){
        return [
            {tag: "simple", name: "a.kdk"},
            {tag: "accents and spaces", name: "Mon dossier é/projet 100% à moi.kdk"}
        ]
    }
    function test_files(data){
        var folder = data.name.indexOf("/") > 0
        var url = workDir + "/" + data.name.split("/").map(encodeURIComponent).join("/")
        if(folder) testSetup.makeFolder(data.name.split("/")[0])
        var text = "première ligne\n\"deuxième\" \\ ligne\n"
        verify(Utility.saveFile(url, text), Utility.errorString)
        compare(Utility.readFile(url), text)
    }

    function test_oldEncoding(){
        compare(Utility.readFile(workDir + "/latin1.kdk"), "café\nligne 2")
    }

    function test_fileErrors(){
        compare(Utility.readFile(workDir + "/absent.kdk"), "")
        verify(Utility.errorString.indexOf("absent.kdk") >= 0)
        verify(!Utility.saveFile(workDir + "/absent/x.kdk", "x"))
    }

    function test_saveAndOpen(){
        openExample("Liste.kdk")
        var before = exportOf("JavaScript")
        var file = workDir + "/saved.kdk"
        app.api.saveProject(file)
        tryVerify(function(){ return app.currentFile.toString() === file }, 5000)
        compare(app.recentFile.toString(), file)
        app.api.newProject()
        tryVerify(function(){ return app.currentFile.toString() === "" }, 5000)
        verify(js("isWorkSpaceEmpty()").value)
        app.api.openFile(file)
        tryVerify(function(){ return app.currentFile.toString() === file }, 5000)
        compare(exportOf("JavaScript"), before)
    }

    // a damaged file must neither empty the workspace nor become the current file
    function test_damagedFile_data(){
        return [
            {tag: "not xml", text: "bonjour"},
            {tag: "truncated", text: "<xml><block type=\"text\">"},
            {tag: "unknown block", text: "<xml><block type=\"inconnu\"></block></xml>"}
        ]
    }
    function test_damagedFile(data){
        openExample("Liste.kdk")
        var before = exportOf("JavaScript")
        var file = workDir + "/bad.kdk"
        verify(Utility.saveFile(file, data.text))
        app.api.openFile(file)
        tryVerify(function(){ return app.lastError !== "" }, 5000)
        compare(app.currentFile.toString(), "")
        compare(exportOf("JavaScript"), before)
    }

    function test_import(){
        openExample("Liste.kdk")
        var count = js("workSpace.getAllBlocks().length")
        app.api.importFile(Utility.exampleFile("hello_kodaka.kdk"))
        tryVerify(function(){ return js("workSpace.getAllBlocks().length") > count }, 5000)
    }

    function test_exports(){
        var names = ["Liste", "table_de_multiplication", "divers", "hello_kodaka", "table_de_sinus"]
        for(var i = 0; i < names.length; i++){
            openExample(names[i] + ".kdk")
            verify(exportOf("JavaScript").indexOf("alert") > 0)
            verify(exportOf("Python").indexOf("print") >= 0)
            verify(exportOf("PHP").indexOf("print") >= 0)
        }
        var file = workDir + "/programme.py"
        app.api.exportTo("Python", file)
        tryVerify(function(){ return Utility.readFile(file).indexOf("# -*- coding: utf-8 -*-\n") === 0 }, 5000)
    }

    // every block of the toolbox must exist, with its generators and its pictures
    function test_toolbox(){
        var missing = js("Array.from(document.querySelectorAll('#toolbox block'))" +
            ".map(function(b){ return b.getAttribute('type') }).filter(function(t){" +
            "return !Blockly.Blocks[t] || !Blockly.JavaScript[t] || !Blockly.Python[t] || !Blockly.PHP[t] })")
        compare(missing.length, 0, missing.join())
        var emojis = js("EMOJIS")
        verify(emojis.length > 50)
        for(var i = 0; i < emojis.length; i++){
            js("addBlocks('<xml><block type=\"text_print\"><value name=\"TEXT\"><block type=\"" + emojis[i][0] + "\"></block></value></block></xml>', true)")
            var languages = ["JavaScript", "Python", "PHP"]
            for(var l = 0; l < languages.length; l++)
                verify(exportOf(languages[l]).indexOf("'" + emojis[i][1] + "'") > 0, emojis[i][0])
        }
    }

    function test_runProgram(){
        openExample("Liste.kdk")
        app.api.runprograme()
        tryVerify(function(){ return messageCount() === 5 }, 15000)
        compare(consoleWindow.messages.get(1).message, "Kinshasa")
        // a second run starts with an empty console
        app.api.runprograme()
        tryVerify(function(){ return messageCount() === 0 }, 5000)
        tryVerify(function(){ return messageCount() === 5 }, 15000)
    }

    function test_emojiInConsole(){
        openExample("hello_kodaka.kdk")
        app.api.runprograme()
        tryVerify(function(){ return messageCount() === 2 }, 15000)
        compare(consoleWindow.messages.get(1).message, "\uD83D\uDE0A")
    }

    function test_question(){
        openExample("table_de_multiplication.kdk")
        app.api.runprograme()
        tryVerify(function(){ return consoleWindow.request !== null }, 15000)
        // the answer can be typed at once, without a click
        tryVerify(function(){
            var item = consoleWindow.activeFocusItem
            return item !== null && item.readOnly === false
        }, 3000, "keyboard focus")
        consoleWindow.activeFocusItem.text = "7"
        consoleWindow.activeFocusItem.accepted()
        tryVerify(function(){ return messageCount() === 11 }, 15000)
        compare(consoleWindow.messages.get(10).message, "7 x 10 = 70")
        compare(consoleWindow.messages.get(0).answer, "7")
    }

    function test_closeDuringQuestion(){
        openExample("table_de_multiplication.kdk")
        app.api.runprograme()
        tryVerify(function(){ return consoleWindow.request !== null }, 15000)
        consoleWindow.close()
        openExample("Liste.kdk")
        app.api.runprograme()
        tryVerify(function(){ return messageCount() === 5 }, 15000)
    }

    function test_programError(){
        consoleWindow.start("inconnu();")
        tryVerify(function(){ return messageCount() === 1 }, 15000)
        verify(consoleWindow.messages.get(0).message.indexOf("Erreur") === 0)
    }

    // neither the editor nor the next program may be blocked
    function test_endlessProgram_data(){
        return [{tag: "silent", code: "while(true){}"},
                {tag: "talkative", code: "while(true) alert('x')"}]
    }
    function test_endlessProgram(data){
        consoleWindow.start(data.code)
        wait(2000)
        verify(js("isWorkSpaceEmpty()").ok)
        verify(messageCount() <= consoleWindow.maxMessages)
        consoleWindow.start("alert('ok')")
        tryVerify(function(){ return messageCount() === 1 && consoleWindow.messages.get(0).message === "ok" }, 15000)
    }

    function test_variableName_data(){
        return [{tag: "accept", accept: true}, {tag: "cancel", accept: false}]
    }
    function test_variableName(data){
        page.engine.runJavaScript("window.answer = 'waiting'; window.answer = prompt('Nom ?', 'defaut')")
        tryVerify(function(){ return page.request !== null }, 5000)
        var dialog = find(page, "AlertDialogue")
        compare(dialog.message, "Nom ?")
        compare(dialog.prompt, "defaut")
        dialog.prompt = "x1"
        if(data.accept) dialog.accept()
        else dialog.reject()
        compare(js("String(window.answer)"), data.accept ? "x1" : "null")
    }

    function test_compileExe(){
        openExample("hello_kodaka.kdk")
        testSetup.makeFolder("out")
        var file = workDir + "/out/mon jeu.exe"
        for(var i = 0; i < 2; i++){   // the second time replaces the program
            app.api.compileExe(file)
            tryVerify(function(){ return Utility.readFile(file) === "runtime" }, 5000)
        }
        compare(app.lastError, "")
        verify(Utility.readFile(workDir + "/out/jscompile.js").indexOf("Mbote") > 0)
        compare(Utility.readFile(workDir + "/out/runtime.dll"), "dll")
    }

    // the package must contain the current program, not the previous one
    function test_compileApk(){
        if(Qt.platform.os === "windows") skip("the fake Android tools are shell scripts")
        var file = workDir + "/mon jeu.apk"
        openExample("Liste.kdk")
        app.api.compileApk(file)
        tryVerify(function(){ return Utility.readFile(file).indexOf("Kinshasa") > 0 }, 5000)
        js("clearWorkSpace()")
        openExample("hello_kodaka.kdk")
        app.api.compileApk(file)
        tryVerify(function(){ return Utility.readFile(file).indexOf("Mbote") > 0 }, 5000)
        verify(Utility.readFile(file).indexOf("Kinshasa") < 0)
        compare(app.lastError, "")
    }

    // last test: the project is written before the window closes
    function test_zz_close(){
        openExample("Liste.kdk")
        app.close()
        verify(app.visible)
        tryVerify(function(){ return !app.visible }, 6000)
        verify(Utility.readFile(Utility.autosaveFile).indexOf("Kinshasa") > 0)
    }
}
