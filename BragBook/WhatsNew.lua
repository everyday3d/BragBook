-- What's new, shown in the What's new window. Made from CHANGELOG.md by tools\make_whatsnew.ps1: do not edit by hand.
local ADDON, ns = ...
ns.NewsData = {
    { version = "0.11.0", changes = {
        "The options page has a new look: a title band, a switch for each setting and teal buttons.",
        "The options are in two columns: what the book shows, and the window style.",
        "Fully quit and restart the game after updating (there is a new file).",
    } },
    { version = "0.10.1", changes = {
        "The new record card and its sound are switched off for now. Records are still told in chat.",
    } },
    { version = "0.10.0", changes = {
        "Merry Christmas!",
        "Fully restart the game after updating (this version adds a new file).",
        "Spell records: each spell's best total in one fight, with the one before it. Open it with the Spell records button under the book, or /brag records.",
        "A \"NEW RECORD!\" card when any spell beats its best, a \"Your best\" line on the spell's tooltip, an optional sound, and a click to quieten a spell.",
    } },
    { version = "0.9.1", changes = {
        "The new record card and chat message now name the move: \"Biggest Frostbolt yet: 3,252 in one fight\".",
    } },
    { version = "0.9.0", changes = {
        "Fully restart the game after updating.",
        "A \"NEW RECORD!\" card pops up when you beat your biggest move in a fight.",
        "/brag toast shows you the card.",
        "The \"Biggest single hit\" record is gone: the game hides hit amounts from addons, so it could never fill in.",
    } },
    { version = "0.8.0", changes = {
        "Two new records: your biggest single hit (when you are solo) and your biggest move in a fight.",
        "New record messages in chat carry the game's icons.",
    } },
    { version = "0.7.0", changes = {
        "Fully restart the game after updating.",
        "Dungeons and raids chapter: raids entered, bosses downed and wipes (dungeons and raids counted apart), deaths inside, dungeons finished with no wipe, time inside, your longest stay and longest boss fight, your favourite dungeon and your nemesis boss.",
        "Boss by boss: your fastest kill says which boss it was against, and the nemesis shows how often it wiped you. /brag bosses lists every boss you have met: kills, wipes, quickest kill and where it lives.",
        "Boss progress: different bosses downed (each counted once), dungeons beaten end to end, and the dungeon you are closest to finishing. The boss lists come from the game's own boss fights, put together by OneForAll (Smoergi, GPL-3.0).",
        "OneForAll support (only if you have OneForAll): a Brag Book page in its \"3rd party plugins\" tab, an info bar element, and a new number, best in slot items looted, using its best in slot lists.",
        "New coloured pictures for every number and chapter, drawn for the book.",
        "New artwork for the window: a banner, a glow over the pages and rays behind the brag of the moment.",
        "Twenty new jokes for each new number.",
        "One What's new window for all of my addons: after an update it opens by itself and lists every addon you have, each with its logo. Open it any time with /brag new. A shout out to the guild Leave it to Cleaver.",
        "These numbers are counted from this version on; the game keeps no history of them.",
    } },
    { version = "0.6.1", changes = {
        "Fully restart the game after updating.",
        "After an update, what changed is shown in chat, once.",
    } },
}
