/**
 * Created by jessy ndaya on 10/20/2017.
 */

// Emoji blocks: [block type, emoji]. The emojis are ordinary Unicode characters,
// so the exported programs show them on every platform without any picture.
// Only use emojis that are old enough (Unicode 10 or before) and that are not
// combined sequences: the others are missing on older phones and computers.
// The block types are written in the saved projects: never rename them.
var EMOJIS = [
    ['smile_emoji', '😜'],
    ['pleure_emoji', '😢'],
    ['nerd_emoji', '🤓'],
    ['hear_emoji', '😡'],
    ['AgentSmith_emoji', '🕵️'],
    ['Avatar_emoji', '👽'],
    ['Boxing_emoji', '🥊'],
    ['Brain_emoji', '🧠'],
    ['Breastfeeding_emoji', '🤱'],
    ['Bride_emoji', '👰'],
    ['Controller_emoji', '🎮'],
    ['Cool_emoji', '😎'],
    ['Corgi_emoji', '🐕'],
    ['Crazy_emoji', '🤪'],
    ['Crying_emoji', '😭'],
    ['DateManWoman_emoji', '👫'],
    ['DJ_emoji', '🎧'],
    ['Evil_emoji', '😈'],
    ['Folder_emoji', '📁'],
    ['FortuneTeller_emoji', '🔮'],
    ['FrankensteinsMonster_emoji', '👹'],
    ['FsocietyMask_emoji', '🎭'],
    ['Geisha_emoji', '👘'],
    ['Groom_emoji', '🤵'],
    ['GuestFemale_emoji', '👩'],
    ['HandCursor_emoji', '✋'],
    ['Happy_emoji', '😊'],
    ['Hearing_emoji', '👂'],
    ['HeartWithArrow_emoji', '💘'],
    ['InLove_emoji', '😍'],
    ['Jumper_emoji', '👕'],
    ['Kiss_emoji', '😘'],
    ['LikeFilled_emoji', '❤️'],
    ['LikeIt_emoji', '👍'],
    ['Linux_emoji', '🐧'],
    ['LOL_emoji', '😂'],
    ['MentalState_emoji', '🤔'],
    ['Mime_emoji', '🤡'],
    ['MouseRightClick_emoji', '🖱️'],
    ['Pig_emoji', '🐷'],
    ['Pokemon_emoji', '⚡'],
    ['Print_emoji', '🖨️'],
    ['Python_emoji', '🐍'],
    ['Question_emoji', '❓'],
    ['Save_emoji', '💾'],
    ['Silent_emoji', '🤐'],
    ['Sleep_emoji', '💤'],
    ['SteveJobs_emoji', '🍎'],
    ['Tango_emoji', '💃'],
    ['UnderComputer_emoji', '💻'],
    ['USBDisconnected_emoji', '🔌'],
    ['USBOff_emoji', '📴'],
    ['Vampire_emoji', '🧛'],
    ['VenomHead_emoji', '👾'],
    ['WatchTVinBed_emoji', '📺'],
    ['Windows_emoji', '📱'],
    ['Wink_emoji', '😉'],
    ['Workstation_emoji', '🖥️'],
    ['Zombie_emoji', '🧟']
];

EMOJIS.forEach(function(emoji) {
    var type = emoji[0], text = emoji[1];

    Blockly.Blocks[type] = {
        init: function() {
            this.jsonInit({
                "message0": text,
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
