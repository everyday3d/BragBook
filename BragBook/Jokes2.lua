-- Brag Book: a second helping, eight more jokes a stat (twenty in all). Same rules as Jokes.lua.
local _, ns = ...
local J = ns.jokes
local function More(key, block) J[key] = J[key] .. "\n" .. block end

More("kills", [[
%s killing blow{s}. Signs autographs on the corpses.
%s killing blow{s}. Counted twice to be sure.
%s foe{s} felled. Their cousins have been informed.
%s killing blow{s}. Mostly the sneaky kind.
%s last hit{s}. Waited politely until they were weak.
%s killing blow{s}. Posing was compulsory.
%s scalp{s}, metaphorically. The literal ones went to a vendor.
%s killing blow{s}. Somewhere a hunter is crying.]])

More("critters", [[
%s critter{s}. Children in Stormwind hide their pets.
%s critter{s}. The legend of the squirrel butcher grows.
%s critter{s}. They never saw it coming. Too small to look up.
%s critter{s}. Area damage has consequences.
%s critter{s}. A sheep was involved. We do not discuss it.
%s critter{s}. Nature is writing a strongly worded letter.
%s critter{s}. Training for the big leagues.
%s critter{s}. Rats speak of little else.]])

More("deaths", [[
%s death{s}. The graveyard has named a bench.
%s death{s}. It builds character, and there is so much character.
%s death{s}. Released spirit faster than anyone alive.
%s death{s}. 'Totally meant to do that.'
%s death{s}. Lies down for a living.
%s death{s}. Has a preferred corpse pose.
%s death{s}. The angel rolls her eyes.
%s death{s}. Undertakers send flowers.]])

More("life", [[
%s without dying. A miracle witnessed by nobody.
Survived %s. Was in town the entire time.
Record without a corpse run: %s. Treasure it.
%s of life. Pure luck, start to finish.
Made it %s. Then tried something clever.
%s unbeaten by gravity, boars or common sense.
Longest streak of being alive: %s. Adorable.
%s, not one death. Healers took notes.]])

More("bestDamage", [[
%s damage in one fight. The ground is still smoking.
One fight, %s damage. Over one pair of boots.
%s damage in a fight. Please consider talking it out.
%s damage in one bout. The enemy only wanted directions.
%s damage in one fight. Will never be doing that again.
%s damage in one fight. Ask about it. Please ask.
Single fight record: %s damage. Chest duly puffed.
%s damage in one fight. Unwitnessed, naturally.]])

More("bestDps", [[
%s damage a second. Blink and it was over.
%s a second. The keyboard is a write off.
%s damage a second. Everything lined up once.
%s damage per second. Recorded by a totally unbiased meter.
%s a second. The rest of the fight was walking.
%s damage a second. Peaked. It is all downhill now.
%s damage a second. Threat level: oh no.
%s a second. Frankly showing off.]])

More("bestHealing", [[
%s healed in one fight. Somebody pulled three packs.
%s healed in one fight. The tank says it felt fine.
%s healing in one bout. Sweating through the robes.
%s healed in one go. Still got blamed for the wipe.
%s healed in one fight. Heroes do not get loot.
%s in one fight of healing. Coffee was required.
%s healed in one fight. Panic is a valid rotation.
%s healed in a single fight. Fire remains popular.]])

More("damage", [[
%s damage. Insurance premiums have gone up.
%s damage dealt. Diplomacy was not attempted.
%s damage in total. The boars have lawyers now.
%s damage. Swings first, reads the quest later.
%s damage. A one person natural disaster.
%s damage. Sorry about the wall.
%s damage so far. Hobbies include more damage.
%s damage. The weapon has asked for a day off.]])

More("healing", [[
%s healed. The warlock still says it was not enough.
%s healed. Keeps idiots alive as a public service.
%s healing. Runs on water and resentment.
%s healed. Deserves every purple in the raid.
%s healed. Green bars are a love language.
%s healed. Some wounds were their own fault. All of them.
%s healing done. Bedside manner: none.
%s healed. Could let them die. Chooses not to. Mostly.]])

More("interrupts", [[
%s interrupt{s}. Talking over wizards since day one.
%s cast{s} stopped. The mage has lost the train of thought.
%s interrupt{s}. Kicks first, apologises never.
%s cast{s} fizzled. Delicious.
%s interrupt{s}. Somewhere a healer mob is fuming.
%s spell{s} denied. Please try again later.
%s interrupt{s}. Timing of a comedy professional.
%s cast{s} booted into next week.]])

More("foot", [[
%s on foot. Mount money went on snacks.
%s walked. Has seen every rock personally.
%s on foot. Followed the arrow into a cliff.
%s walked and run, mostly in circles.
%s on foot. Forrest has nothing on this.
%s of legwork. Skipped no leg day.
%s on foot. Auto run did the heavy lifting.
%s walked. Sometimes into walls.]])

More("ridden", [[
%s ridden. The mount has filed for custody of its own back.
%s mounted. Got knocked off by a very small kobold.
%s ridden. Bow legged and proud.
%s on the mount. Indicators never used.
%s ridden. Has run over several snakes.
%s ridden. Speeding tickets are pending.
%s in the saddle, humming the whole way.
%s ridden. The mount knows the way better.]])

More("swum", [[
%s swum. Pruney from head to toe.
%s swum. Went the long way round to avoid a bridge.
%s of splashing. Scared off every fish.
%s swum. Claims to have seen a whale.
%s in the drink. Armour is rusting nicely.
%s swum. Lifeguards are on standby.
%s swum. Deep water, shallow plan.
%s of backstroke, admiring the sky.]])

More("flights", [[
%s flight{s}. Never tips the flight master.
%s flight{s}. Sings on board. Badly.
%s flight{s}. Has personally upset every gryphon.
%s flight{s}. Still grips on the turns.
%s flight{s}. Luggage was lost on none of them.
%s flight{s}. Alt tabbed on every single one.
%s flight{s}. Feathers in places.
%s flight{s}. The bird requests hazard pay.]])

More("airtime", [[
%s airborne. Has become part cloud.
%s aloft. Did the washing up in the meantime.
%s of flight. Saw everyone else working below.
%s in the air. Feet have filed a missing report.
%s of flying. No legroom whatsoever.
%s spent up there. Practically a bird.
%s airborne. Jet lag, but with feathers.
%s in the sky, making a sandwich.]])

More("jumps", [[
%s jump{s}. The ground feels rejected.
%s jump{s}. Every doorway must be celebrated.
%s jump{s}. No obstacle was required.
%s jump{s}. Bunnies are filing for copyright.
%s jump{s}. Jumps while talking to the king.
%s jump{s}. Knees of an old kodo.
%s bounce{s}. Cannot queue without them.
%s jump{s}. Somebody please hide the space bar.]])

More("hearths", [[
%s hearth{s}. Abandons parties with a gentle glow.
%s trip{s} home. Forgot something every time.
%s hearth{s}. The bed there is excellent.
%s hearth{s}. Taxi service by rock.
%s hearth{s}. Interrupted halfway far too often.
%s use{s} of the hearthstone. It is getting warm.
%s hearth{s}. Running away, professionally.
%s hearth{s}. Mum said be home for tea.]])

More("earned", [[
%s earned. Counts it at night by candle.
%s earned. Dragons are taking notes on hoarding.
%s earned. Still haggles over five copper.
%s earned. Suddenly has many cousins.
%s earned. Pockets jingle audibly.
%s earned. Not a cent of it from guild dues.
%s earned. The bank has sent a fruit basket.
%s earned. Vulgar amounts, tastefully.]])

More("spent", [[
%s spent. Impulse control not found.
%s spent. The receipt is three zones long.
%s blown on things now sitting in the bank.
%s spent. Goblins toast this name nightly.
%s spent. Some of it on flights to nowhere.
%s gone. Worth it for the tabard.
%s spent. Broke, but fabulous.
%s spent. The wallet echoes.]])

More("richest", [[
Fattest wallet: %s. Walked with a swagger.
%s held at once. Considered buying Ironforge.
The summit of wealth: %s. It was lovely up there.
Once sat on %s like a small dragon.
%s, all in one purse. Seams were tested.
Most ever owned: %s. Never emotionally recovered.
Had %s. The auction house could smell it.
Top balance: %s. Ask to see the ghost of it.]])

More("bestPay", [[
Best single payday: %s. Screamed a little.
%s from one sale. Felt like a criminal.
The big one: %s. Told the flight master.
%s in one transaction. Hands were shaking.
Jackpot of %s. Bought nothing sensible.
%s at once. Someone misread a price.
Finest hour: %s landing in the bag.
%s in one go. Retired for almost an hour.]])

More("rares", [[
%s blue{s}. The wardrobe is getting uppity.
%s blue{s}. Equipped instantly, stats ignored.
%s blue{s}. Cried over half of them.
%s blue{s}. The disenchanter is rubbing their hands.
%s blue{s}. Mother would be impressed.
%s blue{s}. Shinier than the average peasant.
%s blue{s} acquired by standing nearby.
%s blue{s}. None of them match.]])

More("epics", [[
%s epic{s}. Walks slower so people can look.
%s purple{s}. Charges for viewings.
%s epic{s}. Humility has left the building.
%s purple{s}. Sleeps in the armour.
%s epic{s}. Lowbies faint in the street.
%s purple{s}. Has started using a fancy voice.
%s epic{s}. Deserved, says only one person.
%s purple{s}. The grey trousers remain.]])

More("quests", [[
%s quest{s}. Would rob a grave for a belt.
%s quest{s}. Delivered soup across a war zone.
%s quest{s}. The exclamation mark is a siren song.
%s quest{s}. Never wondered why they need so many tusks.
%s quest{s}. Town hero, unpaid intern.
%s quest{s}. Skipped every word of the story.
%s quest{s}. Has escorted the slowest people alive.
%s quest{s}. Somebody has to fetch the pies.]])

More("fish", [[
%s catch{es}. Stares at water for fun.
%s catch{es}. Tells each fish it was special.
%s catch{es}. The wrists are legendary.
%s catch{es}. Dinner for the whole raid.
%s catch{es}. Splash, click, repeat, forever.
%s catch{es}. Has a preferred pond.
%s catch{es}. Swears there was a bigger one.
%s catch{es}. Cats follow everywhere.]])

More("levels", [[
%s level{s}. Older, not wiser.
%s level{s}. Each one earned a single new button, or nothing.
%s level{s}. The trainer took all the money.
%s level{s}. Now dies to bigger things.
%s level{s}. Still wearing the same hat.
%s level{s} climbed. The view is mostly boars.
%s ding{s}. Nobody in guild noticed.
%s level{s}. Practically a grown up.]])

More("played", [[
%s played. Posture has left the chat.
%s played. The family has a photo to remember by.
%s played. Eyes are now square.
%s played. That could have been a marriage.
%s of adventure, all from one chair.
%s played. The dishes have formed a civilisation.
%s played. Blinks occasionally.
%s played. Worth every second, probably.]])

More("perfect", [[
100s rolled: %s. Charm is bought somewhere.
Lucky hundreds: %s. Rub this hero for good fortune.
Perfect rolls: %s. Calls it skill.
%s hundred{s}. Every one on something useless.
Top rolls: %s. The dice are clearly smitten.
100s: %s. Mathematicians are upset.
Count of maximum rolls: %s. Insufferable now.
%s perfect roll{s}. The loot gods blush.]])

More("falls", [[
%s fall{s}. Heights: one. Hero: nil.
%s fall{s}. The scenic route, straight down.
%s fall{s}. Feather fall was in the bag.
%s fall{s}. Screamed the whole way.
%s fall{s}. Ankles are a distant memory.
%s fall{s}. Elevators remain undefeated.
%s splat{s}. Artistic, at least.
%s fall{s}. Said 'watch this' first.]])

More("ones", [[
%s roll{s} of 1. Break a mirror, did we?
%s roll{s} of 1. Statistically a gift.
%s roll{s} of 1. The group cheers every time.
%s roll{s} of 1. Lowest of the low.
%s roll{s} of 1. Stop rolling. Just stop.
%s wooden spoon{s}, one for each 1.
%s roll{s} of 1. A generous loser.
%s roll{s} of 1. Even the grey did not want this hero.]])

More("drowned", [[
%s drowning{s}. Came for the clam, stayed forever.
%s drowning{s}. Looked up too late.
%s drowning{s}. The quest item was RIGHT there.
%s drowning{s}. Water breathing is for the prepared.
%s drowning{s}. Bubbles of regret.
%s drowning{s}. Sank like a plate wearer.
%s drowning{s}. Should never own a boat.
%s drowning{s}. Murlocs laughed. They always do.]])

More("deathZone", [[
%s has seen this corpse more than anyone.
Retirement plan: keep dying in %s.
%s. Nice views from the floor.
The curse of %s is very real and very personal.
%s wins again. %s always wins.
Should be banned from %s for personal safety.
%s locals just step over now.
Most popular deathbed: %s.]])

More("afk", [[
%s AFK. Doorbell, supposedly.
%s gone. Left the character facing a wall.
%s AFK. Snoring was detected.
%s away. The logout timer gave up.
%s AFK. Returned dead.
%s idle. Became a local landmark.
%s AFK. 'One sec,' they lied.
%s away. Pizza does not collect itself.]])

More("deadTime", [[
%s spent dead. Put it on the resume.
%s as a ghost. Knows all the best shortcuts.
%s transparent. Very slimming.
%s deceased. Caught up on emails.
%s dead. Longer than the average boss fight.
%s as a spirit. Walked through several goblins.
%s of being late, permanently.
%s in the afterlife. Two stars, too blue.]])

More("repairs", [[
%s in repairs. Armour is now entirely invoice.
%s on repairs. The smith waves from a new house.
%s to the smithy. Blocking was optional.
%s repairs. Chest piece has trust issues.
%s paid to the anvil. It was not the anvil's fault.
%s in repairs. Falls are expensive too.
%s mending gear broken in exactly the same way.
%s repairs. One more wipe and it is underwear.]])

More("duelsWon", [[
%s duel{s} won. Taunted tastefully afterwards.
%s duel{s} won. Songs are being written, by the winner.
%s duel{s} won. Picked every fight carefully.
%s duel{s} won. The gates of Stormwind tremble.
%s duel{s} won. Flawless, if anyone asks.
%s duel{s} won. Some even by skill.
%s win{s}. Rematches are declined.
%s duel{s} won. Still spams the flag.]])

More("duelsLost", [[
%s duel{s} lost. The mouse slipped.
%s duel{s} lost. Wrong talents, wrong gear, wrong hero.
%s duel{s} lost. A learning experience, unlearned.
%s duel{s} lost. Ran out of range of dignity.
%s duel{s} lost. 'Best of three?'
%s duel{s} lost. Was being nice.
%s duel{s} lost. The crowd left early.
%s duel{s} lost. Blames the class design.]])

More("groups", [[
%s group{s}. Never once read the chat.
%s group{s}. Has been kicked with style.
%s group{s}. Brought nothing to the potluck.
%s group{s}. 'Sorry, was eating.'
%s group{s}. Collects strangers.
%s group{s}. Friendship pending on all of them.
%s group{s}. The one who says 'pull more'.
%s group{s}. Left without a word, like a legend.]])

More("dungeons", [[
%s dungeon{s}. Opened the chest during the fight.
%s dungeon{s}. Got lost at the entrance.
%s dungeon{s}. The stealth pull was not stealthy.
%s dungeon{s}. Collected mostly bruises.
%s dungeon{s}. Always one pat short of safe.
%s dungeon{s}. Ran back further than ran in.
%s dungeon{s}. Every boss was 'easy', after.
%s dungeon{s}. Somebody had to aggro the whole room.]])

More("raised", [[
%s resurrection{s}. Cats are jealous.
%s rez{es}. Accepts before the cast finishes.
Back from the dead %s time{s}, grumbling.
%s revival{s}. Priests keep a tab.
%s rez{es}. Got up, died, repeat.
%s resurrection{s}. Smells faintly of holy light.
Returned %s time{s}. Like a bad copper.
%s rez{es}. No notes, no thanks.]])

More("summoned", [[
%s summon{s}. Waits in town looking busy.
%s summon{s}. Appears, takes credit.
%s summon{s}. Has a warlock on retainer.
%s summon{s}. Declined none, helped with none.
%s summon{s}. Soul shards were harmed.
%s summon{s}. Portal to portal princess, any gender.
%s summon{s}. 'Summ pls' is the family motto.
%s summon{s}. Never seen a road.]])

More("lols", [[
%s lol{s}. A one person laugh track.
%s lol{s}. Nothing was that funny.
%s lol{s}. Used instead of a full stop.
%s lol{s}. Cracks up at wipes.
%s lol{s}. Please do not tickle.
%s lol{s}. Silent ones, mainly.
%s lol{s}. Comedians love this customer.
%s lol{s}. Even at funerals. Especially at funerals.]])

More("emotes", [[
%s emote{s}. Communicates entirely in gestures.
%s emote{s}. Has spat at a camel. Allegedly.
%s emote{s}. Cheers for strangers.
%s emote{s}. Acting classes are paying off.
%s emote{s}. The chat log reads like a soap opera.
%s emote{s}. Kneels far too readily.
%s emote{s}. Roars at sheep.
%s emote{s}. Please, use your words.]])

More("dances", [[
%s dance{s}. Gravity is the only partner.
%s dance{s}. Performed on a boss, deceased.
%s dance{s}. Never invited, always attends.
%s dance{s}. Mailbox roofs will never recover.
%s dance{s}. Moves unchanged since day one.
%s dance{s}. Flight master looked away.
%s dance{s}. Sweating profusely.
%s dance{s}. No music was playing.]])

More("meals", [[
%s meal{s}. Stood up only to regret it.
%s meal{s}. Dines on the battlefield.
%s meal{s}. Crumbs in the chainmail.
%s meal{s}. A bottomless pit with a name.
%s meal{s}. Shares none.
%s meal{s}. Has eaten a lot of spider.
%s picnic{s}, mostly beside dead things.
%s meal{s}. Food coma between pulls.]])

More("drinks", [[
%s drink{s}. A very thirsty hero.
%s drink{s}. The barkeep calls it 'your highness'.
%s drink{s}. Sips loudly and at length.
%s drink{s}. Never enough, never early.
%s drink{s}. Bathroom breaks explained.
%s drink{s}. Water sommelier.
%s drink{s}. Sat down mid ambush.
%s drink{s}. The cup runneth over, repeatedly.]])

More("potions", [[
%s potion{s}. A walking apothecary.
%s potion{s}. Rattles when jumping.
%s potion{s}. Side effects include bragging.
%s potion{s}. Burps glitter.
%s potion{s}. The liver has requested transfer.
%s potion{s}. Panic button of champions.
%s potion{s}. Nobody checked the expiry date.
%s potion{s}. Red ones are a food group.]])

More("bandages", [[
%s bandage{s}. Walking laundry pile.
%s bandage{s}. Plays doctor without a licence.
%s bandage{s}. Plasters over every problem.
%s bandage{s}. Tied a lovely bow each time.
%s bandage{s}. Some went on the right limb.
%s bandage{s}. Too proud to ask for a heal.
%s bandage{s}. Runecloth has never been so busy.
%s bandage{s}. Kissed it better too.]])

More("resting", [[
%s resting. Rested XP by the barrel.
%s in town. Counting pigeons.
%s lounging. Has grown roots by the mailbox.
%s of rest. Professional napper.
%s in inns. Never once paid for a room.
%s of loitering with intent to loiter.
%s rested. Still yawning.
%s by the fire, telling fibs.]])

More("spell", [[
Love letters have been written to %s.
The only button with no paint left: %s.
%s, or as it is known here, The Plan.
Without %s there would be nothing.
Dreams about pressing %s.
Ask anything. The answer is %s.
Has pressed %s in a queue, by habit.
%s. Again. Obviously.]])

More("longFlight", [[
%s in the air at once. Aged a year.
Record haul: %s. Named the gryphon.
%s straight. Ran out of things to think about.
One ride took %s. Missed two birthdays.
%s of nonstop bird. Walking was strange after.
Survived a %s flight. Kiss the ground.
%s on one ticket. Value for money.
A flight lasting %s. Nobody waved.]])

More("zone", [[
%s. Born there, emotionally.
Has a timeshare in %s.
%s has put up a statue. It is just standing there.
Ask about %s. Actually, please do not.
Tourists in %s take pictures of this regular.
%s forever. Change is frightening.
Knows which boar in %s has a limp.
%s: population one very stubborn hero.]])

More("herbs", [[
%s herb{s}. Smells like a granny's drawer.
%s herb{s}. Sneezes pollen.
%s herb{s}. Bouquet available on request.
%s herb{s}. Gathered while being attacked.
%s herb{s}. Rides past nothing green.
%s plant{s} relocated to a bag.
%s herb{s}. The alchemist is in love.
%s herb{s}. Dirt is part of the look.]])

More("ore", [[
%s vein{s}. Swings like it owes rent.
%s vein{s}. Hears rocks calling.
%s vein{s}. Competes with strangers, silently.
%s vein{s}. Spine of a question mark.
%s vein{s}. The minimap is all yellow dots.
%s rock{s} reduced to smaller rocks.
%s vein{s}. Died for copper at least once.
%s vein{s}. Rich in pebbles.]])

More("skins", [[
%s hide{s}. The tanner blushes.
%s hide{s}. No beast leaves dressed.
%s hide{s}. Knife work of a pro, smell of a bog.
%s hide{s}. Wears most of them.
%s hide{s}. Raptors send hate mail.
%s hide{s}. Stoops over every corpse.
%s hide{s}. Ask before borrowing the knife.
%s hide{s}. A fur coat empire.]])

More("crafted", [[
%s item{s}. Signed every one, unprompted.
%s thing{s}. Quality control was on holiday.
%s item{s}. Gifts that keep being returned.
%s craft{s}. The hammer is exhausted.
%s item{s}. Sold to the desperate.
%s thing{s}. Some explode only slightly.
%s craft{s}. Skill points squeezed from every one.
%s item{s}. Enough belts for a continent.]])

More("cooked", [[
%s snack{s}. The fire brigade knows the name.
%s dish{es}. Michelin has stayed away.
%s snack{s}. Crispy on the outside, and inside, and through.
%s dish{es}. Ingredients best left unnamed.
%s snack{s}. Buff included, flavour extra.
%s dish{es}. Cooked on a fire in the bank.
%s snack{s}. Guests were very polite.
%s dish{es}. Salt has never been seen.]])

More("rollsWon", [[
%s roll{s} won. The group chat has notes.
%s roll{s} won. 'It is for my off spec.'
%s roll{s} won. Undeserved, unbothered.
%s roll{s} won. Accused of bribing the dice.
%s roll{s} won. Danced on the loser's feelings.
%s roll{s} won. Need was a strong word.
%s roll{s} won. Never to group with them again.
%s roll{s} won. Kept it in the bank forever.]])

More("greys", [[
%s grey{s}. Nothing left behind, ever.
%s grey{s}. Would loot a sock.
%s grey{s} dragged across two continents.
%s grey{s}. A connoisseur of rubbish.
%s grey{s}. The vendor sighs on sight.
%s piece{s} of junk, each one precious.
%s grey{s}. Cleared the bags, filled them again.
%s grey{s}. Murloc eyes, anyone?]])

More("greyGold", [[
%s from junk. Built an empire on lint.
%s from garbage. Still washing the hands.
%s off grey loot. Laugh now.
%s earned from things with flies on.
%s from rubbish. The dragons are jealous.
%s made selling worn out teeth.
%s from scraps. Waste not.
%s from junk. Tell the family it is trading.]])

More("questMoney", [[
%s from quests. Heroism does not pay rent.
%s for saving several villages. Cheap.
%s in quest coin. Got a thank you once.
%s from quest givers who stand still all day.
%s earned avenging other people's relatives.
%s in quest pay. Danger money not included.
%s for collecting things that were right there.
%s from quests. Saving for a mount, forever.]])

More("vendorMoney", [[
%s from vendors. Buyback regrets were many.
%s from shopkeepers who do not wash the stock.
%s over the counter, no questions asked.
%s from vendors. Accidentally sold the trousers.
%s in trade. A natural salesperson of rubbish.
%s from merchants. They fold under no pressure.
%s from vendors who have never left that spot.
%s earned by clicking very fast on bags.]])

More("mailMoney", [[
%s by mail. It was from an alt. It is always an alt.
%s delivered. No return address.
%s in the post. Suspicious, delicious.
%s by mail. Fans are so generous.
%s received. Checks the box hourly.
%s from the mail. Allowance day.
%s posted. The sender wants nothing, yet.
%s by mail. Prince of somewhere, probably.]])

for _, line in ipairs({
    "Sit down, this may take a while. %s:",
    "The bards refused, so here is %s in person:",
    "Silence in the back! %s is speaking:",
    "Freshly inflated figures from %s:",
    "Your attention, you beautiful peasants. %s:",
    "By royal decree, which was self issued, %s:",
    "Warning: ego incoming. %s:",
    "Once again, against all advice, %s:",
}) do J.openers[#J.openers + 1] = line end
for _, line in ipairs({
    "Weep freely.", "Try to keep up.", "Tell your children.", "No, you may not see proof.",
    "Thank you, you have been a captive audience.", "Bow quietly.", "That is all. Sadly.", "Somebody clap.",
}) do J.closers[#J.closers + 1] = line end
