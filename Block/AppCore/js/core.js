/**
 * Created by Jessy NDAYA on 10/20/2017.
 */

// Functions called by the application (Window/MainApp.js) with runJavaScript().
// Each one returns {ok: true, value: ...} or {ok: false, error: "..."}.
function kodakaResult(action) {
    try {
        return {ok: true, value: action()};
    } catch (e) {
        return {ok: false, error: String((e && e.message) || e)};
    }
}

function isWorkSpaceEmpty() {
    return kodakaResult(function() {
        return workSpace.getAllBlocks().length === 0;
    });
}

function getWorkSpaceText() {
    return kodakaResult(function() {
        return Blockly.Xml.domToPrettyText(Blockly.Xml.workspaceToDom(workSpace));
    });
}

// language: "JavaScript", "Python" or "PHP"
function exportCode(language) {
    return kodakaResult(function() {
        return Blockly[language].workspaceToCode(workSpace);
    });
}

function clearWorkSpace() {
    return kodakaResult(function() {
        workSpace.clear();
    });
}

function readBlocks(text) {
    var xml = Blockly.Xml.textToDom(text);
    if (xml.getElementsByTagName('parsererror').length)
        throw new Error("ce n'est pas un projet Kodaka valide");
    // Blockly accepts unknown blocks, but then no export works any more
    ['block', 'shadow'].forEach(function(tag) {
        Array.from(xml.getElementsByTagName(tag)).forEach(function(block) {
            var type = block.getAttribute('type');
            if (!Blockly.Blocks[type]) throw new Error("bloc inconnu : " + type);
        });
    });
    return xml;
}

// Adds the blocks of a project to the workspace. If the project is damaged,
// the workspace is left as it was.
function addBlocks(text, clearFirst) {
    return kodakaResult(function() {
        var xml = readBlocks(text);
        var backup = Blockly.Xml.workspaceToDom(workSpace);
        try {
            if (clearFirst) workSpace.clear();
            Blockly.Xml.domToWorkspace(xml, workSpace);
        } catch (e) {
            workSpace.clear();
            Blockly.Xml.domToWorkspace(backup, workSpace);
            throw e;
        }
    });
}

function loadWorkSpace(text) {
    return addBlocks(text, true);
}

function importWorkSpace(text) {
    return addBlocks(text, false);
}
