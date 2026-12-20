-- What's new, shown in the What's new window. Made from CHANGELOG.md by tools\make_whatsnew.ps1: do not edit by hand.
local ADDON, ns = ...
ns.NewsData = {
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
    { version = "0.6.0", changes = {
        "Earning chapter: gold looted, from quests, vendors, grey junk, mail, trades and elsewhere, plus your best money maker.",
        "Spending chapter: vendors, repairs, trainers, flights, the auction house, mail, trades and elsewhere, plus your biggest money pit.",
        "Each new number has 20 ways to brag about it. Loot, trades, elsewhere and everything spent (except repairs) are counted from this version on.",
        "Oops chapter: out of range, facing the wrong way, out of mana or rage, full bags, and trying things while dead or stunned.",
        "More to brag about: auctions sold and your best sale, biggest purchase and repair, bosses, wipes, not ready, oom, brb, gz, whispers, longest session, mounting up, pet deaths, broken gear, destroyed items and screenshots.",
        "The new brags are all about life in Azeroth. These new numbers count from this version on.",
        "Minimap button: click to open the book, right-click for options, drag to move it. Untick it in the options to hide it.",
        "New window: it opens on a front page with a brag of the moment (click to shout it, right-click for another), three trophies and a tile for each chapter.",
        "Window style: pick Front page, Cards (the previous window) or List in the options. Everyone starts on Front page, unless they had the old style ticked.",
        "The Work chapter is now Professions. Loot rolls moved to Social and grey junk to Earning.",
        "The money numbers that were under Shame and Work moved into these chapters and now show by default.",
    } },
    { version = "0.5.0", changes = {
        "Fully restart the game after updating (this version adds new files).",
        "Brags are now announcements, with a town crier opening and a parting line.",
        "20 jokes for every stat, about 1,260 in all.",
        "20 openers and 20 closers.",
        "Each brag moves on to the next set of jokes, and Brag Book remembers where it got to between logins.",
    } },
    { version = "0.4.1", changes = {
        "Fully restart the game after updating (this version adds a new file).",
        "/brag debug: prints your version and any errors from the addon since you logged in, ready to screenshot for a bug report.",
    } },
    { version = "0.4.0", changes = {
        "An \"Old style window\" tick in the options brings back the window with the chapter names down the left. Hovering a row there shows the same details as a card.",
    } },
    { version = "0.3.1", changes = {
        "Card names, some numbers and some buttons could show up blank.",
        "A long card name was cut off.",
        "Hover a card to see what it counts, your all-time and this-login numbers, and how it reads as a brag.",
    } },
    { version = "0.3.0", changes = {
        "A new card window: your headline number up top, chapters as tabs, and every number on its own card with a game icon.",
        "A cleaner, modern font.",
        "Brag to say, party or guild from three buttons along the bottom.",
        "Your name and level at the top of the window.",
    } },
}
