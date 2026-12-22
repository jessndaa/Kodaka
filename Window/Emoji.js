.pragma library

// Pictures (in consoleView/images/) of the emojis defined in Block/AppCore/Addons.js
var FILES = {
    "Crazy": "Crazy_48px.png",
    "pleure": "Crying_48px.png",
    "nerd": "Nerd_48px.png",
    "hear": "Swearing Female_48px.png",
    "AgentSmith": "Agent Smith_48px.png",
    "Avatar": "Avatar_48px.png",
    "Boxing": "Boxing 2_48px.png",
    "Brain": "Brain_48px.png",
    "Breastfeeding": "Breastfeeding_48px.png",
    "Bride": "Bride_48px.png",
    "Controller": "Controller_48px.png",
    "Cool": "Cool_48px.png",
    "Corgi": "Corgi_48px.png",
    "Crying": "Crying_48px.png",
    "DateManWoman": "Date Man Woman_48px.png",
    "DJ": "DJ_48px.png",
    "Evil": "Evil_48px.png",
    "Folder": "Folder_48px.png",
    "FortuneTeller": "Fortune Teller_48px.png",
    "FrankensteinsMonster": "Frankensteins Monster_48px.png",
    "FsocietyMask": "Fsociety Mask_48px.png",
    "Geisha": "Geisha_48px.png",
    "Groom": "Groom_48px.png",
    "GuestFemale": "Guest Female_48px.png",
    "HandCursor": "Hand Cursor_48px.png",
    "Happy": "Happy_48px.png",
    "Hearing": "Hearing_48px.png",
    "HeartWithArrow": "Heart With Arrow_48px.png",
    "InLove": "In Love_48px.png",
    "Jumper": "Jumper_48px.png",
    "Kiss": "Kiss_48px.png",
    "LikeFilled": "Like Filled_48px.png",
    "LikeIt": "Like It_48px.png",
    "Linux": "Linux_48px.png",
    "LOL": "LOL_48px.png",
    "MentalState": "Mental State_48px.png",
    "Mime": "Mime_48px.png",
    "MouseRightClick": "Mouse Right Click_48px.png",
    "Pig": "Pig_48px.png",
    "Pokemon": "Pokemon_40px.png",
    "Print": "Print_48px.png",
    "Python": "Python_48px.png",
    "Question": "Question_48px.png",
    "Save": "Save_48px.png",
    "Silent": "Silent_48px.png",
    "Sleep": "Sleep_48px.png",
    "SteveJobs": "Steve Jobs_48px.png",
    "Tango": "Tango_48px.png",
    "UnderComputer": "Under Computer_48px.png",
    "USBDisconnected": "USB Disconnected_48px.png",
    "USBOff": "USB Off_48px.png",
    "Vampire": "Vampire_48px.png",
    "VenomHead": "Venom Head_48px.png",
    "WatchTVinBed": "Watch TV in Bed_48px.png",
    "Windows": "Windows_48px.png",
    "Wink": "Wink_48px.png",
    "Workstation": "Workstation_48px.png",
    "Zombie": "Zombie_48px.png",
    "surprise": "Surprised_48px.png"
};

// file of a message that is exactly one emoji, otherwise ""
function single(message) {
    var match = /^<emoji>(\w+)<\/emoji>$/.exec(message);
    return match && FILES[match[1]] ? FILES[match[1]] : "";
}

// message as rich text, with the emojis it contains as inline pictures
function toRichText(message, folder) {
    var text = String(message).replace(/&/g, "&amp;").replace(/</g, "&lt;")
                              .replace(/>/g, "&gt;").replace(/\n/g, "<br>");
    return text.replace(/&lt;emoji&gt;(\w+)&lt;\/emoji&gt;/g, function(found, name) {
        if (!FILES[name]) return found;
        return '<img src="' + folder + "/" + encodeURIComponent(FILES[name]) + '" width="24" height="24">';
    });
}
