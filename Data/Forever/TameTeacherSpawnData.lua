local ADDON_NAME, ns = ...
-- Forever data: only loads on the WoW: Forever client (see Core/Client.lua).
if not ns.IS_FOREVER then return end

--------------------------------------------------------------------------
-- Spawn data for tameable "teacher" pets - the creatures listed under an
-- ability's rank in the Abilities Index as "Tame one of:" - that are NOT
-- already covered by RareSpawnData.lua's rare-pet list, but still have a
-- single, findable spawn point rather than roaming an entire zone.
--
-- A `points` list of more than one entry is deliberately a handful of
-- general "cluster" areas the species is known to appear in (e.g. Lady
-- Sathrah's two lakeside banks, Den Mother's cave mouth plus the path up
-- to it) - one pin per documented area, not one pin per individual
-- sighting. The game's own tame-teacher tracking (SetAbilitiesMode's
-- "tamedetail" page) always shows every cluster pin a creature has at
-- once, uncapped by Multi-Tracking - see TAME_MAX_OVERLAY_POINTS in
-- PetSmart.lua, sized at 12 specifically so a species with that many
-- distinct documented areas could still show every one.
--
-- Most of PetopiaTameData.lua's ~320 distinct teacher names are ordinary
-- leveled world mobs (e.g. "Crag Boar", "Ridge Stalker", "Scorpashi
-- Venomlash") that spawn with even density across their ENTIRE zone,
-- rather than at a handful of discrete camps - confirmed by checking both
-- classic Wowhead's own per-NPC comment threads and hunter-pet-taming
-- guides (warcrafttavern.com's per-pet pages) for several of them, none
-- of which describe sub-areas to cluster. Inventing 2-3 arbitrary pins
-- scattered across the zone for those would misrepresent an even-density
-- spread as a clustered one, so they're deliberately left out of this
-- file rather than given invented points - there's genuinely no "cluster"
-- shape to capture for a mob that's simply everywhere. The entries below
-- are the ones that stood out from that pattern: individually-named,
-- singular creatures (often unique quest or hunter-pet targets) that
-- classic Wowhead's own player comments and/or warcraft.wiki.gg
-- consistently place at one or a few specific camps, caves, or hilltops.
--
-- Coordinates: fetched 2026-10-06 from wowhead.com/classic NPC pages
-- (specifically their user-comment coordinate call-outs, since Wowhead's
-- own interactive spawn map doesn't render through this tool - the same
-- limitation RareSpawnData.lua's header notes). A trailing "-- approximate"
-- comment means the comments didn't agree on one exact point and this is
-- a best-effort center of the cluster - worth a quick in-game check. A
-- `nil` x/y (points left empty) means even the general landmark wasn't
-- precise enough to place a pin at all; those still get a real zone and
-- flavor text, just no Track button.
--
-- wowhead.com/forever was re-checked specifically for this pass (including
-- Zephras Isle's own fauna, e.g. Vuldren/Ursera/Galestrider) and still has
-- no indexed per-creature NPC pages for ordinary world mobs at all
-- (Forever is too new/niche for generic-NPC pages to exist yet), and
-- wow-petopia.com/classic's per-family browse pages don't carry exact
-- coordinates either - so classic Wowhead's own comment threads were the
-- only source that actually panned out for this pass.
--------------------------------------------------------------------------

-- `radius` is this entry's spawn-area overlay size, in the same 0-100
-- zone-percentage units as x/y - how big a soft highlighted circle gets
-- drawn on the world map, centered on each of its points, with the pin
-- placed in the middle of it (see TAME_AREA_DEFAULT_RADIUS in
-- PetSmart.lua for the fallback used when an entry omits this). It's a
-- rough stand-in for "roughly this big an area", sized from how tightly
-- or loosely the sourced comments agreed on a spot - not a traced
-- boundary (no source here gives one), so treat it the same as any other
-- "-- approximate" value in this file.
local raw = {
    { name = "Mangeclaw", zone = "Dun Morogh", fromAreas = true,
      description = "A unique bear denned in the tunnel near North Gate Outpost, reached by heading east from Ironforge past Steelgrill's Depot." },

    { name = "Ol' Sooty", zone = "Loch Modan", fromAreas = true,
      description = "A black bear that dens in a cave in the hills south of Thelsamar, though he wanders the path and valley around it too." },

    { name = "Sarkoth", zone = "Durotar", fromAreas = true,
      description = "A scorpid that spawns on the hill just north and west of The Den, above the orc starting burrow." },

    { name = "Sin'Dall", zone = "Stranglethorn Vale", fromAreas = true,
      description = "A panther that patrols the top of a hill near the Tkashi Ruins, southwest of Nesingwary's Expedition." },

    { name = "King Bangalash", zone = "Stranglethorn Vale", fromAreas = true,
      description = "A panther found on a hill along the western coast, near the arena grounds north of Grom'Gol Base Camp." },

    { name = "Washte Pawne", zone = "The Barrens", fromAreas = true,
      description = "A wind serpent found south of Camp Taurajo, near the quilboar territory around Blackthorn Ridge." },

    { name = "Den Mother", zone = "Darkshore", fromAreas = true,
      description = "A bear denned in a hidden mountain cave due east of Bashal'Aran, up a hidden path north from Auberdine." },

    { name = "Lady Sathrah", zone = "Teldrassil", fromAreas = true,
      description = "A spider found at the falls atop Wellspring River, on either side of Wellspring Lake - she doesn't patrol between the two." },

    { name = "Githyiss the Vile", zone = "Teldrassil", fromAreas = true,
      description = "Guards the Webwood Egg inside Shadowthread Cave, home to Teldrassil's webwood spiders." },

    { name = "Vulgara the Insatiable", zone = "Zephras Isle", fromAreas = true,
      description = "A wolf found on Zephras Isle, at the spot marked on the map." },

    -- Lonely Lantern spot from wow-petopia.com/forever, plus the Felblood
    -- Scar pools where the figurine is found (wowhead.com/forever news,
    -- 2026-11-19).
    { name = "Ta'shkal", zone = "Mount Hyjal", fromAreas = true,
      description = "An escaped experiment that shares its look with the Corrupted Cat. First get a Corrupted Cat Figurine by clicking the bone piles around the fel pools in the Felblood Scar, around 47, 75 (it can turn up in several spots there). Then click the glowing Lonely Lantern at about 26.8, 63.7 to summon Ta'shkal and tame it. Along with Broken Tooth, it's one of only two cats with Faster Attack VII." },

    -- wow-petopia.com/forever notes and wowhead.com/forever spawn maps (2026-11-22).
    { name = "Ghostfang Alpha", zone = "Mount Hyjal", fromAreas = true,
      description = "Found at one spot in the north-west of the zone, west of the Cradle of Tranquility and north of Mourning's Rest, around 26, 42." },
    { name = "Old Rusthowl", zone = "Mount Hyjal", fromAreas = true,
      description = "Found in an alcove above (north-east of) the Felblood Scar. To reach it, jump down from the Shrine of Aviana area above with some kind of slow fall." },
    { name = "Methuselah Crab", zone = "Swamp of Sorrows", fromAreas = true,
      description = "Found along the south-eastern shore of the Swamp of Sorrows. It's a higher level than most creatures in the zone." },
    { name = "Slavering Hound", zone = "Alcaz Prison", dungeon = true,
      description = "Found in the south-eastern part of Alcaz Prison." },
    { name = "Famished Blackworg", zone = "Searing Gorge", fromAreas = true,
      description = "Found roughly north of the eastern end of the Cauldron, and south of the middle of the Cauldron." },

    -- wow-petopia.com/forever notes (2026-12-01).
    { name = "Plaguewing Vulture", zone = "Western Plaguelands", fromAreas = true,
      description = "Found around the edge of Darrowmere Lake and to the south of Andorhal." },
    { name = "Tainted Hyjal Bear", zone = "Mount Hyjal", fromAreas = true,
      description = "Found near the fel pools in the south of the zone: in the south of the Felblood Scar (around 42, 85 to 46, 89) and in the Tainted Foothills (around 67, 76 to 73, 79)." },

    -- wow-petopia.com/forever notes (2026-11-29).
    { name = "Head Scratcher", zone = "Mount Hyjal", fromAreas = true,
      description = "Only appears when summoned during the quest Head Scratcher in Mount Hyjal." },
    { name = "Nightsaber Guardian", zone = "Mount Hyjal", fromAreas = true,
      description = "Found stealthed around the Summit of Eternity." },
    { name = "Snickerfang Matriarch", zone = "Blasted Lands", fromAreas = true,
      description = "Much higher level than the other creatures around it." },

    -- wow-petopia.com/forever notes (2026-11-26).
    { name = "Gharrik", zone = "Badlands", fromAreas = true,
      description = "Summoned during a quest chain. It starts when a Primitive Drawing drops from one of the Badlands ogres, which begins Terror of the Desert Skies and sends you to Hemet Nesingwary in Stranglethorn Vale. His follow-up quest of the same name sends you back to the Badlands to summon Gharrik at a Large Nest north-east of Camp Cagg, around 22, 67. Taming her still completes the quest. If you can't get the quest, another player on it can summon her for you." },
    { name = "Venomhide Ravasaur", zone = "Un'Goro Crater", fromAreas = true,
      description = "Found in the east of Un'Goro Crater. It currently loses Savage Rend once dismissed, because its level is too low to keep it, but you can learn the ability from it before then." },
    { name = "Gargantuan Plaguebat", zone = "Eastern Plaguelands", fromAreas = true,
      description = "Found in the west of the zone, north and south of the road to the Western Plaguelands." },
    { name = "Mirrorscale", zone = "Feralas", fromAreas = true,
      description = "Found around the bridge at about 49, 46 on the Forgotten Coast." },

    -- Riverglades (wow-petopia.com/forever and wowhead.com/forever, 2026-11-19).
    { name = "Krek the Noxious", zone = "Riverglades", fromAreas = true,
      description = "An elite turtle found along a stretch of river in the north of the zone, around the base of a waterfall near 59, 30. He keeps his green poison cloud after being tamed." },
    { name = "Hungry Crocolisk", zone = "Riverglades", fromAreas = true,
      description = "Only appears when summoned during the quest Helping Hands." },

    -- Spread across wide areas: the highlighted zones (and pin spots) come from
    -- Data/TameTeacherAreaData.lua, traced around wowhead.com/classic's pin cloud.
    { name = "Prairie Wolf", zone = "Mulgore", fromAreas = true,
      description = "A common grey wolf that prowls the plains south and west of Camp Narache, around the lake and out toward Red Cloud Mesa - a single wide hunting ground, not a single camp." },

    { name = "Black Ravager", zone = "Duskwood", fromAreas = true,
      description = "Found in several wide hunting grounds across Duskwood - see the highlighted zones on the map." },

    { name = "Black Ravager Mastiff", zone = "Duskwood", fromAreas = true,
      description = "Found in several wide hunting grounds across Duskwood - see the highlighted zones on the map." },

    { name = "Bloodsnout Worg", zone = "Silverpine Forest", fromAreas = true,
      description = "Found in several wide hunting grounds across Silverpine Forest - see the highlighted zones on the map." },

    { name = "Coyote", zone = "Westfall", fromAreas = true,
      description = "Found in several wide hunting grounds across Westfall - see the highlighted zones on the map." },

    { name = "Coyote Packleader", zone = "Westfall", fromAreas = true,
      description = "Found in several wide hunting grounds across Westfall - see the highlighted zones on the map." },

    { name = "Crag Coyote", zone = "Badlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Badlands - see the highlighted zones on the map." },

    { name = "Darkfang Creeper", zone = "Dustwallow Marsh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dustwallow Marsh - see the highlighted zones on the map." },

    { name = "Darkfang Lurker", zone = "Dustwallow Marsh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dustwallow Marsh - see the highlighted zones on the map." },

    { name = "Darkfang Spider", zone = "Dustwallow Marsh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dustwallow Marsh - see the highlighted zones on the map." },

    { name = "Deadmire", zone = "Dustwallow Marsh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dustwallow Marsh - see the highlighted zones on the map." },

    { name = "Dreadmaw Crocolisk", zone = "Durotar", fromAreas = true,
      description = "Found in several wide hunting grounds across Durotar - see the highlighted zones on the map." },

    { name = "Drywallow Crocolisk", zone = "Dustwallow Marsh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dustwallow Marsh - see the highlighted zones on the map." },

    { name = "Drywallow Daggermaw", zone = "Dustwallow Marsh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dustwallow Marsh - see the highlighted zones on the map." },

    { name = "Elder Moss Creeper", zone = "Hillsbrad Foothills", fromAreas = true,
      description = "Found in several wide hunting grounds across Hillsbrad Foothills - see the highlighted zones on the map." },

    { name = "Felpaw Ravager", zone = "Felwood", fromAreas = true,
      description = "Found in several wide hunting grounds across Felwood - see the highlighted zones on the map." },

    { name = "Felpaw Wolf", zone = "Felwood", fromAreas = true,
      description = "Found in several wide hunting grounds across Felwood - see the highlighted zones on the map." },

    { name = "Forest Lurker", zone = "Loch Modan", fromAreas = true,
      description = "Found in several wide hunting grounds across Loch Modan - see the highlighted zones on the map." },

    { name = "Forest Moss Creeper", zone = "Hillsbrad Foothills", fromAreas = true,
      description = "Found in several wide hunting grounds across Hillsbrad Foothills - see the highlighted zones on the map." },

    { name = "Forest Spider", zone = "Elwynn Forest", fromAreas = true,
      description = "Found in several wide hunting grounds across Elwynn Forest - see the highlighted zones on the map." },

    { name = "Ghostpaw Alpha", zone = "Ashenvale", fromAreas = true,
      description = "Found in several wide hunting grounds across Ashenvale - see the highlighted zones on the map." },

    { name = "Ghostpaw Runner", zone = "Ashenvale", fromAreas = true,
      description = "Found in several wide hunting grounds across Ashenvale - see the highlighted zones on the map." },

    { name = "Giant Moss Creeper", zone = "Hillsbrad Foothills", fromAreas = true,
      description = "Found in several wide hunting grounds across Hillsbrad Foothills - see the highlighted zones on the map." },

    { name = "Giant Webwood Spider", zone = "Teldrassil", fromAreas = true,
      description = "Found in several wide hunting grounds across Teldrassil - see the highlighted zones on the map." },

    { name = "Giant Wetlands Crocolisk", zone = "Wetlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Wetlands - see the highlighted zones on the map." },

    { name = "Gray Forest Wolf", zone = "Elwynn Forest", fromAreas = true,
      description = "Found in several wide hunting grounds across Elwynn Forest - see the highlighted zones on the map." },

    { name = "Greater Tarantula", zone = "Redridge Mountains", fromAreas = true,
      description = "Found in several wide hunting grounds across Redridge Mountains - see the highlighted zones on the map." },

    { name = "Green Recluse", zone = "Duskwood", fromAreas = true,
      description = "Found in several wide hunting grounds across Duskwood - see the highlighted zones on the map." },

    { name = "Juvenile Vuldren", zone = "Zephras Isle", fromAreas = true,
      description = "Found in several wide hunting grounds across Zephras Isle - see the highlighted zones on the map." },

    { name = "Large Loch Crocolisk", zone = "Loch Modan", fromAreas = true,
      description = "Found in several wide hunting grounds across Loch Modan - see the highlighted zones on the map." },

    { name = "Leech Widow", zone = "Wetlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Wetlands - see the highlighted zones on the map." },

    { name = "Loch Crocolisk", zone = "Loch Modan", fromAreas = true,
      description = "Found in several wide hunting grounds across Loch Modan - see the highlighted zones on the map." },

    { name = "Longtooth Runner", zone = "Feralas", fromAreas = true,
      description = "Found in several wide hunting grounds across Feralas - see the highlighted zones on the map." },

    { name = "Mottled Drywallow Crocolisk", zone = "Dustwallow Marsh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dustwallow Marsh - see the highlighted zones on the map." },

    { name = "Mudrock Tortoise", zone = "Dustwallow Marsh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dustwallow Marsh - see the highlighted zones on the map." },

    { name = "Night Web Matriarch", zone = "Tirisfal Glades", fromAreas = true,
      description = "Found in several wide hunting grounds across Tirisfal Glades - see the highlighted zones on the map." },

    { name = "Night Web Spider", zone = "Tirisfal Glades", fromAreas = true,
      description = "Found in several wide hunting grounds across Tirisfal Glades - see the highlighted zones on the map." },

    { name = "Oasis Snapjaw", zone = "The Barrens", fromAreas = true,
      description = "Found in several wide hunting grounds across The Barrens - see the highlighted zones on the map." },

    { name = "Prairie Stalker", zone = "Mulgore", fromAreas = true,
      description = "Found in several wide hunting grounds across Mulgore - see the highlighted zones on the map." },

    { name = "Prairie Wolf Alpha", zone = "Mulgore", fromAreas = true,
      description = "Found in several wide hunting grounds across Mulgore - see the highlighted zones on the map." },

    { name = "Ragged Scavenger", zone = "Tirisfal Glades", fromAreas = true,
      description = "Found in several wide hunting grounds across Tirisfal Glades - see the highlighted zones on the map." },

    { name = "Saltwater Snapjaw", zone = "The Hinterlands", fromAreas = true,
      description = "Found in several wide hunting grounds across The Hinterlands - see the highlighted zones on the map." },

    { name = "Snapjaw", zone = "Hillsbrad Foothills", fromAreas = true,
      description = "Found in several wide hunting grounds across Hillsbrad Foothills - see the highlighted zones on the map." },

    { name = "Snow Tracker Wolf", zone = "Dun Morogh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dun Morogh - see the highlighted zones on the map." },

    { name = "Sparkleshell Snapper", zone = "Thousand Needles", fromAreas = true,
      description = "Found in several wide hunting grounds across Thousand Needles - see the highlighted zones on the map." },

    { name = "Starving Winter Wolf", zone = "Dun Morogh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dun Morogh - see the highlighted zones on the map." },

    { name = "Tarantula", zone = "Redridge Mountains", fromAreas = true,
      description = "Found in several wide hunting grounds across Redridge Mountains - see the highlighted zones on the map." },

    { name = "Vicious Night Web Spider", zone = "Tirisfal Glades", fromAreas = true,
      description = "Found in several wide hunting grounds across Tirisfal Glades - see the highlighted zones on the map." },

    { name = "Vilebranch Raiding Wolf", zone = "The Hinterlands", fromAreas = true,
      description = "Found in several wide hunting grounds across The Hinterlands - see the highlighted zones on the map." },

    { name = "Vuldren", zone = "Zephras Isle", fromAreas = true,
      description = "Found in several wide hunting grounds across Zephras Isle - see the highlighted zones on the map." },

    { name = "Webwood Silkspinner", zone = "Teldrassil", fromAreas = true,
      description = "Found in several wide hunting grounds across Teldrassil - see the highlighted zones on the map." },

    { name = "Webwood Venomfang", zone = "Teldrassil", fromAreas = true,
      description = "Found in several wide hunting grounds across Teldrassil - see the highlighted zones on the map." },

    { name = "Wildthorn Lurker", zone = "Ashenvale", fromAreas = true,
      description = "Found in several wide hunting grounds across Ashenvale - see the highlighted zones on the map." },

    { name = "Winter Wolf", zone = "Dun Morogh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dun Morogh - see the highlighted zones on the map." },

    { name = "Wood Lurker", zone = "Loch Modan", fromAreas = true,
      description = "Found in several wide hunting grounds across Loch Modan - see the highlighted zones on the map." },

    { name = "Worg", zone = "Silverpine Forest", fromAreas = true,
      description = "Found in several wide hunting grounds across Silverpine Forest - see the highlighted zones on the map." },

    { name = "Deathstrike Tarantula", zone = "Swamp of Sorrows", fromAreas = true,
      description = "Found in several wide hunting grounds across Swamp of Sorrows - see the highlighted zones on the map." },

    { name = "Deepmoss Creeper", zone = "Stonetalon Mountains", fromAreas = true,
      description = "Found in several wide hunting grounds across Stonetalon Mountains - see the highlighted zones on the map." },

    { name = "Deepmoss Webspinner", zone = "Stonetalon Mountains", fromAreas = true,
      description = "Found in several wide hunting grounds across Stonetalon Mountains - see the highlighted zones on the map." },

    { name = "Diseased Wolf", zone = "Western Plaguelands", fromAreas = true,
      description = "Found in several wide hunting grounds across Western Plaguelands - see the highlighted zones on the map." },

    { name = "Giant Plains Creeper", zone = "Arathi Highlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Arathi Highlands - see the highlighted zones on the map." },

    { name = "Plague Lurker", zone = "Western Plaguelands", fromAreas = true,
      description = "Found in several wide hunting grounds across Western Plaguelands - see the highlighted zones on the map." },

    { name = "Plains Creeper", zone = "Arathi Highlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Arathi Highlands - see the highlighted zones on the map." },

    { name = "Sawtooth Snapper", zone = "Swamp of Sorrows", fromAreas = true,
      description = "Found in several wide hunting grounds across Swamp of Sorrows - see the highlighted zones on the map." },

    { name = "Timberweb Recluse", zone = "Azshara", fromAreas = true,
      description = "Found in several wide hunting grounds across Azshara - see the highlighted zones on the map." },

    { name = "Young Thistle Boar", zone = "Teldrassil", fromAreas = true,
      description = "Found in several wide hunting grounds across Teldrassil - see the highlighted zones on the map." },

    { name = "Battleboar", zone = "Mulgore", fromAreas = true,
      description = "Found in several wide hunting grounds across Mulgore - see the highlighted zones on the map." },

    { name = "Bristleback Battleboar", zone = "Mulgore", fromAreas = true,
      description = "Found in several wide hunting grounds across Mulgore - see the highlighted zones on the map." },

    { name = "Corrupted Mottled Boar", zone = "Durotar", fromAreas = true,
      description = "Found in several wide hunting grounds across Durotar - see the highlighted zones on the map." },

    { name = "Crag Boar", zone = "Dun Morogh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dun Morogh - see the highlighted zones on the map." },

    { name = "Dire Mottled Boar", zone = "Durotar", fromAreas = true,
      description = "Found in several wide hunting grounds across Durotar - see the highlighted zones on the map." },

    { name = "Elder Crag Boar", zone = "Dun Morogh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dun Morogh - see the highlighted zones on the map." },

    { name = "Elder Mottled Boar", zone = "Durotar", fromAreas = true,
      description = "Found in several wide hunting grounds across Durotar - see the highlighted zones on the map." },

    { name = "Large Crag Boar", zone = "Dun Morogh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dun Morogh - see the highlighted zones on the map." },

    { name = "Longsnout", zone = "Elwynn Forest", fromAreas = true,
      description = "Found in several wide hunting grounds across Elwynn Forest - see the highlighted zones on the map." },

    { name = "Mottled Boar", zone = "Durotar", fromAreas = true,
      description = "Found in several wide hunting grounds across Durotar - see the highlighted zones on the map." },

    { name = "Mountain Boar", zone = "Loch Modan", fromAreas = true,
      description = "Found in several wide hunting grounds across Loch Modan - see the highlighted zones on the map." },

    { name = "Porcine Entourage", zone = "Elwynn Forest", fromAreas = true,
      description = "Found in several wide hunting grounds across Elwynn Forest - see the highlighted zones on the map." },

    { name = "Rockhide Boar", zone = "Elwynn Forest", fromAreas = true,
      description = "Found in several wide hunting grounds across Elwynn Forest - see the highlighted zones on the map." },

    { name = "Scarred Crag Boar", zone = "Dun Morogh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dun Morogh - see the highlighted zones on the map." },

    { name = "Small Crag Boar", zone = "Dun Morogh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dun Morogh - see the highlighted zones on the map." },

    { name = "Stonetusk Boar", zone = "Elwynn Forest", fromAreas = true,
      description = "Found in several wide hunting grounds across Elwynn Forest - see the highlighted zones on the map." },

    { name = "Thistle Boar", zone = "Teldrassil", fromAreas = true,
      description = "Found in several wide hunting grounds across Teldrassil - see the highlighted zones on the map." },

    { name = "Great Goretusk", zone = "Westfall", fromAreas = true,
      description = "Found in several wide hunting grounds across Redridge Mountains - see the highlighted zones on the map." },

    { name = "Young Goretusk", zone = "Westfall", fromAreas = true,
      description = "Found in several wide hunting grounds across Westfall - see the highlighted zones on the map." },

    { name = "Elder Mountain Boar", zone = "Loch Modan", fromAreas = true,
      description = "Found in several wide hunting grounds across Loch Modan - see the highlighted zones on the map." },

    { name = "Goretusk", zone = "Westfall", fromAreas = true,
      description = "Found in several wide hunting grounds across Westfall - see the highlighted zones on the map." },

    { name = "Mangy Mountain Boar", zone = "Loch Modan", fromAreas = true,
      description = "Found in several wide hunting grounds across Loch Modan - see the highlighted zones on the map." },

    { name = "Bellygrub", zone = "Redridge Mountains", fromAreas = true,
      description = "Found in several wide hunting grounds across Redridge Mountains - see the highlighted zones on the map." },

    { name = "Ashmane Boar", zone = "Blasted Lands", fromAreas = true,
      description = "Found in several wide hunting grounds across Blasted Lands - see the highlighted zones on the map." },

    { name = "Plagued Swine", zone = "Eastern Plaguelands", fromAreas = true,
      description = "Found in several wide hunting grounds across Eastern Plaguelands - see the highlighted zones on the map." },

    { name = "Highlands Ursera", zone = "Zephras Isle", fromAreas = true,
      description = "Found in several wide hunting grounds across Zephras Isle - see the highlighted zones on the map." },

    { name = "Ice Claw Bear", zone = "Dun Morogh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dun Morogh - see the highlighted zones on the map." },

    { name = "Pygmy Surf Crawler", zone = "Durotar", fromAreas = true,
      description = "Found in several wide hunting grounds across Durotar - see the highlighted zones on the map." },

    { name = "Scorpid Worker", zone = "Durotar", fromAreas = true,
      description = "Found in several wide hunting grounds across Durotar - see the highlighted zones on the map." },

    { name = "Scrawny Ursera", zone = "Zephras Isle", fromAreas = true,
      description = "Found in several wide hunting grounds across Zephras Isle - see the highlighted zones on the map." },

    { name = "Strigid Owl", zone = "Teldrassil", fromAreas = true,
      description = "Found in several wide hunting grounds across Teldrassil - see the highlighted zones on the map." },

    { name = "Urs'anah", zone = "Zephras Isle", fromAreas = true,
      description = "Found in several wide hunting grounds across Zephras Isle - see the highlighted zones on the map." },

    { name = "Ursera Scavenger", zone = "Zephras Isle", fromAreas = true,
      description = "Found in several wide hunting grounds across Zephras Isle - see the highlighted zones on the map." },

    { name = "Elmpaw", zone = "Elwynn Forest", fromAreas = true,
      description = "Found in several wide hunting grounds across Elwynn Forest - see the highlighted zones on the map." },

    { name = "Encrusted Surf Crawler", zone = "Durotar", fromAreas = true,
      description = "Found in several wide hunting grounds across Durotar - see the highlighted zones on the map." },

    { name = "Ferocious Grizzled Bear", zone = "Silverpine Forest", fromAreas = true,
      description = "Found in several wide hunting grounds across Silverpine Forest - see the highlighted zones on the map." },

    { name = "Strigid Hunter", zone = "Teldrassil", fromAreas = true,
      description = "Found in several wide hunting grounds across Teldrassil - see the highlighted zones on the map." },

    { name = "Thistle Bear", zone = "Darkshore", fromAreas = true,
      description = "Found in several wide hunting grounds across Darkshore - see the highlighted zones on the map." },

    { name = "Tide Crawler", zone = "Darkshore", fromAreas = true,
      description = "Found in several wide hunting grounds across Darkshore - see the highlighted zones on the map." },

    { name = "Venomtail Scorpid", zone = "Durotar", fromAreas = true,
      description = "Found in several wide hunting grounds across Durotar - see the highlighted zones on the map." },

    { name = "Windsong Crawler", zone = "Zephras Isle", fromAreas = true,
      description = "Found in several wide hunting grounds across Zephras Isle - see the highlighted zones on the map." },

    { name = "Young Forest Bear", zone = "Elwynn Forest", fromAreas = true,
      description = "Found in several wide hunting grounds across Elwynn Forest - see the highlighted zones on the map." },

    { name = "Ashenvale Bear", zone = "Ashenvale", fromAreas = true,
      description = "Found in several wide hunting grounds across Ashenvale - see the highlighted zones on the map." },

    { name = "Black Bear Patriarch", zone = "Loch Modan", fromAreas = true,
      description = "Found in several wide hunting grounds across Loch Modan - see the highlighted zones on the map." },

    { name = "Clattering Crawler", zone = "Ashenvale", fromAreas = true,
      description = "Found in several wide hunting grounds across Ashenvale - see the highlighted zones on the map." },

    { name = "Ghost Saber", zone = "Darkshore", fromAreas = true,
      description = "Found in several wide hunting grounds across Darkshore - see the highlighted zones on the map." },

    { name = "Gray Bear", zone = "Hillsbrad Foothills", fromAreas = true,
      description = "Found in several wide hunting grounds across Hillsbrad Foothills - see the highlighted zones on the map." },

    { name = "Shadowgale Ursera", zone = "Zephras Isle", fromAreas = true,
      description = "Found in several wide hunting grounds across Zephras Isle - see the highlighted zones on the map." },

    { name = "Shore Crawler", zone = "Riverglades", fromAreas = true,
      description = "Found in several wide hunting grounds across Westfall - see the highlighted zones on the map." },

    { name = "Elder Ashenvale Bear", zone = "Ashenvale", fromAreas = true,
      description = "Found in several wide hunting grounds across Ashenvale - see the highlighted zones on the map." },

    { name = "Scorpashi Snapper", zone = "Desolace", fromAreas = true,
      description = "Found in several wide hunting grounds across Desolace - see the highlighted zones on the map." },

    { name = "Scorpid Reaver", zone = "Thousand Needles", fromAreas = true,
      description = "Found in several wide hunting grounds across Thousand Needles - see the highlighted zones on the map." },

    { name = "Drywallow Snapper", zone = "Dustwallow Marsh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dustwallow Marsh - see the highlighted zones on the map." },

    { name = "Scorpashi Lasher", zone = "Desolace", fromAreas = true,
      description = "Found in several wide hunting grounds across Desolace - see the highlighted zones on the map." },

    { name = "Ironfur Bear", zone = "Feralas", fromAreas = true,
      description = "Found in several wide hunting grounds across Feralas - see the highlighted zones on the map." },

    { name = "Monstrous Crawler", zone = "Swamp of Sorrows", fromAreas = true,
      description = "Found in several wide hunting grounds across Swamp of Sorrows - see the highlighted zones on the map." },

    { name = "Scorpid Hunter", zone = "Tanaris", fromAreas = true,
      description = "Found in several wide hunting grounds across Tanaris - see the highlighted zones on the map." },

    { name = "Silt Crawler", zone = "Swamp of Sorrows", fromAreas = true,
      description = "Found in several wide hunting grounds across Swamp of Sorrows - see the highlighted zones on the map." },

    { name = "Angerclaw Mauler", zone = "Felwood", fromAreas = true,
      description = "Found in several wide hunting grounds across Felwood - see the highlighted zones on the map." },

    { name = "Deathlash Scorpid", zone = "Burning Steppes", fromAreas = true,
      description = "Found in several wide hunting grounds across Burning Steppes - see the highlighted zones on the map." },

    { name = "Diseased Grizzly", zone = "Western Plaguelands", fromAreas = true,
      description = "Found in several wide hunting grounds across Western Plaguelands - see the highlighted zones on the map." },

    { name = "Ironbeak Hunter", zone = "Felwood", fromAreas = true,
      description = "Found in several wide hunting grounds across Felwood - see the highlighted zones on the map." },

    { name = "Ironfur Patriarch", zone = "Feralas", fromAreas = true,
      description = "Found in several wide hunting grounds across Feralas - see the highlighted zones on the map." },

    { name = "Shardtooth Bear", zone = "Winterspring", fromAreas = true,
      description = "Found in several wide hunting grounds across Winterspring - see the highlighted zones on the map." },

    { name = "Winterspring Owl", zone = "Winterspring", fromAreas = true,
      description = "Found in several wide hunting grounds across Winterspring - see the highlighted zones on the map." },

    { name = "Elder Shardtooth", zone = "Winterspring", fromAreas = true,
      description = "Found in several wide hunting grounds across Winterspring - see the highlighted zones on the map." },

    { name = "Winterspring Screecher", zone = "Winterspring", fromAreas = true,
      description = "Found in several wide hunting grounds across Winterspring - see the highlighted zones on the map." },

    { name = "Child of Jai'vhanel", zone = "Darkshore", fromAreas = true,
      description = "Found in several wide hunting grounds across Darkshore - see the highlighted zones on the map." },

    { name = "Durotar Tiger", zone = "Durotar", fromAreas = true,
      description = "Found in several wide hunting grounds across Durotar - see the highlighted zones on the map." },

    { name = "Elder Plainstrider", zone = "Mulgore", fromAreas = true,
      description = "Found in several wide hunting grounds across Mulgore - see the highlighted zones on the map." },

    { name = "Flatland Cougar", zone = "Mulgore", fromAreas = true,
      description = "Found in several wide hunting grounds across Mulgore - see the highlighted zones on the map." },

    { name = "Fleeting Plainstrider", zone = "The Barrens", fromAreas = true,
      description = "Found in several wide hunting grounds across The Barrens - see the highlighted zones on the map." },

    { name = "Foreststrider Fledgling", zone = "Darkshore", fromAreas = true,
      description = "Found in several wide hunting grounds across Darkshore - see the highlighted zones on the map." },

    { name = "Greater Duskbat", zone = "Tirisfal Glades", fromAreas = true,
      description = "Found in several wide hunting grounds across Tirisfal Glades - see the highlighted zones on the map." },

    { name = "Juvenile Snow Leopard", zone = "Dun Morogh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dun Morogh - see the highlighted zones on the map." },

    { name = "Moonstalker Runt", zone = "Darkshore", fromAreas = true,
      description = "Found in several wide hunting grounds across Darkshore - see the highlighted zones on the map." },

    { name = "Nightsaber", zone = "Teldrassil", fromAreas = true,
      description = "Found in several wide hunting grounds across Teldrassil - see the highlighted zones on the map." },

    { name = "Prideclaw", zone = "Zephras Isle", fromAreas = true,
      description = "Found in several wide hunting grounds across Zephras Isle - see the highlighted zones on the map." },

    { name = "Shriekling Fledgling", zone = "Zephras Isle", fromAreas = true,
      description = "Found in several wide hunting grounds across Zephras Isle - see the highlighted zones on the map." },

    { name = "Giant Foreststrider", zone = "Darkshore", fromAreas = true,
      description = "Found in several wide hunting grounds across Darkshore - see the highlighted zones on the map." },

    { name = "Moonstalker Sire", zone = "Darkshore", fromAreas = true,
      description = "Found in several wide hunting grounds across Darkshore - see the highlighted zones on the map." },

    { name = "Ornery Plainstrider", zone = "The Barrens", fromAreas = true,
      description = "Found in several wide hunting grounds across The Barrens - see the highlighted zones on the map." },

    { name = "Savannah Patriarch", zone = "The Barrens", fromAreas = true,
      description = "Found in several wide hunting grounds across The Barrens - see the highlighted zones on the map." },

    { name = "Starving Mountain Lion", zone = "Hillsbrad Foothills", fromAreas = true,
      description = "Found in several wide hunting grounds across Hillsbrad Foothills - see the highlighted zones on the map." },

    { name = "Twilight Runner", zone = "Stonetalon Mountains", fromAreas = true,
      description = "Found in several wide hunting grounds across Stonetalon Mountains - see the highlighted zones on the map." },

    { name = "Crag Stalker", zone = "Thousand Needles", fromAreas = true,
      description = "Found in several wide hunting grounds across Thousand Needles - see the highlighted zones on the map." },

    { name = "Feral Mountain Lion", zone = "Hillsbrad Foothills", fromAreas = true,
      description = "Found in several wide hunting grounds across Hillsbrad Foothills - see the highlighted zones on the map." },

    { name = "Panther", zone = "Stranglethorn Vale", fromAreas = true,
      description = "Found in several wide hunting grounds across Stranglethorn Vale - see the highlighted zones on the map." },

    { name = "Young Panther", zone = "Stranglethorn Vale", fromAreas = true,
      description = "Found in several wide hunting grounds across Stranglethorn Vale - see the highlighted zones on the map." },

    { name = "Young Stranglethorn Tiger", zone = "Stranglethorn Vale", fromAreas = true,
      description = "Found in several wide hunting grounds across Stranglethorn Vale - see the highlighted zones on the map." },

    { name = "Ridge Huntress", zone = "Badlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Badlands - see the highlighted zones on the map." },

    { name = "Ridge Stalker", zone = "Badlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Badlands - see the highlighted zones on the map." },

    { name = "Jaguero Stalker", zone = "Stranglethorn Vale", fromAreas = true,
      description = "Found in several wide hunting grounds across Stranglethorn Vale - see the highlighted zones on the map." },

    { name = "Noxious Plaguebat", zone = "Eastern Plaguelands", fromAreas = true,
      description = "Found in several wide hunting grounds across Eastern Plaguelands - see the highlighted zones on the map." },

    { name = "Plaguebat", zone = "Eastern Plaguelands", fromAreas = true,
      description = "Found in several wide hunting grounds across Eastern Plaguelands - see the highlighted zones on the map." },

    { name = "Frostsaber Cub", zone = "Winterspring", fromAreas = true,
      description = "Found in several wide hunting grounds across Winterspring - see the highlighted zones on the map." },

    { name = "Monstrous Plaguebat", zone = "Eastern Plaguelands", fromAreas = true,
      description = "Found in several wide hunting grounds across Eastern Plaguelands - see the highlighted zones on the map." },

    { name = "Bonepaw Hyena", zone = "Desolace", fromAreas = true,
      description = "Found in several wide hunting grounds across Desolace - see the highlighted zones on the map." },

    { name = "Elder Crag Coyote", zone = "Badlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Badlands - see the highlighted zones on the map." },

    { name = "Feral Crag Coyote", zone = "Badlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Badlands - see the highlighted zones on the map." },

    { name = "Kurzen War Tiger", zone = "Stranglethorn Vale", fromAreas = true,
      description = "Found in several wide hunting grounds across Stranglethorn Vale - see the highlighted zones on the map." },

    { name = "Magram Bonepaw", zone = "Desolace", fromAreas = true,
      description = "Found in several wide hunting grounds across Desolace - see the highlighted zones on the map." },

    { name = "Stranglethorn Tiger", zone = "Stranglethorn Vale", fromAreas = true,
      description = "Found in several wide hunting grounds across Stranglethorn Vale - see the highlighted zones on the map." },

    { name = "Swamp Jaguar", zone = "Swamp of Sorrows", fromAreas = true,
      description = "Found in several wide hunting grounds across Swamp of Sorrows - see the highlighted zones on the map." },

    { name = "Bhag'thera", zone = "Stranglethorn Vale", fromAreas = true,
      description = "Found in several wide hunting grounds across Stranglethorn Vale - see the highlighted zones on the map." },

    { name = "Blisterpaw Hyena", zone = "Tanaris", fromAreas = true,
      description = "Found in several wide hunting grounds across Tanaris - see the highlighted zones on the map." },

    { name = "Elder Shadowmaw Panther", zone = "Stranglethorn Vale", fromAreas = true,
      description = "Found in several wide hunting grounds across Stranglethorn Vale - see the highlighted zones on the map." },

    { name = "Rabid Blisterpaw", zone = "Tanaris", fromAreas = true,
      description = "Found in several wide hunting grounds across Tanaris - see the highlighted zones on the map." },

    { name = "Rabid Crag Coyote", zone = "Badlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Badlands - see the highlighted zones on the map." },

    { name = "Ridge Stalker Patriarch", zone = "Badlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Badlands - see the highlighted zones on the map." },

    { name = "Silvermane Stalker", zone = "The Hinterlands", fromAreas = true,
      description = "Found in several wide hunting grounds across The Hinterlands - see the highlighted zones on the map." },

    { name = "Starving Blisterpaw", zone = "Tanaris", fromAreas = true,
      description = "Found in several wide hunting grounds across Tanaris - see the highlighted zones on the map." },

    { name = "Blackrock Worg", zone = "Burning Steppes", fromAreas = true,
      description = "Found in several wide hunting grounds across Burning Steppes - see the highlighted zones on the map." },

    { name = "Frostsaber Huntress", zone = "Winterspring", fromAreas = true,
      description = "Found in several wide hunting grounds across Winterspring - see the highlighted zones on the map." },

    { name = "Frostsaber Stalker", zone = "Winterspring", fromAreas = true,
      description = "Found in several wide hunting grounds across Winterspring - see the highlighted zones on the map." },

    { name = "Greater Fleshripper", zone = "Westfall", fromAreas = true,
      description = "Found in several wide hunting grounds across Westfall - see the highlighted zones on the map." },

    { name = "Dread Ripper", zone = "Desolace", fromAreas = true,
      description = "Found in several wide hunting grounds across Desolace - see the highlighted zones on the map." },

    { name = "Salt Flats Vulture", zone = "Thousand Needles", fromAreas = true,
      description = "Found in several wide hunting grounds across Thousand Needles - see the highlighted zones on the map." },

    { name = "Carrion Vulture", zone = "Western Plaguelands", fromAreas = true,
      description = "Found in several wide hunting grounds across Western Plaguelands - see the highlighted zones on the map." },

    { name = "Dread Flyer", zone = "Desolace", fromAreas = true,
      description = "Found in several wide hunting grounds across Desolace - see the highlighted zones on the map." },

    { name = "Mesa Buzzard", zone = "Arathi Highlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Arathi Highlands - see the highlighted zones on the map." },

    { name = "Wayward Buzzard", zone = "Badlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Badlands - see the highlighted zones on the map." },

    { name = "Young Mesa Buzzard", zone = "Arathi Highlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Arathi Highlands - see the highlighted zones on the map." },

    { name = "Fire Roc", zone = "Tanaris", fromAreas = true,
      description = "Found in several wide hunting grounds across Tanaris - see the highlighted zones on the map." },

    { name = "Ironbeak Owl", zone = "Felwood", fromAreas = true,
      description = "Found in several wide hunting grounds across Felwood - see the highlighted zones on the map." },

    { name = "Roc", zone = "Tanaris", fromAreas = true,
      description = "Found in several wide hunting grounds across Tanaris - see the highlighted zones on the map." },

    { name = "Rogue Vale Screecher", zone = "Feralas", fromAreas = true,
      description = "Found in several wide hunting grounds across Feralas - see the highlighted zones on the map." },

    { name = "Searing Roc", zone = "Tanaris", fromAreas = true,
      description = "Found in several wide hunting grounds across Tanaris - see the highlighted zones on the map." },

    { name = "Vale Screecher", zone = "Feralas", fromAreas = true,
      description = "Found in several wide hunting grounds across Feralas - see the highlighted zones on the map." },

    { name = "Ironbeak Screecher", zone = "Felwood", fromAreas = true,
      description = "Found in several wide hunting grounds across Felwood - see the highlighted zones on the map." },

    { name = "Galestrider", zone = "Zephras Isle", fromAreas = true,
      description = "Found in several wide hunting grounds across Zephras Isle - see the highlighted zones on the map." },

    { name = "Ornery Galestrider", zone = "Zephras Isle", fromAreas = true,
      description = "Found in several wide hunting grounds across Zephras Isle - see the highlighted zones on the map." },

    { name = "Longtooth Howler", zone = "Feralas", fromAreas = true,
      description = "Found in several wide hunting grounds across Feralas - see the highlighted zones on the map." },

    { name = "Silvermane Howler", zone = "The Hinterlands", fromAreas = true,
      description = "Found in several wide hunting grounds across The Hinterlands - see the highlighted zones on the map." },

    { name = "Silvermane Wolf", zone = "The Hinterlands", fromAreas = true,
      description = "Found in several wide hunting grounds across The Hinterlands - see the highlighted zones on the map." },

    { name = "Greater Thunderhawk", zone = "The Barrens", fromAreas = true,
      description = "Found in several wide hunting grounds across The Barrens - see the highlighted zones on the map." },

    { name = "Thunderhawk Cloudscraper", zone = "The Barrens", fromAreas = true,
      description = "Found in several wide hunting grounds across The Barrens - see the highlighted zones on the map." },

    { name = "Thunderhawk Hatchling", zone = "The Barrens", fromAreas = true,
      description = "Found in several wide hunting grounds across The Barrens - see the highlighted zones on the map." },

    { name = "Cloud Serpent", zone = "Thousand Needles", fromAreas = true,
      description = "Found in several wide hunting grounds across Thousand Needles - see the highlighted zones on the map." },

    { name = "Elder Cloud Serpent", zone = "Thousand Needles", fromAreas = true,
      description = "Found in several wide hunting grounds across Thousand Needles - see the highlighted zones on the map." },

    { name = "Venomous Cloud Serpent", zone = "Thousand Needles", fromAreas = true,
      description = "Found in several wide hunting grounds across Thousand Needles - see the highlighted zones on the map." },

    { name = "Mountain Lion", zone = "Alterac Mountains", fromAreas = true,
      description = "Found in several wide hunting grounds across Alterac Mountains - see the highlighted zones on the map." },

    { name = "Shadow Panther", zone = "Swamp of Sorrows", fromAreas = true,
      description = "Found in several wide hunting grounds across Swamp of Sorrows - see the highlighted zones on the map." },

    { name = "Shadowmaw Panther", zone = "Stranglethorn Vale", fromAreas = true,
      description = "Found in several wide hunting grounds across Stranglethorn Vale - see the highlighted zones on the map." },

    { name = "Shadowgale Shriekling", zone = "Zephras Isle", fromAreas = true,
      description = "Found in several wide hunting grounds across Zephras Isle - see the highlighted zones on the map." },

    { name = "Shriekling Matriarch", zone = "Zephras Isle", fromAreas = true,
      description = "Found in several wide hunting grounds across Zephras Isle - see the highlighted zones on the map." },

    { name = "Corrupted Scorpid", zone = "Durotar", fromAreas = true,
      description = "Found in several wide hunting grounds across Durotar - see the highlighted zones on the map." },

    { name = "Silithid Creeper", zone = "The Barrens", fromAreas = true,
      description = "Found in several wide hunting grounds across The Barrens - see the highlighted zones on the map." },

    { name = "Silithid Swarmer", zone = "The Barrens", fromAreas = true,
      description = "Found in several wide hunting grounds across The Barrens - see the highlighted zones on the map." },

    { name = "Scorpashi Venomlash", zone = "Desolace", fromAreas = true,
      description = "Found in several wide hunting grounds across Desolace - see the highlighted zones on the map." },

    { name = "Scorpid Terror", zone = "Thousand Needles", fromAreas = true,
      description = "Found in several wide hunting grounds across Thousand Needles - see the highlighted zones on the map." },

    { name = "Firetail Scorpid", zone = "Burning Steppes", fromAreas = true,
      description = "Found in several wide hunting grounds across Burning Steppes - see the highlighted zones on the map." },

    { name = "Stonelash Flayer", zone = "Silithus", fromAreas = true,
      description = "Found in several wide hunting grounds across Silithus - see the highlighted zones on the map." },

    { name = "Stonelash Pincer", zone = "Silithus", fromAreas = true,
      description = "Found in several wide hunting grounds across Silithus - see the highlighted zones on the map." },

    { name = "Jungle Thunderer", zone = "Stranglethorn Vale", fromAreas = true,
      description = "Found in several wide hunting grounds across Stranglethorn Vale - see the highlighted zones on the map." },

    { name = "Mistvale Gorilla", zone = "Stranglethorn Vale", fromAreas = true,
      description = "Found in several wide hunting grounds across Stranglethorn Vale - see the highlighted zones on the map." },

    { name = "Elder Mistvale Gorilla", zone = "Stranglethorn Vale", fromAreas = true,
      description = "Found in several wide hunting grounds across Stranglethorn Vale - see the highlighted zones on the map." },

    { name = "Groddoc Thunderer", zone = "Feralas", fromAreas = true,
      description = "Found in several wide hunting grounds across Feralas - see the highlighted zones on the map." },

    { name = "Un'Goro Thunderer", zone = "Un'Goro Crater", fromAreas = true,
      description = "Found in several wide hunting grounds across Un'Goro Crater - see the highlighted zones on the map." },

    { name = "Vuldren Alpha", zone = "Zephras Isle", fromAreas = true,
      description = "Found in several wide hunting grounds across Zephras Isle - see the highlighted zones on the map." },

    { name = "Moss Stalker", zone = "Silverpine Forest", fromAreas = true,
      description = "Found in several wide hunting grounds across Silverpine Forest - see the highlighted zones on the map." },

    { name = "Bloodwing Bat", zone = "Hillsbrad Foothills", fromAreas = true,
      description = "Found in several wide hunting grounds across Hillsbrad Foothills - see the highlighted zones on the map." },

    { name = "Foothills Duskbat", zone = "Silverpine Forest", fromAreas = true,
      description = "Found in several wide hunting grounds across Silverpine Forest - see the highlighted zones on the map." },

    { name = "Gray Fox", zone = "Duskwood", fromAreas = true,
      description = "Found in several wide hunting grounds across Duskwood - see the highlighted zones on the map." },

    { name = "Mine Spider", zone = "Elwynn Forest", fromAreas = true,
      description = "Found in several wide hunting grounds across Elwynn Forest - see the highlighted zones on the map." },

    { name = "Timber Wolf", zone = "Elwynn Forest", fromAreas = true,
      description = "Found in several wide hunting grounds across Elwynn Forest - see the highlighted zones on the map." },

    { name = "Young Fleshripper", zone = "Westfall", fromAreas = true,
      description = "Found in several wide hunting grounds across Westfall - see the highlighted zones on the map." },

    { name = "Starving Dire Wolf", zone = "Duskwood", fromAreas = true,
      description = "Found in several wide hunting grounds across Duskwood - see the highlighted zones on the map." },

    { name = "Venom Web Spider", zone = "Duskwood", fromAreas = true,
      description = "Found in several wide hunting grounds across Duskwood - see the highlighted zones on the map." },

    { name = "Young Wolf", zone = "Elwynn Forest", fromAreas = true,
      description = "Found in several wide hunting grounds across Elwynn Forest - see the highlighted zones on the map." },

    { name = "Dire Condor", zone = "Redridge Mountains", fromAreas = true,
      description = "Found in several wide hunting grounds across Redridge Mountains - see the highlighted zones on the map." },

    { name = "Vultros", zone = "Westfall", fromAreas = true,
      description = "Found in several wide hunting grounds across Westfall - see the highlighted zones on the map." },

    { name = "Mother Fang", zone = "Elwynn Forest", fromAreas = true,
      description = "Found in several wide hunting grounds across Elwynn Forest - see the highlighted zones on the map." },

    { name = "Lupos", zone = "Duskwood", fromAreas = true,
      description = "Found in several wide hunting grounds across Duskwood - see the highlighted zones on the map." },

    { name = "Mangy Wolf", zone = "Elwynn Forest", fromAreas = true,
      description = "Found in several wide hunting grounds across Elwynn Forest - see the highlighted zones on the map." },

    { name = "Pygmy Venom Web Spider", zone = "Duskwood", fromAreas = true,
      description = "Found in several wide hunting grounds across Duskwood - see the highlighted zones on the map." },

    { name = "Rabid Dire Wolf", zone = "Duskwood", fromAreas = true,
      description = "Found in several wide hunting grounds across Duskwood - see the highlighted zones on the map." },

    { name = "Naraxis", zone = "Duskwood", fromAreas = true,
      description = "Found in several wide hunting grounds across Duskwood - see the highlighted zones on the map." },

    { name = "Chatter", zone = "Redridge Mountains", fromAreas = true,
      description = "Found in several wide hunting grounds across Redridge Mountains - see the highlighted zones on the map." },

    { name = "Stranglethorn Raptor", zone = "Stranglethorn Vale", fromAreas = true,
      description = "Found in several wide hunting grounds across Stranglethorn Vale - see the highlighted zones on the map." },

    { name = "Lashtail Raptor", zone = "Stranglethorn Vale", fromAreas = true,
      description = "Found in several wide hunting grounds across Stranglethorn Vale - see the highlighted zones on the map." },

    { name = "Jungle Stalker", zone = "Stranglethorn Vale", fromAreas = true,
      description = "Found in several wide hunting grounds across Stranglethorn Vale - see the highlighted zones on the map." },

    { name = "Ragged Timber Wolf", zone = "Dun Morogh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dun Morogh - see the highlighted zones on the map." },

    { name = "Ragged Young Wolf", zone = "Dun Morogh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dun Morogh - see the highlighted zones on the map." },

    { name = "Tethis", zone = "Stranglethorn Vale", fromAreas = true,
      description = "Found in several wide hunting grounds across Stranglethorn Vale - see the highlighted zones on the map." },

    { name = "Skullsplitter Panther", zone = "Stranglethorn Vale", fromAreas = true,
      description = "Found in several wide hunting grounds across Stranglethorn Vale - see the highlighted zones on the map." },

    { name = "Stranglethorn Tigress", zone = "Stranglethorn Vale", fromAreas = true,
      description = "Found in several wide hunting grounds across Stranglethorn Vale - see the highlighted zones on the map." },

    { name = "Sand Crawler", zone = "Riverglades", fromAreas = true,
      description = "Found in several wide hunting grounds across Westfall - see the highlighted zones on the map." },

    { name = "Sea Crawler", zone = "Westfall", fromAreas = true,
      description = "Found in several wide hunting grounds across Westfall - see the highlighted zones on the map." },

    { name = "Young Jungle Stalker", zone = "Stranglethorn Vale", fromAreas = true,
      description = "Found in several wide hunting grounds across Stranglethorn Vale - see the highlighted zones on the map." },

    { name = "Young Stranglethorn Raptor", zone = "Stranglethorn Vale", fromAreas = true,
      description = "Found in several wide hunting grounds across Stranglethorn Vale - see the highlighted zones on the map." },

    { name = "Young Lashtail Raptor", zone = "Stranglethorn Vale", fromAreas = true,
      description = "Found in several wide hunting grounds across Stranglethorn Vale - see the highlighted zones on the map." },

    { name = "Sorrow Spinner", zone = "Swamp of Sorrows", fromAreas = true,
      description = "Found in several wide hunting grounds across Swamp of Sorrows - see the highlighted zones on the map." },

    { name = "Young Black Ravager", zone = "Duskwood", fromAreas = true,
      description = "Found in several wide hunting grounds across Duskwood - see the highlighted zones on the map." },

    { name = "Black Widow Hatchling", zone = "Duskwood", fromAreas = true,
      description = "Found in several wide hunting grounds across Duskwood - see the highlighted zones on the map." },

    { name = "Carrion Recluse", zone = "Duskwood", fromAreas = true,
      description = "Found in several wide hunting grounds across Duskwood - see the highlighted zones on the map." },

    { name = "Kurzen War Panther", zone = "Stranglethorn Vale", fromAreas = true,
      description = "Found in several wide hunting grounds across Stranglethorn Vale - see the highlighted zones on the map." },

    { name = "Highland Raptor", zone = "Wetlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Wetlands - see the highlighted zones on the map." },

    { name = "Highland Lashtail", zone = "Wetlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Wetlands - see the highlighted zones on the map." },

    { name = "Highland Scytheclaw", zone = "Wetlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Wetlands - see the highlighted zones on the map." },

    { name = "Highland Razormaw", zone = "Wetlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Wetlands - see the highlighted zones on the map." },

    { name = "Elder Razormaw", zone = "Wetlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Wetlands - see the highlighted zones on the map." },

    { name = "Mottled Raptor", zone = "Wetlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Wetlands - see the highlighted zones on the map." },

    { name = "Mottled Screecher", zone = "Wetlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Wetlands - see the highlighted zones on the map." },

    { name = "Mottled Scytheclaw", zone = "Wetlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Wetlands - see the highlighted zones on the map." },

    { name = "Mottled Razormaw", zone = "Wetlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Wetlands - see the highlighted zones on the map." },

    { name = "Sawtooth Crocolisk", zone = "Swamp of Sorrows", fromAreas = true,
      description = "Found in several wide hunting grounds across Swamp of Sorrows - see the highlighted zones on the map." },

    { name = "Young Sawtooth Crocolisk", zone = "Swamp of Sorrows", fromAreas = true,
      description = "Found in several wide hunting grounds across Swamp of Sorrows - see the highlighted zones on the map." },

    { name = "Elder Stranglethorn Tiger", zone = "Stranglethorn Vale", fromAreas = true,
      description = "Found in several wide hunting grounds across Stranglethorn Vale - see the highlighted zones on the map." },

    { name = "Fleshripper", zone = "Westfall", fromAreas = true,
      description = "Found in several wide hunting grounds across Westfall - see the highlighted zones on the map." },

    { name = "Leech Stalker", zone = "Wetlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Wetlands - see the highlighted zones on the map." },

    { name = "Young Black Bear", zone = "Dun Morogh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dun Morogh - see the highlighted zones on the map." },

    { name = "Black Bear", zone = "Dun Morogh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dun Morogh - see the highlighted zones on the map." },

    { name = "Bjarn", zone = "Dun Morogh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dun Morogh - see the highlighted zones on the map." },

    { name = "Timber", zone = "Dun Morogh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dun Morogh - see the highlighted zones on the map." },

    { name = "Razormaw Matriarch", zone = "Wetlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Wetlands - see the highlighted zones on the map." },

    { name = "River Crocolisk", zone = "Stranglethorn Vale", fromAreas = true,
      description = "Found in several wide hunting grounds across Stranglethorn Vale - see the highlighted zones on the map." },

    { name = "Saltwater Crocolisk", zone = "Stranglethorn Vale", fromAreas = true,
      description = "Found in several wide hunting grounds across Stranglethorn Vale - see the highlighted zones on the map." },

    { name = "Snapjaw Crocolisk", zone = "Stranglethorn Vale", fromAreas = true,
      description = "Found in several wide hunting grounds across Stranglethorn Vale - see the highlighted zones on the map." },

    { name = "Cliff Lurker", zone = "Loch Modan", fromAreas = true,
      description = "Found in several wide hunting grounds across Loch Modan - see the highlighted zones on the map." },

    { name = "Elder Black Bear", zone = "Loch Modan", fromAreas = true,
      description = "Found in several wide hunting grounds across Loch Modan - see the highlighted zones on the map." },

    { name = "Grizzled Black Bear", zone = "Loch Modan", fromAreas = true,
      description = "Found in several wide hunting grounds across Loch Modan - see the highlighted zones on the map." },

    { name = "Mountain Buzzard", zone = "Loch Modan", fromAreas = true,
      description = "Found in several wide hunting grounds across Loch Modan - see the highlighted zones on the map." },

    { name = "Snow Leopard", zone = "Dun Morogh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dun Morogh - see the highlighted zones on the map." },

    { name = "Sarltooth", zone = "Wetlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Wetlands - see the highlighted zones on the map." },

    { name = "Wetlands Crocolisk", zone = "Wetlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Wetlands - see the highlighted zones on the map." },

    { name = "Young Wetlands Crocolisk", zone = "Wetlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Wetlands - see the highlighted zones on the map." },

    { name = "Young Night Web Spider", zone = "Tirisfal Glades", fromAreas = true,
      description = "Found in several wide hunting grounds across Tirisfal Glades - see the highlighted zones on the map." },

    { name = "Young Scavenger", zone = "Tirisfal Glades", fromAreas = true,
      description = "Found in several wide hunting grounds across Tirisfal Glades - see the highlighted zones on the map." },

    { name = "Enraged Silverback Gorilla", zone = "Stranglethorn Vale", fromAreas = true,
      description = "Found in several wide hunting grounds across Stranglethorn Vale - see the highlighted zones on the map." },

    { name = "Duskbat", zone = "Tirisfal Glades", fromAreas = true,
      description = "Found in several wide hunting grounds across Tirisfal Glades - see the highlighted zones on the map." },

    { name = "Mangy Duskbat", zone = "Tirisfal Glades", fromAreas = true,
      description = "Found in several wide hunting grounds across Tirisfal Glades - see the highlighted zones on the map." },

    { name = "Konda", zone = "Stranglethorn Vale", fromAreas = true,
      description = "Found in several wide hunting grounds across Stranglethorn Vale - see the highlighted zones on the map." },

    { name = "Vampiric Duskbat", zone = "Tirisfal Glades", fromAreas = true,
      description = "Found in several wide hunting grounds across Tirisfal Glades - see the highlighted zones on the map." },

    { name = "Silverback Patriarch", zone = "Stranglethorn Vale", fromAreas = true,
      description = "Found in several wide hunting grounds across Stranglethorn Vale - see the highlighted zones on the map." },

    { name = "Mottled Worg", zone = "Silverpine Forest", fromAreas = true,
      description = "Found in several wide hunting grounds across Silverpine Forest - see the highlighted zones on the map." },

    { name = "Mist Creeper", zone = "Silverpine Forest", fromAreas = true,
      description = "Found in several wide hunting grounds across Silverpine Forest - see the highlighted zones on the map." },

    { name = "Giant Grizzled Bear", zone = "Silverpine Forest", fromAreas = true,
      description = "Found in several wide hunting grounds across Silverpine Forest - see the highlighted zones on the map." },

    { name = "Diseased Black Bear", zone = "Western Plaguelands", fromAreas = true,
      description = "Found in several wide hunting grounds across Western Plaguelands - see the highlighted zones on the map." },

    { name = "Carrion Lurker", zone = "Western Plaguelands", fromAreas = true,
      description = "Found in several wide hunting grounds across Western Plaguelands - see the highlighted zones on the map." },

    { name = "Venom Mist Lurker", zone = "Western Plaguelands", fromAreas = true,
      description = "Found in several wide hunting grounds across Western Plaguelands - see the highlighted zones on the map." },

    { name = "Webwood Spider", zone = "Teldrassil", fromAreas = true,
      description = "Found in several wide hunting grounds across Teldrassil - see the highlighted zones on the map." },

    { name = "Strigid Screecher", zone = "Teldrassil", fromAreas = true,
      description = "Found in several wide hunting grounds across Teldrassil - see the highlighted zones on the map." },

    { name = "Webwood Lurker", zone = "Teldrassil", fromAreas = true,
      description = "Found in several wide hunting grounds across Teldrassil - see the highlighted zones on the map." },

    { name = "Young Nightsaber", zone = "Teldrassil", fromAreas = true,
      description = "Found in several wide hunting grounds across Teldrassil - see the highlighted zones on the map." },

    { name = "Mangy Nightsaber", zone = "Teldrassil", fromAreas = true,
      description = "Found in several wide hunting grounds across Teldrassil - see the highlighted zones on the map." },

    { name = "Elder Nightsaber", zone = "Teldrassil", fromAreas = true,
      description = "Found in several wide hunting grounds across Teldrassil - see the highlighted zones on the map." },

    { name = "Feral Nightsaber", zone = "Teldrassil", fromAreas = true,
      description = "Found in several wide hunting grounds across Teldrassil - see the highlighted zones on the map." },

    { name = "Nightsaber Stalker", zone = "Teldrassil", fromAreas = true,
      description = "Found in several wide hunting grounds across Teldrassil - see the highlighted zones on the map." },

    { name = "Moonstalker", zone = "Darkshore", fromAreas = true,
      description = "Found in several wide hunting grounds across Darkshore - see the highlighted zones on the map." },

    { name = "Moonstalker Matriarch", zone = "Darkshore", fromAreas = true,
      description = "Found in several wide hunting grounds across Darkshore - see the highlighted zones on the map." },

    { name = "Grizzled Thistle Bear", zone = "Darkshore", fromAreas = true,
      description = "Found in several wide hunting grounds across Darkshore - see the highlighted zones on the map." },

    { name = "Strider Clutchmother", zone = "Darkshore", fromAreas = true,
      description = "Found in several wide hunting grounds across Darkshore - see the highlighted zones on the map." },

    { name = "Shadowclaw", zone = "Darkshore", fromAreas = true,
      description = "Found in several wide hunting grounds across Darkshore - see the highlighted zones on the map." },

    { name = "Pygmy Tide Crawler", zone = "Darkshore", fromAreas = true,
      description = "Found in several wide hunting grounds across Darkshore - see the highlighted zones on the map." },

    { name = "Encrusted Tide Crawler", zone = "Darkshore", fromAreas = true,
      description = "Found in several wide hunting grounds across Darkshore - see the highlighted zones on the map." },

    { name = "Young Reef Crawler", zone = "Darkshore", fromAreas = true,
      description = "Found in several wide hunting grounds across Darkshore - see the highlighted zones on the map." },

    { name = "Reef Crawler", zone = "Darkshore", fromAreas = true,
      description = "Found in several wide hunting grounds across Darkshore - see the highlighted zones on the map." },

    { name = "Raging Reef Crawler", zone = "Darkshore", fromAreas = true,
      description = "Found in several wide hunting grounds across Darkshore - see the highlighted zones on the map." },

    { name = "Foreststrider", zone = "Darkshore", fromAreas = true,
      description = "Found in several wide hunting grounds across Darkshore - see the highlighted zones on the map." },

    { name = "Vicious Gray Bear", zone = "Hillsbrad Foothills", fromAreas = true,
      description = "Found in several wide hunting grounds across Hillsbrad Foothills - see the highlighted zones on the map." },

    { name = "Elder Gray Bear", zone = "Hillsbrad Foothills", fromAreas = true,
      description = "Found in several wide hunting grounds across Alterac Mountains - see the highlighted zones on the map." },

    { name = "Hulking Mountain Lion", zone = "Alterac Mountains", fromAreas = true,
      description = "Found in several wide hunting grounds across Alterac Mountains - see the highlighted zones on the map." },

    { name = "Skymane Gorilla", zone = "Stranglethorn Vale", fromAreas = true,
      description = "Found in several wide hunting grounds across Stranglethorn Vale - see the highlighted zones on the map." },

    { name = "Southern Sand Crawler", zone = "Stranglethorn Vale", fromAreas = true,
      description = "Found in several wide hunting grounds across Stranglethorn Vale - see the highlighted zones on the map." },

    { name = "Highland Strider", zone = "Arathi Highlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Arathi Highlands - see the highlighted zones on the map." },

    { name = "Highland Thrasher", zone = "Arathi Highlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Arathi Highlands - see the highlighted zones on the map." },

    { name = "Highland Fleshstalker", zone = "Arathi Highlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Arathi Highlands - see the highlighted zones on the map." },

    { name = "Elder Mesa Buzzard", zone = "Arathi Highlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Arathi Highlands - see the highlighted zones on the map." },

    { name = "Elder Saltwater Crocolisk", zone = "Stranglethorn Vale", fromAreas = true,
      description = "Found in several wide hunting grounds across Stranglethorn Vale - see the highlighted zones on the map." },

    { name = "Vilebranch Wolf Pup", zone = "The Hinterlands", fromAreas = true,
      description = "Found in several wide hunting grounds across The Hinterlands - see the highlighted zones on the map." },

    { name = "Witherbark Broodguard", zone = "The Hinterlands", fromAreas = true,
      description = "Found in several wide hunting grounds across The Hinterlands - see the highlighted zones on the map." },

    { name = "Barnabus", zone = "Badlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Badlands - see the highlighted zones on the map." },

    { name = "Starving Buzzard", zone = "Badlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Badlands - see the highlighted zones on the map." },

    { name = "Buzzard", zone = "Badlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Badlands - see the highlighted zones on the map." },

    { name = "Giant Buzzard", zone = "Badlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Badlands - see the highlighted zones on the map." },

    { name = "Broken Tooth", zone = "Badlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Badlands - see the highlighted zones on the map." },

    { name = "Mangy Silvermane", zone = "The Hinterlands", fromAreas = true,
      description = "Found in several wide hunting grounds across The Hinterlands - see the highlighted zones on the map." },

    { name = "Zaricotl", zone = "Badlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Badlands - see the highlighted zones on the map." },

    { name = "Plainstrider", zone = "Mulgore", fromAreas = true,
      description = "Found in several wide hunting grounds across Mulgore - see the highlighted zones on the map." },

    { name = "Adult Plainstrider", zone = "Mulgore", fromAreas = true,
      description = "Found in several wide hunting grounds across Mulgore - see the highlighted zones on the map." },

    { name = "Mountain Cougar", zone = "Mulgore", fromAreas = true,
      description = "Found in several wide hunting grounds across Mulgore - see the highlighted zones on the map." },

    { name = "Wiry Swoop", zone = "Mulgore", fromAreas = true,
      description = "Found in several wide hunting grounds across Mulgore - see the highlighted zones on the map." },

    { name = "Swoop", zone = "Mulgore", fromAreas = true,
      description = "Found in several wide hunting grounds across Mulgore - see the highlighted zones on the map." },

    { name = "Taloned Swoop", zone = "Mulgore", fromAreas = true,
      description = "Found in several wide hunting grounds across Mulgore - see the highlighted zones on the map." },

    { name = "Mazzranache", zone = "Mulgore", fromAreas = true,
      description = "Found in several wide hunting grounds across Mulgore - see the highlighted zones on the map." },

    { name = "Surf Crawler", zone = "Durotar", fromAreas = true,
      description = "Found in several wide hunting grounds across Durotar - see the highlighted zones on the map." },

    { name = "Bloodtalon Taillasher", zone = "Durotar", fromAreas = true,
      description = "Found in several wide hunting grounds across Durotar - see the highlighted zones on the map." },

    { name = "Bloodtalon Scythemaw", zone = "Durotar", fromAreas = true,
      description = "Found in several wide hunting grounds across Durotar - see the highlighted zones on the map." },

    { name = "Clattering Scorpid", zone = "Durotar", fromAreas = true,
      description = "Found in several wide hunting grounds across Durotar - see the highlighted zones on the map." },

    { name = "Armored Scorpid", zone = "Durotar", fromAreas = true,
      description = "Found in several wide hunting grounds across Durotar - see the highlighted zones on the map." },

    { name = "Corrupted Bloodtalon Scythemaw", zone = "Durotar", fromAreas = true,
      description = "Found in several wide hunting grounds across Durotar - see the highlighted zones on the map." },

    { name = "Corrupted Surf Crawler", zone = "Durotar", fromAreas = true,
      description = "Found in several wide hunting grounds across Durotar - see the highlighted zones on the map." },

    { name = "Corrupted Dreadmaw Crocolisk", zone = "Durotar", fromAreas = true,
      description = "Found in several wide hunting grounds across Durotar - see the highlighted zones on the map." },

    { name = "Savannah Highmane", zone = "The Barrens", fromAreas = true,
      description = "Found in several wide hunting grounds across The Barrens - see the highlighted zones on the map." },

    { name = "Greater Plainstrider", zone = "The Barrens", fromAreas = true,
      description = "Found in several wide hunting grounds across The Barrens - see the highlighted zones on the map." },

    { name = "Sunscale Lashtail", zone = "The Barrens", fromAreas = true,
      description = "Found in several wide hunting grounds across The Barrens - see the highlighted zones on the map." },

    { name = "Sunscale Screecher", zone = "The Barrens", fromAreas = true,
      description = "Found in several wide hunting grounds across The Barrens - see the highlighted zones on the map." },

    { name = "Sunscale Scytheclaw", zone = "The Barrens", fromAreas = true,
      description = "Found in several wide hunting grounds across The Barrens - see the highlighted zones on the map." },

    { name = "Ishamuhale", zone = "The Barrens", fromAreas = true,
      description = "Found in several wide hunting grounds across The Barrens - see the highlighted zones on the map." },

    { name = "Savannah Huntress", zone = "The Barrens", fromAreas = true,
      description = "Found in several wide hunting grounds across The Barrens - see the highlighted zones on the map." },

    { name = "Savannah Matriarch", zone = "The Barrens", fromAreas = true,
      description = "Found in several wide hunting grounds across The Barrens - see the highlighted zones on the map." },

    { name = "Savannah Prowler", zone = "The Barrens", fromAreas = true,
      description = "Found in several wide hunting grounds across The Barrens - see the highlighted zones on the map." },

    { name = "Echeyakee", zone = "The Barrens", fromAreas = true,
      description = "Found in several wide hunting grounds across The Barrens - see the highlighted zones on the map." },

    { name = "Silithid Protector", zone = "The Barrens", fromAreas = true,
      description = "Found in several wide hunting grounds across The Barrens - see the highlighted zones on the map." },

    { name = "Flatland Prowler", zone = "Mulgore", fromAreas = true,
      description = "Found in several wide hunting grounds across Mulgore - see the highlighted zones on the map." },

    { name = "Sewer Beast", zone = "Stormwind City", fromAreas = true,
      description = "Found in several wide hunting grounds across Stormwind City - see the highlighted zones on the map." },

    { name = "Deviate Coiler", zone = "The Barrens", fromAreas = true,
      description = "Found in several wide hunting grounds across The Barrens - see the highlighted zones on the map." },

    { name = "Deviate Stinglash", zone = "The Barrens", fromAreas = true,
      description = "Found in several wide hunting grounds across The Barrens - see the highlighted zones on the map." },

    { name = "Deviate Creeper", zone = "The Barrens", fromAreas = true,
      description = "Found in several wide hunting grounds across The Barrens - see the highlighted zones on the map." },

    { name = "Deviate Slayer", zone = "The Barrens", fromAreas = true,
      description = "Found in several wide hunting grounds across The Barrens - see the highlighted zones on the map." },

    { name = "Deviate Stalker", zone = "The Barrens", fromAreas = true,
      description = "Found in several wide hunting grounds across The Barrens - see the highlighted zones on the map." },

    { name = "Giant Ashenvale Bear", zone = "Ashenvale", fromAreas = true,
      description = "Found in several wide hunting grounds across Ashenvale - see the highlighted zones on the map." },

    { name = "Spined Crawler", zone = "Ashenvale", fromAreas = true,
      description = "Found in several wide hunting grounds across Ashenvale - see the highlighted zones on the map." },

    { name = "Wildthorn Stalker", zone = "Ashenvale", fromAreas = true,
      description = "Found in several wide hunting grounds across Ashenvale - see the highlighted zones on the map." },

    { name = "Wildthorn Venomspitter", zone = "Ashenvale", fromAreas = true,
      description = "Found in several wide hunting grounds across Ashenvale - see the highlighted zones on the map." },

    { name = "Ghostpaw Howler", zone = "Ashenvale", fromAreas = true,
      description = "Found in several wide hunting grounds across Ashenvale - see the highlighted zones on the map." },

    { name = "Deepmoss Venomspitter", zone = "Stonetalon Mountains", fromAreas = true,
      description = "Found in several wide hunting grounds across Stonetalon Mountains - see the highlighted zones on the map." },

    { name = "Young Pridewing", zone = "Stonetalon Mountains", fromAreas = true,
      description = "Found in several wide hunting grounds across Stonetalon Mountains - see the highlighted zones on the map." },

    { name = "Cave Stalker", zone = "Wetlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Wetlands - see the highlighted zones on the map." },

    { name = "Needles Cougar", zone = "Thousand Needles", fromAreas = true,
      description = "Found in several wide hunting grounds across Thousand Needles - see the highlighted zones on the map." },

    { name = "Hecklefang Hyena", zone = "The Barrens", fromAreas = true,
      description = "Found in several wide hunting grounds across The Barrens - see the highlighted zones on the map." },

    { name = "Hecklefang Stalker", zone = "The Barrens", fromAreas = true,
      description = "Found in several wide hunting grounds across The Barrens - see the highlighted zones on the map." },

    { name = "Hecklefang Snarler", zone = "The Barrens", fromAreas = true,
      description = "Found in several wide hunting grounds across The Barrens - see the highlighted zones on the map." },

    { name = "Sparkleshell Tortoise", zone = "Thousand Needles", fromAreas = true,
      description = "Found in several wide hunting grounds across Thousand Needles - see the highlighted zones on the map." },

    { name = "Sparkleshell Borer", zone = "Thousand Needles", fromAreas = true,
      description = "Found in several wide hunting grounds across Thousand Needles - see the highlighted zones on the map." },

    { name = "Salt Flats Scavenger", zone = "Thousand Needles", fromAreas = true,
      description = "Found in several wide hunting grounds across Thousand Needles - see the highlighted zones on the map." },

    { name = "Pesterhide Hyena", zone = "Thousand Needles", fromAreas = true,
      description = "Found in several wide hunting grounds across Thousand Needles - see the highlighted zones on the map." },

    { name = "Pesterhide Snarler", zone = "Thousand Needles", fromAreas = true,
      description = "Found in several wide hunting grounds across Thousand Needles - see the highlighted zones on the map." },

    { name = "Galak Packhound", zone = "Thousand Needles", fromAreas = true,
      description = "Found in several wide hunting grounds across Thousand Needles - see the highlighted zones on the map." },

    { name = "Deepmoss Hatchling", zone = "Stonetalon Mountains", fromAreas = true,
      description = "Found in several wide hunting grounds across Stonetalon Mountains - see the highlighted zones on the map." },

    { name = "Deepmoss Matriarch", zone = "Stonetalon Mountains", fromAreas = true,
      description = "Found in several wide hunting grounds across Stonetalon Mountains - see the highlighted zones on the map." },

    { name = "Kolkar Packhound", zone = "The Barrens", fromAreas = true,
      description = "Found in several wide hunting grounds across The Barrens - see the highlighted zones on the map." },

    { name = "Drywallow Vicejaw", zone = "Dustwallow Marsh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dustwallow Marsh - see the highlighted zones on the map." },

    { name = "Bloodfen Raptor", zone = "Dustwallow Marsh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dustwallow Marsh - see the highlighted zones on the map." },

    { name = "Bloodfen Screecher", zone = "Dustwallow Marsh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dustwallow Marsh - see the highlighted zones on the map." },

    { name = "Bloodfen Scytheclaw", zone = "Dustwallow Marsh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dustwallow Marsh - see the highlighted zones on the map." },

    { name = "Bloodfen Razormaw", zone = "Dustwallow Marsh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dustwallow Marsh - see the highlighted zones on the map." },

    { name = "Bloodfen Lashtail", zone = "Dustwallow Marsh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dustwallow Marsh - see the highlighted zones on the map." },

    { name = "Darkmist Spider", zone = "Dustwallow Marsh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dustwallow Marsh - see the highlighted zones on the map." },

    { name = "Darkmist Lurker", zone = "Dustwallow Marsh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dustwallow Marsh - see the highlighted zones on the map." },

    { name = "Darkmist Recluse", zone = "Dustwallow Marsh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dustwallow Marsh - see the highlighted zones on the map." },

    { name = "Darkmist Silkspinner", zone = "Dustwallow Marsh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dustwallow Marsh - see the highlighted zones on the map." },

    { name = "Darkmist Widow", zone = "Dustwallow Marsh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dustwallow Marsh - see the highlighted zones on the map." },

    { name = "Mudrock Spikeshell", zone = "Dustwallow Marsh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dustwallow Marsh - see the highlighted zones on the map." },

    { name = "Mudrock Burrower", zone = "Dustwallow Marsh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dustwallow Marsh - see the highlighted zones on the map." },

    { name = "Mudrock Borer", zone = "Dustwallow Marsh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dustwallow Marsh - see the highlighted zones on the map." },

    { name = "Mudrock Snapjaw", zone = "Dustwallow Marsh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dustwallow Marsh - see the highlighted zones on the map." },

    { name = "Darkfang Venomspitter", zone = "Dustwallow Marsh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dustwallow Marsh - see the highlighted zones on the map." },

    { name = "Giant Darkfang Spider", zone = "Dustwallow Marsh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dustwallow Marsh - see the highlighted zones on the map." },

    { name = "Steelsnap", zone = "Thousand Needles", fromAreas = true,
      description = "Found in several wide hunting grounds across Thousand Needles - see the highlighted zones on the map." },

    { name = "Maraudine Bonepaw", zone = "Desolace", fromAreas = true,
      description = "Found in several wide hunting grounds across Desolace - see the highlighted zones on the map." },

    { name = "Starving Bonepaw", zone = "Desolace", fromAreas = true,
      description = "Found in several wide hunting grounds across Desolace - see the highlighted zones on the map." },

    { name = "Rabid Bonepaw", zone = "Desolace", fromAreas = true,
      description = "Found in several wide hunting grounds across Desolace - see the highlighted zones on the map." },

    { name = "Dread Swoop", zone = "Desolace", fromAreas = true,
      description = "Found in several wide hunting grounds across Desolace - see the highlighted zones on the map." },

    { name = "Carrion Horror", zone = "Desolace", fromAreas = true,
      description = "Found in several wide hunting grounds across Desolace - see the highlighted zones on the map." },

    { name = "Sandstrider", zone = "Desolace", fromAreas = true,
      description = "Found in several wide hunting grounds across Desolace - see the highlighted zones on the map." },

    { name = "Crazed Sandstrider", zone = "Desolace", fromAreas = true,
      description = "Found in several wide hunting grounds across Desolace - see the highlighted zones on the map." },

    { name = "Groddoc Ape", zone = "Feralas", fromAreas = true,
      description = "Found in several wide hunting grounds across Feralas - see the highlighted zones on the map." },

    { name = "Grizzled Ironfur Bear", zone = "Feralas", fromAreas = true,
      description = "Found in several wide hunting grounds across Feralas - see the highlighted zones on the map." },

    { name = "Rabid Longtooth", zone = "Feralas", fromAreas = true,
      description = "Found in several wide hunting grounds across Feralas - see the highlighted zones on the map." },

    { name = "Arash-ethis", zone = "Feralas", fromAreas = true,
      description = "Found in several wide hunting grounds across Feralas - see the highlighted zones on the map." },

    { name = "Old Grizzlegut", zone = "Feralas", fromAreas = true,
      description = "Found in several wide hunting grounds across Feralas - see the highlighted zones on the map." },

    { name = "Snarler", zone = "Feralas", fromAreas = true,
      description = "Found in several wide hunting grounds across Feralas - see the highlighted zones on the map." },

    { name = "Scorpid Tail Lasher", zone = "Tanaris", fromAreas = true,
      description = "Found in several wide hunting grounds across Tanaris - see the highlighted zones on the map." },

    { name = "Scorpid Dunestalker", zone = "Tanaris", fromAreas = true,
      description = "Found in several wide hunting grounds across Tanaris - see the highlighted zones on the map." },

    { name = "Surf Glider", zone = "Tanaris", fromAreas = true,
      description = "Found in several wide hunting grounds across Tanaris - see the highlighted zones on the map." },

    { name = "The Rake", zone = "Mulgore", fromAreas = true,
      description = "Found in several wide hunting grounds across Mulgore - see the highlighted zones on the map." },

    { name = "Death Flayer", zone = "Durotar", fromAreas = true,
      description = "Found in several wide hunting grounds across Durotar - see the highlighted zones on the map." },

    { name = "Humar The Pridelord", zone = "The Barrens", fromAreas = true,
      description = "Found in several wide hunting grounds across The Barrens - see the highlighted zones on the map." },

    { name = "Snort the Heckler", zone = "The Barrens", fromAreas = true,
      description = "Found in several wide hunting grounds across The Barrens - see the highlighted zones on the map." },

    { name = "Azzere the Skyblade", zone = "The Barrens", fromAreas = true,
      description = "Found in several wide hunting grounds across The Barrens - see the highlighted zones on the map." },

    { name = "Takk the Leaper", zone = "The Barrens", fromAreas = true,
      description = "Found in several wide hunting grounds across The Barrens - see the highlighted zones on the map." },

    { name = "Glassweb Spider", zone = "Searing Gorge", fromAreas = true,
      description = "Found in several wide hunting grounds across Searing Gorge - see the highlighted zones on the map." },

    { name = "Searing Lava Spider", zone = "Searing Gorge", fromAreas = true,
      description = "Found in several wide hunting grounds across Searing Gorge - see the highlighted zones on the map." },

    { name = "Dishu", zone = "The Barrens", fromAreas = true,
      description = "Found in several wide hunting grounds across The Barrens - see the highlighted zones on the map." },

    { name = "Vile Sting", zone = "Thousand Needles", fromAreas = true,
      description = "Found in several wide hunting grounds across Thousand Needles - see the highlighted zones on the map." },

    { name = "Black Slayer", zone = "Blasted Lands", fromAreas = true,
      description = "Found in several wide hunting grounds across Blasted Lands - see the highlighted zones on the map." },

    { name = "Starving Snickerfang", zone = "Blasted Lands", fromAreas = true,
      description = "Found in several wide hunting grounds across Blasted Lands - see the highlighted zones on the map." },

    { name = "Snickerfang Hyena", zone = "Blasted Lands", fromAreas = true,
      description = "Found in several wide hunting grounds across Blasted Lands - see the highlighted zones on the map." },

    { name = "Scorpok Stinger", zone = "Blasted Lands", fromAreas = true,
      description = "Found in several wide hunting grounds across Blasted Lands - see the highlighted zones on the map." },

    { name = "Coralshell Lurker", zone = "Azshara", fromAreas = true,
      description = "Found in several wide hunting grounds across Azshara - see the highlighted zones on the map." },

    { name = "Coralshell Tortoise", zone = "Azshara", fromAreas = true,
      description = "Found in several wide hunting grounds across Azshara - see the highlighted zones on the map." },

    { name = "Un'Goro Stomper", zone = "Un'Goro Crater", fromAreas = true,
      description = "Found in several wide hunting grounds across Un'Goro Crater - see the highlighted zones on the map." },

    { name = "Un'Goro Gorilla", zone = "Un'Goro Crater", fromAreas = true,
      description = "Found in several wide hunting grounds across Un'Goro Crater - see the highlighted zones on the map." },

    { name = "Uhk'loc", zone = "Un'Goro Crater", fromAreas = true,
      description = "Found in several wide hunting grounds across Un'Goro Crater - see the highlighted zones on the map." },

    { name = "Frostsaber", zone = "Winterspring", fromAreas = true,
      description = "Found in several wide hunting grounds across Winterspring - see the highlighted zones on the map." },

    { name = "Frostsaber Pride Watcher", zone = "Winterspring", fromAreas = true,
      description = "Found in several wide hunting grounds across Winterspring - see the highlighted zones on the map." },

    { name = "Shardtooth Mauler", zone = "Winterspring", fromAreas = true,
      description = "Found in several wide hunting grounds across Winterspring - see the highlighted zones on the map." },

    { name = "Rabid Shardtooth", zone = "Winterspring", fromAreas = true,
      description = "Found in several wide hunting grounds across Winterspring - see the highlighted zones on the map." },

    { name = "Scorpid Duneburrower", zone = "Tanaris", fromAreas = true,
      description = "Found in several wide hunting grounds across Tanaris - see the highlighted zones on the map." },

    { name = "Greater Firebird", zone = "Tanaris", fromAreas = true,
      description = "Found in several wide hunting grounds across Tanaris - see the highlighted zones on the map." },

    { name = "Murderous Blisterpaw", zone = "Tanaris", fromAreas = true,
      description = "Found in several wide hunting grounds across Tanaris - see the highlighted zones on the map." },

    { name = "Old Cliff Jumper", zone = "The Hinterlands", fromAreas = true,
      description = "Found in several wide hunting grounds across The Hinterlands - see the highlighted zones on the map." },

    { name = "Ironback", zone = "The Hinterlands", fromAreas = true,
      description = "Found in several wide hunting grounds across The Hinterlands - see the highlighted zones on the map." },

    { name = "Rekk'tilac", zone = "Searing Gorge", fromAreas = true,
      description = "Found in several wide hunting grounds across Searing Gorge - see the highlighted zones on the map." },

    { name = "Spiteflayer", zone = "Blasted Lands", fromAreas = true,
      description = "Found in several wide hunting grounds across Blasted Lands - see the highlighted zones on the map." },

    { name = "Ravage", zone = "Blasted Lands", fromAreas = true,
      description = "Found in several wide hunting grounds across Blasted Lands - see the highlighted zones on the map." },

    { name = "Clack the Reaver", zone = "Blasted Lands", fromAreas = true,
      description = "Found in several wide hunting grounds across Blasted Lands - see the highlighted zones on the map." },

    { name = "Grunter", zone = "Blasted Lands", fromAreas = true,
      description = "Found in several wide hunting grounds across Blasted Lands - see the highlighted zones on the map." },

    { name = "Angerclaw Bear", zone = "Felwood", fromAreas = true,
      description = "Found in several wide hunting grounds across Felwood - see the highlighted zones on the map." },

    { name = "Angerclaw Grizzly", zone = "Felwood", fromAreas = true,
      description = "Found in several wide hunting grounds across Felwood - see the highlighted zones on the map." },

    { name = "Felpaw Scavenger", zone = "Felwood", fromAreas = true,
      description = "Found in several wide hunting grounds across Felwood - see the highlighted zones on the map." },

    { name = "Ember Worg", zone = "Burning Steppes", fromAreas = true,
      description = "Found in several wide hunting grounds across Burning Steppes - see the highlighted zones on the map." },

    { name = "Venomtip Scorpid", zone = "Burning Steppes", fromAreas = true,
      description = "Found in several wide hunting grounds across Burning Steppes - see the highlighted zones on the map." },

    { name = "Slavering Ember Worg", zone = "Burning Steppes", fromAreas = true,
      description = "Found in several wide hunting grounds across Burning Steppes - see the highlighted zones on the map." },

    { name = "Giant Ember Worg", zone = "Burning Steppes", fromAreas = true,
      description = "Found in several wide hunting grounds across Burning Steppes - see the highlighted zones on the map." },

    { name = "Deathmaw", zone = "Burning Steppes", fromAreas = true,
      description = "Found in several wide hunting grounds across Burning Steppes - see the highlighted zones on the map." },

    { name = "Rak'Shiri", zone = "Winterspring", fromAreas = true,
      description = "Found in several wide hunting grounds across Winterspring - see the highlighted zones on the map." },

    { name = "Ressan the Needler", zone = "Tirisfal Glades", fromAreas = true,
      description = "Found in several wide hunting grounds across Tirisfal Glades - see the highlighted zones on the map." },

    { name = "Sri'skulk", zone = "Tirisfal Glades", fromAreas = true,
      description = "Found in several wide hunting grounds across Tirisfal Glades - see the highlighted zones on the map." },

    { name = "Mist Howler", zone = "Ashenvale", fromAreas = true,
      description = "Found in several wide hunting grounds across Ashenvale - see the highlighted zones on the map." },

    { name = "Shy-Rotam", zone = "Winterspring", fromAreas = true,
      description = "Found in several wide hunting grounds across Winterspring - see the highlighted zones on the map." },

    { name = "Sian-Rotam", zone = "Winterspring", fromAreas = true,
      description = "Found in several wide hunting grounds across Winterspring - see the highlighted zones on the map." },

    { name = "Ursius", zone = "Winterspring", fromAreas = true,
      description = "Found in several wide hunting grounds across Winterspring - see the highlighted zones on the map." },

    { name = "Arikara", zone = "Thousand Needles", fromAreas = true,
      description = "Found in several wide hunting grounds across Thousand Needles - see the highlighted zones on the map." },

    { name = "Frostwolf", zone = "Alterac Valley", fromAreas = true,
      description = "Found in several wide hunting grounds across Alterac Valley - see the highlighted zones on the map." },

    { name = "Stonelash Scorpid", zone = "Silithus", fromAreas = true,
      description = "Found in several wide hunting grounds across Silithus - see the highlighted zones on the map." },

    { name = "Sand Skitterer", zone = "Silithus", fromAreas = true,
      description = "Found in several wide hunting grounds across Silithus - see the highlighted zones on the map." },

    { name = "Rock Stalker", zone = "Silithus", fromAreas = true,
      description = "Found in several wide hunting grounds across Silithus - see the highlighted zones on the map." },

    { name = "Ursol'lok", zone = "Ashenvale", fromAreas = true,
      description = "Found in several wide hunting grounds across Ashenvale - see the highlighted zones on the map." },

    { name = "Enraged Reef Crawler", zone = "Desolace", fromAreas = true,
      description = "Found in several wide hunting grounds across Desolace - see the highlighted zones on the map." },

    { name = "Gorefang", zone = "Silverpine Forest", fromAreas = true,
      description = "Found in several wide hunting grounds across Silverpine Forest - see the highlighted zones on the map." },

    { name = "Old Vicejaw", zone = "Silverpine Forest", fromAreas = true,
      description = "Found in several wide hunting grounds across Silverpine Forest - see the highlighted zones on the map." },

    { name = "Krethis Shadowspinner", zone = "Silverpine Forest", fromAreas = true,
      description = "Found in several wide hunting grounds across Silverpine Forest - see the highlighted zones on the map." },

    { name = "Steeljaw Snapper", zone = "Tanaris", fromAreas = true,
      description = "Found in several wide hunting grounds across Tanaris - see the highlighted zones on the map." },

    { name = "Araga", zone = "Alterac Mountains", fromAreas = true,
      description = "Found in several wide hunting grounds across Alterac Mountains - see the highlighted zones on the map." },

    { name = "Cranky Benj", zone = "Alterac Mountains", fromAreas = true,
      description = "Found in several wide hunting grounds across Alterac Mountains - see the highlighted zones on the map." },

    { name = "Giggler", zone = "Desolace", fromAreas = true,
      description = "Found in several wide hunting grounds across Desolace - see the highlighted zones on the map." },

    { name = "Dart", zone = "Dustwallow Marsh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dustwallow Marsh - see the highlighted zones on the map." },

    { name = "Ripscale", zone = "Dustwallow Marsh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dustwallow Marsh - see the highlighted zones on the map." },

    { name = "Hayoc", zone = "Dustwallow Marsh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dustwallow Marsh - see the highlighted zones on the map." },

    { name = "Shanda the Spinner", zone = "Loch Modan", fromAreas = true,
      description = "Found in several wide hunting grounds across Loch Modan - see the highlighted zones on the map." },

    { name = "Lord Condar", zone = "Loch Modan", fromAreas = true,
      description = "Found in several wide hunting grounds across Loch Modan - see the highlighted zones on the map." },

    { name = "Creepthess", zone = "Hillsbrad Foothills", fromAreas = true,
      description = "Found in several wide hunting grounds across Hillsbrad Foothills - see the highlighted zones on the map." },

    { name = "Big Samras", zone = "Hillsbrad Foothills", fromAreas = true,
      description = "Found in several wide hunting grounds across Hillsbrad Foothills - see the highlighted zones on the map." },

    { name = "Stormpike Owl", zone = "Alterac Valley", fromAreas = true,
      description = "Found in several wide hunting grounds across Alterac Valley - see the highlighted zones on the map." },

    { name = "Death Howl", zone = "Felwood", fromAreas = true,
      description = "Found in several wide hunting grounds across Felwood - see the highlighted zones on the map." },

    { name = "Mongress", zone = "Felwood", fromAreas = true,
      description = "Found in several wide hunting grounds across Felwood - see the highlighted zones on the map." },

    { name = "Duskstalker", zone = "Teldrassil", fromAreas = true,
      description = "Found in several wide hunting grounds across Teldrassil - see the highlighted zones on the map." },

    { name = "Gretheer", zone = "Silithus", fromAreas = true,
      description = "Found in several wide hunting grounds across Silithus - see the highlighted zones on the map." },

    { name = "Kurmokk", zone = "Stranglethorn Vale", fromAreas = true,
      description = "Found in several wide hunting grounds across Stranglethorn Vale - see the highlighted zones on the map." },

    { name = "Mokwa", zone = "Mulgore", fromAreas = true,
      description = "Found in several wide hunting grounds across Mulgore - see the highlighted zones on the map." },

    { name = "Raluk", zone = "Durotar", fromAreas = true,
      description = "Found in several wide hunting grounds across Durotar - see the highlighted zones on the map." },

    { name = "Fyodi", zone = "Dun Morogh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dun Morogh - see the highlighted zones on the map." },

    { name = "Jorul", zone = "Dun Morogh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dun Morogh - see the highlighted zones on the map." },

    { name = "Mowgh", zone = "Teldrassil", fromAreas = true,
      description = "Found in several wide hunting grounds across Teldrassil - see the highlighted zones on the map." },

    { name = "Kackle", zone = "Loch Modan", fromAreas = true,
      description = "Found in several wide hunting grounds across Loch Modan - see the highlighted zones on the map." },

    { name = "Silverspur", zone = "Westfall", fromAreas = true,
      description = "Found in several wide hunting grounds across Westfall - see the highlighted zones on the map." },

    { name = "Koartul", zone = "Hillsbrad Foothills", fromAreas = true,
      description = "Found in several wide hunting grounds across Hillsbrad Foothills - see the highlighted zones on the map." },

    { name = "Carrodin", zone = "Wetlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Wetlands - see the highlighted zones on the map." },

    { name = "Dire Wolf Alpha", zone = "Duskwood", fromAreas = true,
      description = "Found in several wide hunting grounds across Duskwood - see the highlighted zones on the map." },

    { name = "Black Widow Broodmother", zone = "Duskwood", fromAreas = true,
      description = "Found in several wide hunting grounds across Duskwood - see the highlighted zones on the map." },

    { name = "Nightmare Grizzly", zone = "Ashenvale", fromAreas = true,
      description = "Found in several wide hunting grounds across Ashenvale - see the highlighted zones on the map." },

    { name = "Dreamthorn Stalker", zone = "Ashenvale", fromAreas = true,
      description = "Found in several wide hunting grounds across Ashenvale - see the highlighted zones on the map." },

    { name = "Dreamwater Vicejaw", zone = "The Hinterlands", fromAreas = true,
      description = "Found in several wide hunting grounds across The Hinterlands - see the highlighted zones on the map." },

    { name = "Zopilote", zone = "Tanaris", fromAreas = true,
      description = "Found in several wide hunting grounds across Tanaris - see the highlighted zones on the map." },

    { name = "Enraged Stormcrow", zone = "Searing Gorge", fromAreas = true,
      description = "Found in several wide hunting grounds across Searing Gorge - see the highlighted zones on the map." },

    { name = "Scalebeard", zone = "Azshara", fromAreas = true,
      description = "Found in several wide hunting grounds across Azshara - see the highlighted zones on the map." },

    { name = "Hyjal Bear", zone = "Mount Hyjal", fromAreas = true,
      description = "Found in several wide hunting grounds across Mount Hyjal - see the highlighted zones on the map." },

    { name = "Hyjal Owl", zone = "Mount Hyjal", fromAreas = true,
      description = "Found in several wide hunting grounds across Mount Hyjal - see the highlighted zones on the map." },

    { name = "Child of Tortolla", zone = "Mount Hyjal", fromAreas = true,
      description = "Found in several wide hunting grounds across Mount Hyjal - see the highlighted zones on the map." },

    { name = "Rustleaf Fox", zone = "Mount Hyjal", fromAreas = true,
      description = "Found in several wide hunting grounds across Mount Hyjal - see the highlighted zones on the map." },

    { name = "Bristleback Snortsnout", zone = "Shen'dralas", fromAreas = true,
      description = "Found in several wide hunting grounds across Shen'dralas - see the highlighted zones on the map." },

    { name = "Blind Screecher", zone = "Shen'dralas", fromAreas = true,
      description = "Found in several wide hunting grounds across Shen'dralas - see the highlighted zones on the map." },

    { name = "Mature Paletusk", zone = "Riverglades", fromAreas = true,
      description = "Found in several wide hunting grounds across Riverglades - see the highlighted zones on the map." },

    { name = "Slydris", zone = "Zephras Isle", fromAreas = true,
      description = "Found in several wide hunting grounds across Zephras Isle - see the highlighted zones on the map." },

    { name = "Fernfeather", zone = "Zephras Isle", fromAreas = true,
      description = "Found in several wide hunting grounds across Zephras Isle - see the highlighted zones on the map." },

    { name = "Twilight Worg", zone = "Riverglades", fromAreas = true,
      description = "Found in several wide hunting grounds across Riverglades - see the highlighted zones on the map." },

    { name = "Young Paletusk", zone = "Riverglades", fromAreas = true,
      description = "Found in several wide hunting grounds across Riverglades - see the highlighted zones on the map." },

    { name = "Sootfur", zone = "Riverglades", fromAreas = true,
      description = "Found in several wide hunting grounds across Riverglades - see the highlighted zones on the map." },

    { name = "Freshwater Crocolisk", zone = "Riverglades", fromAreas = true,
      description = "Found in several wide hunting grounds across Riverglades - see the highlighted zones on the map." },

    { name = "Wildplains Patriarch", zone = "Riverglades", fromAreas = true,
      description = "Found in several wide hunting grounds across Riverglades - see the highlighted zones on the map." },

    { name = "Wildplains Huntress", zone = "Riverglades", fromAreas = true,
      description = "Found in several wide hunting grounds across Riverglades - see the highlighted zones on the map." },

    { name = "Coyote Prowler", zone = "Riverglades", fromAreas = true,
      description = "Found in several wide hunting grounds across Riverglades - see the highlighted zones on the map." },

    { name = "Plains Coyote", zone = "Riverglades", fromAreas = true,
      description = "Found in several wide hunting grounds across Riverglades - see the highlighted zones on the map." },

    { name = "High Plains Buzzard", zone = "Riverglades", fromAreas = true,
      description = "Found in several wide hunting grounds across Riverglades - see the highlighted zones on the map." },

    { name = "Mystmane", zone = "Zephras Isle", fromAreas = true,
      description = "Found in several wide hunting grounds across Zephras Isle - see the highlighted zones on the map." },

    { name = "Elder Snow Leopard", zone = "Dun Morogh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dun Morogh - see the highlighted zones on the map." },

    { name = "Trapclaw", zone = "Riverglades", fromAreas = true,
      description = "Found in several wide hunting grounds across Riverglades - see the highlighted zones on the map." },

    { name = "Highland Spider", zone = "Wetlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Wetlands - see the highlighted zones on the map." },

    { name = "Highland Lurker", zone = "Wetlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Wetlands - see the highlighted zones on the map." },

    { name = "Highland Tortoise", zone = "Wetlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Wetlands - see the highlighted zones on the map." },

    { name = "Tainted Hyjal Owl", zone = "Mount Hyjal", fromAreas = true,
      description = "Found in several wide hunting grounds across Mount Hyjal - see the highlighted zones on the map." },

    { name = "Roosting Duskbat", zone = "Riverglades", fromAreas = true,
      description = "Found in several wide hunting grounds across Riverglades - see the highlighted zones on the map." },

    { name = "Ombassa", zone = "Riverglades", fromAreas = true,
      description = "Found in several wide hunting grounds across Riverglades - see the highlighted zones on the map." },

    { name = "Low Plains Buzzard", zone = "Riverglades", fromAreas = true,
      description = "Found in several wide hunting grounds across Riverglades - see the highlighted zones on the map." },

    { name = "Roving Tallstrider", zone = "Riverglades", fromAreas = true,
      description = "Found in several wide hunting grounds across Riverglades - see the highlighted zones on the map." },

    { name = "Ghostmaw", zone = "Riverglades", fromAreas = true,
      description = "Found in several wide hunting grounds across Riverglades - see the highlighted zones on the map." },

    { name = "Bear", zone = "Shen'dralas", fromAreas = true,
      description = "Found in several wide hunting grounds across Shen'dralas - see the highlighted zones on the map." },

    { name = "Gloomrise Hatchling", zone = "Mulgore", fromAreas = true,
      description = "Found in several wide hunting grounds across Mulgore - see the highlighted zones on the map." },

    { name = "Gloomrise Spinner", zone = "Mulgore", fromAreas = true,
      description = "Found in several wide hunting grounds across Mulgore - see the highlighted zones on the map." },

    { name = "Gloomrise Soldier", zone = "Mulgore", fromAreas = true,
      description = "Found in several wide hunting grounds across Mulgore - see the highlighted zones on the map." },

    { name = "Ridgeshade Lurker", zone = "Durotar", fromAreas = true,
      description = "Found in several wide hunting grounds across Durotar - see the highlighted zones on the map." },

    { name = "Ridgeshade Creeper", zone = "Durotar", fromAreas = true,
      description = "Found in several wide hunting grounds across Durotar - see the highlighted zones on the map." },

    { name = "Juvenile Paletusk", zone = "Riverglades", fromAreas = true,
      description = "Found in several wide hunting grounds across Riverglades - see the highlighted zones on the map." },

    { name = "Bloodtalon Matriarch", zone = "Durotar", fromAreas = true,
      description = "Found in several wide hunting grounds across Durotar - see the highlighted zones on the map." },

    { name = "Chakuyak", zone = "Mulgore", fromAreas = true,
      description = "Found in several wide hunting grounds across Mulgore - see the highlighted zones on the map." },

    { name = "Plains Prowler", zone = "Riverglades", fromAreas = true,
      description = "Found in several wide hunting grounds across Riverglades - see the highlighted zones on the map." },

    { name = "Snow Leopard Prowler", zone = "Dun Morogh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dun Morogh - see the highlighted zones on the map." },

    { name = "Kuroma", zone = "Winterspring", fromAreas = true,
      description = "Found in several wide hunting grounds across Winterspring - see the highlighted zones on the map." },

    { name = "Kamuro", zone = "Winterspring", fromAreas = true,
      description = "Found in several wide hunting grounds across Winterspring - see the highlighted zones on the map." },

    { name = "Jai'vhanel", zone = "Darkshore", fromAreas = true,
      description = "Found in several wide hunting grounds across Darkshore - see the highlighted zones on the map." },

    { name = "Venomweb Spitter", zone = "Riverglades", fromAreas = true,
      description = "Found in several wide hunting grounds across Riverglades - see the highlighted zones on the map." },

    { name = "Daggerfang", zone = "Loch Modan", fromAreas = true,
      description = "Found in several wide hunting grounds across Loch Modan - see the highlighted zones on the map." },

    { name = "Maddened Rotclaw", zone = "Wetlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Wetlands - see the highlighted zones on the map." },

    { name = "Carnage", zone = "Wetlands", fromAreas = true,
      description = "Found in several wide hunting grounds across Wetlands - see the highlighted zones on the map." },

    { name = "Befouled Webwood", zone = "Teldrassil", fromAreas = true,
      description = "Found in several wide hunting grounds across Teldrassil - see the highlighted zones on the map." },

    { name = "Enormous Crustacean", zone = "Azshara", fromAreas = true,
      description = "Found in several wide hunting grounds across Azshara - see the highlighted zones on the map." },

    { name = "Elder Daggermaw", zone = "Dustwallow Marsh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dustwallow Marsh - see the highlighted zones on the map." },

    { name = "Marsh Owl", zone = "Alterac Mountains", fromAreas = true,
      description = "Found in several wide hunting grounds across Alterac Mountains - see the highlighted zones on the map." },

    { name = "Moonstrider", zone = "Moonglade", fromAreas = true,
      description = "Found in several wide hunting grounds across Moonglade - see the highlighted zones on the map." },

    { name = "Giant Moonstrider", zone = "Moonglade", fromAreas = true,
      description = "Found in several wide hunting grounds across Moonglade - see the highlighted zones on the map." },

    { name = "Vale Screamer", zone = "Feralas", fromAreas = true,
      description = "Found in several wide hunting grounds across Feralas - see the highlighted zones on the map." },

    { name = "Coldrasp", zone = "Tirisfal Glades", fromAreas = true,
      description = "Found in several wide hunting grounds across Tirisfal Glades - see the highlighted zones on the map." },

    { name = "Nightscreech", zone = "Teldrassil", fromAreas = true,
      description = "Found in several wide hunting grounds across Teldrassil - see the highlighted zones on the map." },

    { name = "Ghostfang", zone = "Dun Morogh", fromAreas = true,
      description = "Found in several wide hunting grounds across Dun Morogh - see the highlighted zones on the map." },

    { name = "Matriarch Bristlefur", zone = "Elwynn Forest", fromAreas = true,
      description = "Found in several wide hunting grounds across Elwynn Forest - see the highlighted zones on the map." },

    { name = "Shal'ma", zone = "Durotar", fromAreas = true,
      description = "Found in several wide hunting grounds across Durotar - see the highlighted zones on the map." },

    { name = "Rabid Forest Wolf", zone = "Tirisfal Glades", fromAreas = true,
      description = "Found in several wide hunting grounds across Tirisfal Glades - see the highlighted zones on the map." },

    { name = "Krellack", zone = "Silithus", fromAreas = true,
      description = "Found in several wide hunting grounds across Silithus - see the highlighted zones on the map." },

    { name = "Thistle Cub", zone = "Darkshore", fromAreas = true,
      description = "Found in several wide hunting grounds across Darkshore - see the highlighted zones on the map." },

    { name = "Sand Crawler", zone = "Westfall", fromAreas = true, areaKey = "Sand Crawler@Westfall",
      description = "Found in several wide hunting grounds across Westfall - see the highlighted zones on the map." },

    { name = "Shore Crawler", zone = "Westfall", fromAreas = true, areaKey = "Shore Crawler@Westfall",
      description = "Found in several wide hunting grounds across Westfall - see the highlighted zones on the map." },

    { name = "Prowler", zone = "Shen'dralas", fromAreas = true, areaKey = "Prowler@Shen'dralas",
      description = "Found in several wide hunting grounds across Shen'dralas - see the highlighted zones on the map." },

    { name = "Enraged Stanley", zone = "Hillsbrad Foothills", fromAreas = true,
      description = "Found in several wide hunting grounds across Hillsbrad Foothills - see the highlighted zones on the map." },

    -- No exact point found - zone and flavor text only, no Track button.
    { name = "Ukorsbane", zone = "Durotar", fromAreas = true,
      description = "An elite spider found in Durotar. It drops Ukor's Lost Pack, an item that starts a quest." },
    { name = "Princess", zone = "Elwynn Forest", fromAreas = true,
      description = "A unique boar roaming Elwynn Forest; player reports of her exact spot don't agree closely enough to pin with confidence." },
    { name = "Prowler", zone = "Elwynn Forest", fromAreas = true,
      description = "A unique wolf roaming Elwynn Forest alongside Princess, with no single confirmed camp of its own." },
    { name = "Besseleth", zone = "Stonetalon Mountains", fromAreas = true,
      description = "A spider that spawns at one of several spots within Sishir Canyon, moving between them rather than holding one camp." },
    { name = "U'cha", zone = "Un'Goro Crater", fromAreas = true,
      description = "A gorilla found somewhere in the southeastern reaches of Un'Goro Crater, among the other gorillas there." },
    { name = "Spot", zone = "Dustwallow Marsh", fromAreas = true,
      description = "Theramore Isle's own dog, kept behind the barracks on the island's west side - not out in the marsh proper." },
    { name = "Broodmother Valraxx", zone = "Mulgore", fromAreas = true,
      description = "Found in several wide hunting grounds across Mulgore - see the highlighted zones on the map." },

    { name = "Aku'mai Fisher", zone = "Blackfathom Deeps", dungeon = true,
      description = "A turtle found inside the Blackfathom Deeps dungeon, so it can't be tracked on the world map." },
    { name = "Deviate Crocolisk", zone = "Wailing Caverns", dungeon = true,
      description = "A crocolisk found inside the Wailing Caverns dungeon, so it can't be tracked on the world map." },
    { name = "Kresh", zone = "Wailing Caverns", dungeon = true,
      description = "A turtle found in a river channel inside Wailing Caverns, past the first druids and before the crocolisks." },
}

ns.TAME_TEACHER_SPAWNS = {}
for _, r in ipairs(raw) do
    local points = { { x = r.x, y = r.y, r = r.radius } }
    if r.extraPoints then
        for _, p in ipairs(r.extraPoints) do
            points[#points + 1] = { x = p.x, y = p.y, r = p.r or r.radius }
        end
    end
    local areas
    if r.fromAreas then
        -- areaKey: a same-named creature in another zone keeps its own
        -- zones under "Name@Zone" (written by the area tool).
        areas = ns.TAME_TEACHER_AREAS and ns.TAME_TEACHER_AREAS[r.areaKey or r.name]
        points = nil
        if areas then
            points = {}
            for _, a in ipairs(areas) do points[#points + 1] = { x = a.cx, y = a.cy } end
        end
    elseif not r.x then
        points = nil
    end
    ns.TAME_TEACHER_SPAWNS[#ns.TAME_TEACHER_SPAWNS + 1] = {
        name = r.name,
        zone = r.zone,
        mapID = ns.ZONE_MAP_IDS and ns.ZONE_MAP_IDS[r.zone] or nil,
        points = points,
        areas = areas, -- polygon highlight textures (one per point), or nil -> circle fallback
        description = r.description,
        isDungeon = r.dungeon or nil,
    }
end
