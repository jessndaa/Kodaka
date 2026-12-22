/**
 * Created by jessy ndaya on 10/20/2017.
 */

// Emoji blocks: [block type, picture in media/emoji/, name printed by the program].
// The console (Window/Emoji.js) turns "<emoji>name</emoji>" back into a picture.
var EMOJIS = [
    ['smile_emoji', 'Crazy_48px.png', 'Crazy'],
    ['pleure_emoji', 'Crying_48px.png', 'pleure'],
    ['nerd_emoji', 'Nerd_48px.png', 'nerd'],
    ['hear_emoji', 'Swearing Female_48px.png', 'hear'],
    ['AgentSmith_emoji', 'Agent Smith_48px.png', 'AgentSmith'],
    ['Avatar_emoji', 'Avatar_48px.png', 'Avatar'],
    ['Boxing_emoji', 'Boxing 2_48px.png', 'Boxing'],
    ['Brain_emoji', 'Brain_48px.png', 'Brain'],
    ['Breastfeeding_emoji', 'Breastfeeding_48px.png', 'Breastfeeding'],
    ['Bride_emoji', 'Bride_48px.png', 'Bride'],
    ['Controller_emoji', 'Controller_48px.png', 'Controller'],
    ['Cool_emoji', 'Cool_48px.png', 'Cool'],
    ['Corgi_emoji', 'Corgi_48px.png', 'Corgi'],
    ['Crazy_emoji', 'Crazy_48px.png', 'Crazy'],
    ['Crying_emoji', 'Crying_48px.png', 'Crying'],
    ['DateManWoman_emoji', 'Date Man Woman_48px.png', 'DateManWoman'],
    ['DJ_emoji', 'DJ_48px.png', 'DJ'],
    ['Evil_emoji', 'Evil_48px.png', 'Evil'],
    ['Folder_emoji', 'Folder_48px.png', 'Folder'],
    ['FortuneTeller_emoji', 'Fortune Teller_48px.png', 'FortuneTeller'],
    ['FrankensteinsMonster_emoji', 'Frankensteins Monster_48px.png', 'FrankensteinsMonster'],
    ['FsocietyMask_emoji', 'Fsociety Mask_48px.png', 'FsocietyMask'],
    ['Geisha_emoji', 'Geisha_48px.png', 'Geisha'],
    ['Groom_emoji', 'Groom_48px.png', 'Groom'],
    ['GuestFemale_emoji', 'Guest Female_48px.png', 'GuestFemale'],
    ['HandCursor_emoji', 'Hand Cursor_48px.png', 'HandCursor'],
    ['Happy_emoji', 'Happy_48px.png', 'Happy'],
    ['Hearing_emoji', 'Hearing_48px.png', 'Hearing'],
    ['HeartWithArrow_emoji', 'Heart With Arrow_48px.png', 'HeartWithArrow'],
    ['InLove_emoji', 'In Love_48px.png', 'InLove'],
    ['Jumper_emoji', 'Jumper_48px.png', 'Jumper'],
    ['Kiss_emoji', 'Kiss_48px.png', 'Kiss'],
    ['LikeFilled_emoji', 'Like Filled_48px.png', 'LikeFilled'],
    ['LikeIt_emoji', 'Like It_48px.png', 'LikeIt'],
    ['Linux_emoji', 'Linux_48px.png', 'Linux'],
    ['LOL_emoji', 'LOL_48px.png', 'LOL'],
    ['MentalState_emoji', 'Mental State_48px.png', 'MentalState'],
    ['Mime_emoji', 'Mime_48px.png', 'Mime'],
    ['MouseRightClick_emoji', 'Mouse Right Click_48px.png', 'MouseRightClick'],
    ['Pig_emoji', 'Pig_48px.png', 'Pig'],
    ['Pokemon_emoji', 'Pokemon_40px.png', 'Pokemon'],
    ['Print_emoji', 'Print_48px.png', 'Print'],
    ['Python_emoji', 'Python_48px.png', 'Python'],
    ['Question_emoji', 'Question_48px.png', 'Question'],
    ['Save_emoji', 'Save_48px.png', 'Save'],
    ['Silent_emoji', 'Silent_48px.png', 'Silent'],
    ['Sleep_emoji', 'Sleep_48px.png', 'Sleep'],
    ['SteveJobs_emoji', 'Steve Jobs_48px.png', 'SteveJobs'],
    ['Tango_emoji', 'Tango_48px.png', 'Tango'],
    ['UnderComputer_emoji', 'Under Computer_48px.png', 'UnderComputer'],
    ['USBDisconnected_emoji', 'USB Disconnected_48px.png', 'USBDisconnected'],
    ['USBOff_emoji', 'USB Off_48px.png', 'USBOff'],
    ['Vampire_emoji', 'Vampire_48px.png', 'Vampire'],
    ['VenomHead_emoji', 'Venom Head_48px.png', 'VenomHead'],
    ['WatchTVinBed_emoji', 'Watch TV in Bed_48px.png', 'WatchTVinBed'],
    ['Windows_emoji', 'Windows_48px.png', 'Windows'],
    ['Wink_emoji', 'Wink_48px.png', 'Wink'],
    ['Workstation_emoji', 'Workstation_48px.png', 'Workstation'],
    ['Zombie_emoji', 'Zombie_48px.png', 'Zombie']
];

EMOJIS.forEach(function(emoji) {
    var type = emoji[0], picture = emoji[1], text = '<emoji>' + emoji[2] + '</emoji>';

    Blockly.Blocks[type] = {
        init: function() {
            this.jsonInit({
                "message0": "%1",
                "args0": [
                    {
                        "type": "field_image",
                        "src": "media/emoji/" + picture,
                        "width": 20,
                        "height": 20
                    }
                ],
                "output": "String",
                "colour": 350,
                "tooltip": "emoji a utiliser"
            });
        }
    };

    // a block without a generator would make the whole export fail
    ['JavaScript', 'Python', 'PHP'].forEach(function(language) {
        var generator = Blockly[language];
        generator[type] = function() {
            return [generator.quote_(text), generator.ORDER_ATOMIC];
        };
    });
});
