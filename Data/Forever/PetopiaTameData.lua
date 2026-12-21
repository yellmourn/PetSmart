local ADDON_NAME, ns = ...
-- Forever data: only loads on the WoW: Forever client (see Core/Client.lua).
if not ns.IS_FOREVER then return end

--------------------------------------------------------------------------
-- Vanilla-only tameable-creature data, transcribed directly from
-- Petopia Classic (https://www.wow-petopia.com/classic/abilities.php),
-- fetched 2026-09-29, with the teacher pets Petopia Forever
-- (wow-petopia.com/forever/abilities.php) listed on 2026-11-03 added. This is the sole source of tameable-creature/
-- zone/level data for the addon (no generated/TBC-sourced mob file is
-- used), keyed directly by ability key and rank number so it needs no
-- separate DB-builder function.
--
-- The "screech" entries below only list Carrion Bird sources: on
-- Forever this ability is Carrion-Bird-exclusive (renamed to
-- Demoralizing Screech - see Data\PetAbilitiesData.lua), whereas
-- Petopia's page covers the old shared Carrion Bird/Bat/Owl version;
-- non-Carrion-Bird entries were removed accordingly.
--
-- ns.PETOPIA_TAME_MOBS[abilityKey][rankNumber] = {
--     { name, family, levels, zone }, ...
-- }
--------------------------------------------------------------------------

ns.PETOPIA_TAME_MOBS = {

    bite = {
        [1] = {
            {"Juvenile Vuldren","Fox","1","Zephras Isle"},
            {"Ragged Scavenger","Wolf","2-3","Tirisfal Glades"},
            {"Night Web Spider","Spider","3-4","Tirisfal Glades"},
            {"Prairie Wolf","Wolf","5-6","Mulgore"},
            {"Night Web Matriarch","Spider","5","Tirisfal Glades"},
            {"Githyiss the Vile","Spider","5","Teldrassil"},
            {"Forest Spider","Spider","5-6","Elwynn Forest"},
            {"Vuldren","Fox","6","Zephras Isle"},
            {"Snow Tracker Wolf","Wolf","6-7","Dun Morogh"},
            {"Slydris","Fox","6","Zephras Isle"},
            {"Prairie Stalker","Wolf","7-8","Mulgore"},
            {"Gray Forest Wolf","Wolf","7-8","Elwynn Forest"},
            {"Webwood Venomfang","Spider","7-8","Teldrassil"},
            {"Winter Wolf","Wolf","7-8","Dun Morogh"},
            {"Ukorsbane","Spider","8 Elite","Durotar"},
            {"Dreadmaw Crocolisk","Crocolisk","9-11","Durotar"},
            {"Mother Fang","Spider","7-10","Elwynn Forest"},
        },
        [2] = {
            {"Vulgara the Insatiable","Fox","8","Zephras Isle"},
            {"Starving Winter Wolf","Wolf","8-9","Dun Morogh"},
            {"Webwood Silkspinner","Spider","8-9","Teldrassil"},
            {"Prowler","Wolf","9-10","Elwynn Forest"},
            {"Vicious Night Web Spider","Spider","9-10","Tirisfal Glades"},
            {"Prairie Wolf Alpha","Wolf","9-10","Mulgore"},
            {"Bloodtalon Matriarch","Raptor","9","Durotar"},
            {"Forest Lurker","Spider","10-11","Loch Modan"},
            {"Coyote","Wolf","10-11","Westfall"},
            {"Giant Webwood Spider","Spider","10-11","Teldrassil"},
            {"Worg","Wolf","10-11","Silverpine Forest"},
            {"Timber","Wolf","10","Dun Morogh"},
            {"Vuldren Alpha","Fox","10","Zephras Isle"},
            {"Fernfeather","Tallstrider","10","Zephras Isle"},
            {"Coyote Packleader","Wolf","11-12","Westfall"},
            {"Lady Sathrah","Spider","12","Teldrassil"},
            {"Sri'skulk","Spider","13","Tirisfal Glades"},
            {"Loch Crocolisk","Crocolisk","14-15","Loch Modan"},
            {"Tarantula","Spider","15-16","Redridge Mountains"},
            {"Oasis Snapjaw","Turtle","15-16","The Barrens"},
            {"Daggerfang","Crocolisk","15","Loch Modan"},
            {"Kackle","Crocolisk","15-16","Loch Modan"},
        },
        [3] = {
            {"Bloodsnout Worg","Wolf","16-17","Silverpine Forest"},
            {"Deepmoss Creeper","Spider","16-17","Stonetalon Mountains"},
            {"Wood Lurker","Spider","17-18","Loch Modan"},
            {"Deviate Crocolisk","Crocolisk","18-19","Wailing Caverns (Dungeon)"},
            {"Greater Tarantula","Spider","19-20","Redridge Mountains"},
            {"Ghostpaw Runner","Wolf","19-20","Ashenvale"},
            {"Deepmoss Webspinner","Spider","19-20","Stonetalon Mountains"},
            {"Shanda the Spinner","Spider","19","Loch Modan"},
            {"Kresh","Turtle","20","Wailing Caverns (Dungeon)"},
            {"Forest Moss Creeper","Spider","20-21","Hillsbrad Foothills"},
            {"Strider Clutchmother","Tallstrider","20","Darkshore"},
            {"Besseleth","Spider","21","Stonetalon Mountains"},
            {"Green Recluse","Spider","21-22","Duskwood"},
            {"Large Loch Crocolisk","Crocolisk","22","Loch Modan"},
            {"Chatter","Spider","23","Redridge Mountains"},
            {"Lupos","Wolf","23","Duskwood"},
            {"Aku'mai Fisher","Turtle","23-24","Blackfathom Deeps (Dungeon)"},
            {"Creepthess","Spider","24","Hillsbrad Foothills"},
        },
        [4] = {
            {"Leech Widow","Spider","24","Wetlands"},
            {"Giant Moss Creeper","Spider","24-25","Hillsbrad Foothills"},
            {"Black Ravager","Wolf","24-25","Duskwood"},
            {"Ghamoo-ra","Turtle","25","Blackfathom Deeps (Dungeon)"},
            {"Giant Wetlands Crocolisk","Crocolisk","25-26","Wetlands"},
            {"Black Ravager Mastiff","Wolf","25-26","Duskwood"},
            {"Highland Tortoise","Turtle","26","Wetlands"},
            {"Elder Moss Creeper","Spider","26-27","Hillsbrad Foothills"},
            {"Aku'mai Snapjaw","Turtle","26-27","Blackfathom Deeps (Dungeon)"},
            {"Naraxis","Spider","27","Duskwood"},
            {"Ghostpaw Alpha","Wolf","27-28","Ashenvale"},
            {"Highland Spider","Spider","27-28","Wetlands"},
            {"Wildthorn Lurker","Spider","28-29","Ashenvale"},
            {"Highland Lurker","Spider","28-29","Wetlands"},
            {"Snapjaw","Turtle","30-31","Hillsbrad Foothills"},
            {"Cranky Benj","Turtle","32","Alterac Mountains"},
        },
        [5] = {
            {"Plains Creeper","Spider","32-33","Arathi Highlands"},
            {"Juvenile Paletusk","Boar","33-34","Riverglades"},
            {"Sparkleshell Snapper","Turtle","34-35","Thousand Needles"},
            {"Giggler","Hyena","34","Desolace"},
            {"Crag Coyote","Wolf","35-36","Badlands"},
            {"Drywallow Crocolisk","Crocolisk","35-36","Dustwallow Marsh"},
            {"Giant Plains Creeper","Spider","35-36","Arathi Highlands"},
            {"Darkfang Spider","Spider","35-36","Dustwallow Marsh"},
            {"Mudrock Tortoise","Turtle","36-37","Dustwallow Marsh"},
            {"Darkfang Lurker","Spider","36-37","Dustwallow Marsh"},
            {"Plains Coyote","Wolf","36-37","Riverglades"},
            {"Coyote Prowler","Wolf","36-37","Riverglades"},
            {"Drywallow Snapper","Crocolisk","37-38","Dustwallow Marsh"},
            {"Mottled Drywallow Crocolisk","Crocolisk","38-39","Dustwallow Marsh"},
            {"Darkfang Creeper","Spider","38-39","Dustwallow Marsh"},
            {"Sootfur","Wolf","38","Riverglades"},
            {"Barnabus","Wolf","38","Badlands"},
            {"Plains Prowler","Wolf","39-40","Riverglades"},
        },
        [6] = {
            {"Ripscale","Crocolisk","39","Dustwallow Marsh"},
            {"Drywallow Daggermaw","Crocolisk","40-41","Dustwallow Marsh"},
            {"Longtooth Runner","Wolf","40-41","Feralas"},
            {"Deathstrike Tarantula","Spider","40-41","Swamp of Sorrows"},
            {"Sawtooth Snapper","Crocolisk","41-42","Swamp of Sorrows"},
            {"Mudrock Snapjaw","Turtle","41-42","Dustwallow Marsh"},
            {"Old Cliff Jumper","Wolf","42","The Hinterlands"},
            {"Snarler","Wolf","42","Feralas"},
            {"Ghostmaw","Crocolisk","42","Riverglades"},
            {"Krek the Noxious","Turtle","42","Riverglades"},
            {"Witherbark Broodguard","Spider","44-45","The Hinterlands"},
            {"Deadmire","Crocolisk","45","Dustwallow Marsh"},
            {"Timberweb Recluse","Spider","47-48","Azshara"},
            {"Felpaw Wolf","Wolf","47-48","Felwood"},
            {"Death Howl","Wolf","49","Felwood"},
        },
        [7] = {
            {"Rekk'tilac","Spider","48","Searing Gorge"},
            {"Saltwater Snapjaw","Turtle","49-50","The Hinterlands"},
            {"Cave Creeper","Spider","50-52","Blackrock Depths (Dungeon)"},
            {"Sewer Beast","Crocolisk","50","Stormwind City"},
            {"Vilebranch Raiding Wolf","Wolf","50-51","The Hinterlands"},
            {"Felpaw Ravager","Wolf","51-52","Felwood"},
            {"Ironback","Turtle","51","The Hinterlands"},
            {"Uhk'loc","Gorilla","52-53","Un'Goro Crater"},
            {"Diseased Wolf","Wolf","53-54","Western Plaguelands"},
            {"Plague Lurker","Spider","54-55","Western Plaguelands"},
            {"Child of Tortolla","Turtle","57-58","Mount Hyjal"},
        },
        [8] = {
            {"Bloodaxe Worg","Wolf","56-57","Blackrock Spire (Dungeon)"},
            {"Ghostfang Alpha","Wolf","56-57","Mount Hyjal"},
            {"Old Rusthowl","Wolf","57-58","Mount Hyjal"},
            {"Rabid Shardtooth","Bear","59-60","Winterspring"},
            {"Giant Moonstrider","Tallstrider","60","Moonglade"},
        },
    },

    charge = {
        [1] = {
            {"Young Thistle Boar","Boar","1-2","Teldrassil"},
            {"Mottled Boar","Boar","1-2","Durotar"},
            {"Thistle Boar","Boar","2-3","Teldrassil"},
            {"Battleboar","Boar","3-4","Mulgore"},
            {"Small Crag Boar","Boar","3","Dun Morogh"},
            {"Bristleback Battleboar","Boar","4-5","Mulgore"},
            {"Crag Boar","Boar","5-6","Dun Morogh"},
            {"Dire Mottled Boar","Boar","6-7","Durotar"},
            {"Large Crag Boar","Boar","6-7","Dun Morogh"},
            {"Porcine Entourage","Boar","7","Elwynn Forest"},
            {"Elder Crag Boar","Boar","7-8","Dun Morogh"},
            {"Rockhide Boar","Boar","7-8","Elwynn Forest"},
            {"Stonetusk Boar","Boar","5-6","Elwynn Forest"},
            {"Elder Mottled Boar","Boar","8-9","Durotar"},
            {"Princess","Boar","9","Elwynn Forest"},
            {"Scarred Crag Boar","Boar","9-10","Dun Morogh"},
            {"Corrupted Mottled Boar","Boar","10-11","Durotar"},
            {"Longsnout","Boar","10-11","Elwynn Forest"},
            {"Mountain Boar","Boar","10-11","Loch Modan"},
        },
        [2] = {
            {"Young Goretusk","Boar","12-13","Westfall"},
            {"Goretusk","Boar","14-15","Westfall"},
            {"Mangy Mountain Boar","Boar","14-15","Loch Modan"},
            {"Elder Mountain Boar","Boar","16-17","Loch Modan"},
            {"Great Goretusk","Boar","16-17","Redridge Mountains / Westfall"},
        },
        [3] = {
            {"Bellygrub","Boar","24","Redridge Mountains"},
            {"Agam'ar","Boar","24-25","Razorfen Kraul (Dungeon)"},
            {"Raging Agam'ar","Boar","25-26","Razorfen Kraul (Dungeon)"},
            {"Rotting Agam'ar","Boar","28","Razorfen Kraul (Dungeon)"},
        },
        -- [4] intentionally omitted: "No known training source" per Petopia
        [4] = {
            {"Young Paletusk","Boar","36-37","Riverglades"},
            {"Mature Paletusk","Boar","38-39","Riverglades"},
        },
        [5] = {
            {"Ashmane Boar","Boar","48-49","Blasted Lands"},
            {"Grunter","Boar","50","Blasted Lands"},
        },
        [6] = {
            {"Plagued Swine","Boar","60","Eastern Plaguelands"},
        },
    },

    claw = {
        [1] = {
            {"Scrawny Ursera","Bear","3-4","Zephras Isle"},
            {"Scorpid Worker","Scorpid","3","Durotar"},
            {"Sarkoth","Scorpid","4","Durotar"},
            {"Ursera Scavenger","Bear","4","Zephras Isle"},
            {"Urs'anah","Bear","5","Zephras Isle"},
            {"Pygmy Surf Crawler","Crab","5-6","Durotar"},
            {"Strigid Owl","Bird of Prey","5-6","Teldrassil"},
            {"Ice Claw Bear","Bear","7-8","Dun Morogh"},
            {"Highlands Ursera","Bear","7-8","Zephras Isle"},
            {"Black Bear","Bear","7","Dun Morogh"},
            {"Swoop","Carrion Bird","7-9","Mulgore"},
        },
        [2] = {
            {"Windsong Crawler","Crab","8-9","Zephras Isle"},
            {"Young Forest Bear","Bear","8-9","Elwynn Forest"},
            {"Strigid Hunter","Bird of Prey","8-9","Teldrassil"},
            {"Encrusted Surf Crawler","Crab","9-10","Durotar"},
            {"Venomtail Scorpid","Scorpid","9-10","Durotar"},
            {"Matriarch Bristlefur","Bear","10","Elwynn Forest"},
            {"Shadowgale Ursera","Bear","10-11","Zephras Isle"},
            {"Ghostfang","Cat","10","Dun Morogh"},
            {"Mangeclaw","Bear","11","Dun Morogh"},
            {"Death Flayer","Scorpid","11","Durotar"},
            {"Ferocious Grizzled Bear","Bear","11-12","Silverpine Forest"},
            {"Thistle Bear","Bear","11-12","Darkshore"},
            {"Bjarn","Bear","12","Dun Morogh"},
            {"Elmpaw","Bear","12","Elwynn Forest"},
            {"Tide Crawler","Crab","12-14","Darkshore"},
        },
        [3] = {
            {"Black Bear Patriarch","Bear","16-17","Loch Modan"},
            {"Shore Crawler","Crab","17-18","Westfall"},
            {"Den Mother","Bear","18-19","Darkshore"},
            {"Ghost Saber","Cat","19-20","Darkshore"},
            {"Clattering Crawler","Crab","19-20","Ashenvale"},
            {"Ol' Sooty","Bear","20","Loch Modan"},
            {"Gray Bear","Bear","21-22","Hillsbrad Foothills"},
            {"Ashenvale Bear","Bear","21-22","Ashenvale"},
            {"Skittering Crustacean","Crab","22-25","Blackfathom Deeps (Dungeon)"},
            {"Snapping Crustacean","Crab","23-25","Blackfathom Deeps (Dungeon)"},
        },
        [4] = {
            {"Elder Ashenvale Bear","Bear","25-26","Ashenvale"},
            {"Barbed Crustacean","Crab","25-26","Blackfathom Deeps (Dungeon)"},
            {"Scorpashi Snapper","Scorpid","30-31","Desolace"},
            {"Scorpid Reaver","Scorpid","31-32","Thousand Needles"},
        },
        [5] = {
            {"Scorpashi Lasher","Scorpid","34-35","Desolace"},
            {"Vile Sting","Scorpid","35","Thousand Needles"},
            {"Chasm Crawler","Crab","36-37","The Drowned City (Dungeon)"},
            {"Low Plains Buzzard","Carrion Bird","37-38","Riverglades"},
            {"High Plains Buzzard","Carrion Bird","38-39","Riverglades"},
            {"Venomlash Scorpid","Scorpid","39-40","Uldaman (Dungeon)"},
        },
        [6] = {
            {"Scorpid Hunter","Scorpid","40-41","Tanaris"},
            {"Silt Crawler","Crab","40-41","Swamp of Sorrows"},
            {"Ironfur Bear","Bear","41-42","Feralas"},
            {"King Bangalash","Cat","43","Stranglethorn Vale"},
            {"Old Grizzlegut","Bear","43","Feralas"},
            {"Monstrous Crawler","Crab","43-44","Swamp of Sorrows"},
        },
        [7] = {
            {"Ironfur Patriarch","Bear","48-49","Feralas"},
            {"Angerclaw Mauler","Bear","49-50","Felwood"},
            {"Mongress","Bear","50","Felwood"},
            {"Ironbeak Hunter","Bird of Prey","50-51","Felwood"},
            {"Shardtooth Bear","Bear","53-54","Winterspring"},
            {"Clack the Reaver","Scorpid","53","Blasted Lands"},
            {"Deathlash Scorpid","Scorpid","54-55","Burning Steppes"},
            {"Diseased Grizzly","Bear","55-56","Western Plaguelands"},
        },
        [8] = {
            {"Ursius","Bear","56","Winterspring"},
            {"Winterspring Screecher","Bird of Prey","57-59","Winterspring"},
            {"Elder Shardtooth","Bear","57-58","Winterspring"},
            {"Kamuro","Bear","59","Winterspring"},
            {"Kuroma","Bear","59","Winterspring"},
        },
    },

    cower = {
        [1] = {
            {"Prideclaw","Cat","5-6","Zephras Isle"},
            {"Nightsaber","Cat","5-6","Teldrassil"},
            {"Juvenile Snow Leopard","Cat","5-6","Dun Morogh"},
            {"Greater Duskbat","Bat","6-7","Tirisfal Glades"},
            {"Flatland Cougar","Cat","7-8","Mulgore"},
            {"Durotar Tiger","Cat","7-8","Durotar"},
            {"Shriekling Fledgling","Bird of Prey","8-9","Zephras Isle"},
            {"Elder Plainstrider","Tallstrider","8-9","Mulgore"},
            {"Shal'ma","Cat","9","Durotar"},
            {"Mazzranache","Tallstrider","9","Mulgore"},
            {"Moonstalker Runt","Cat","10-17","Darkshore"},
            {"Foreststrider Fledgling","Tallstrider","11-13","Darkshore"},
            {"Fleeting Plainstrider","Tallstrider","12-13","The Barrens"},
        },
        [2] = {
            {"Ornery Plainstrider","Tallstrider","16-17","The Barrens"},
            {"Giant Foreststrider","Tallstrider","17-19","Darkshore"},
            {"Moonstalker Sire","Cat","17-18","Darkshore"},
            {"Twilight Runner","Cat","23-24","Stonetalon Mountains"},
            {"Starving Mountain Lion","Cat","23-24","Hillsbrad Foothills"},
        },
        [3] = {
            {"Crag Stalker","Cat","25-26","Thousand Needles"},
            {"Feral Mountain Lion","Cat","27-28","Hillsbrad Foothills"},
            {"Kraul Bat","Bat","30-31","Razorfen Kraul (Dungeon)"},
            {"Young Panther","Cat","30-31","Stranglethorn Vale"},
            {"Young Stranglethorn Tiger","Cat","30-31","Stranglethorn Vale"},
            {"Greater Kraul Bat","Bat","32","Razorfen Kraul (Dungeon)"},
            {"Panther","Cat","32-33","Stranglethorn Vale"},
            {"Blind Hunter","Bat","32","Razorfen Kraul (Dungeon)"},
        },
        [4] = {
            {"Savannah Patriarch","Cat","15-16","The Barrens"},
            {"Ridge Stalker","Cat","36-37","Badlands"},
            {"Roving Tallstrider","Tallstrider","37-38","Riverglades"},
            {"Crazed Sandstrider","Tallstrider","37-39","Desolace"},
            {"Shrike Bat","Bat","38-39","Uldaman (Dungeon)"},
            {"Ridge Huntress","Cat","38-39","Badlands"},
            {"Wildplains Patriarch","Cat","38-39","Riverglades"},
            {"Wildplains Huntress","Cat","38-39","Riverglades"},
        },
        [5] = {
            {"Jaguero Stalker","Cat","50","Stranglethorn Vale"},
            {"Plaguebat","Bat","53-55","Eastern Plaguelands"},
            {"Noxious Plaguebat","Bat","54-56","Eastern Plaguelands"},
        },
        [6] = {
            {"Frostsaber Cub","Cat","55-56","Winterspring"},
            {"Monstrous Plaguebat","Bat","56-58","Eastern Plaguelands"},
            {"Ta'shkal","Cat","57-58","Mount Hyjal"},
        },
    },

    dash = {
        [1] = {
            {"Sandstrider","Tallstrider","30-31","Desolace"},
            {"Razormaw Matriarch","Raptor","31","Wetlands"},
            {"Kurzen War Tiger","Cat","32-33","Stranglethorn Vale"},
            {"Stranglethorn Tiger","Cat","32-33","Stranglethorn Vale"},
            {"Bonepaw Hyena","Hyena","33-35","Desolace"},
            {"Scarlet Tracking Hound","Hyena","33-34","Scarlet Monastery (Dungeon)"},
            {"Crag Coyote","Wolf","35-36","Badlands"},
            {"Spot","Wolf","35","Dustwallow Marsh"},
            {"Swamp Jaguar","Cat","36-37","Swamp of Sorrows"},
            {"Magram Bonepaw","Hyena","37-38","Desolace"},
            {"Feral Crag Coyote","Wolf","37-38","Badlands"},
            {"Broken Tooth","Cat","37","Badlands"},
            {"Sin'Dall","Cat","37","Stranglethorn Vale"},
            {"Crazed Sandstrider","Tallstrider","37-39","Desolace"},
            {"Elder Crag Coyote","Wolf","39-40","Badlands"},
        },
        [2] = {
            {"Longtooth Runner","Wolf","40-41","Feralas"},
            {"Ridge Stalker Patriarch","Cat","40-41","Badlands"},
            {"Bhag'thera","Cat","40","Stranglethorn Vale"},
            {"Starving Blisterpaw","Hyena","41-42","Tanaris"},
            {"Ombassa","Cat","41","Riverglades"},
            {"Rabid Crag Coyote","Wolf","42-43","Badlands"},
            {"Old Cliff Jumper","Wolf","42","The Hinterlands"},
            {"Elder Shadowmaw Panther","Cat","42-43","Stranglethorn Vale"},
            {"Murderous Blisterpaw","Hyena","43","Tanaris"},
            {"Blisterpaw Hyena","Hyena","44-45","Tanaris"},
            {"Silvermane Stalker","Wolf","47-48","The Hinterlands"},
            {"Rabid Blisterpaw","Hyena","47-48","Tanaris"},
            {"Nightsaber Guardian","Cat","57-59","Mount Hyjal"},
        },
        [3] = {
            {"Vilebranch Raiding Wolf","Wolf","50-51","The Hinterlands"},
            {"Grunter","Boar","50","Blasted Lands"},
            {"Ravage","Hyena","51","Blasted Lands"},
            {"Scarshield Worg","Wolf","53-54","Blackrock Spire (Dungeon)"},
            {"Blackrock Worg","Wolf","54-55","Burning Steppes"},
            {"Bloodaxe Worg","Wolf","56-57","Blackrock Spire (Dungeon)"},
            {"Rak'Shiri","Cat","57","Winterspring"},
            {"Frostsaber Huntress","Cat","58-59","Winterspring"},
            {"Frostsaber Stalker","Cat","59-60","Winterspring"},
            {"Zulian Panther","Cat","60","Zul'Gurub (Raid)"},
        },
    },

    dive = {
        [1] = {
            {"Kraul Bat","Bat","30-31","Razorfen Kraul (Dungeon)"},
            {"Young Mesa Buzzard","Carrion Bird","31-32","Arathi Highlands"},
            {"Greater Kraul Bat","Bat","32","Razorfen Kraul (Dungeon)"},
            {"Blind Hunter","Bat","32","Razorfen Kraul (Dungeon)"},
            {"Mesa Buzzard","Carrion Bird","34-35","Arathi Highlands"},
            {"Wayward Buzzard","Carrion Bird","35-37","Badlands"},
            {"Dread Flyer","Carrion Bird","36-37","Desolace"},
            {"Shrike Bat","Bat","38-39","Uldaman (Dungeon)"},
        },
        [2] = {
            {"Vale Screecher","Wind Serpent","41-43","Feralas"},
            {"Roc","Carrion Bird","41-43","Tanaris"},
            {"Fire Roc","Carrion Bird","43-45","Tanaris"},
            {"Zopilote","Carrion Bird","43","Tanaris"},
            {"Rogue Vale Screecher","Wind Serpent","44-46","Feralas"},
            {"Greater Firebird","Carrion Bird","46","Tanaris"},
            {"Searing Roc","Carrion Bird","47-49","Tanaris"},
            {"Ironbeak Owl","Bird of Prey","48-49","Felwood"},
            {"Arash-ethis","Wind Serpent","49","Feralas"},
        },
        [3] = {
            {"Carrion Vulture","Carrion Bird","50-52","Western Plaguelands"},
            {"Ironbeak Hunter","Bird of Prey","50-51","Felwood"},
            {"Dark Screecher","Bat","50-52","Blackrock Depths (Dungeon)"},
            {"Spawn of Hakkar","Wind Serpent","50-51","The Temple of Atal'Hakkar (Dungeon)"},
            {"Spiteflayer","Carrion Bird","52","Blasted Lands"},
            {"Ironbeak Screecher","Bird of Prey","52-53","Felwood"},
            {"Plaguebat","Bat","53-55","Eastern Plaguelands"},
            {"Winterspring Owl","Bird of Prey","54-56","Winterspring"},
            {"Zaricotl","Carrion Bird","55-56","Badlands"},
            {"Plaguewing Vulture","Carrion Bird","56-58","Western Plaguelands"},
            {"Vale Screamer","Wind Serpent","60","Feralas"},
        },
    },

    dustcloud = {
        [1] = {
            {"Galestrider","Tallstrider","5-6","Zephras Isle"},
            {"Ornery Galestrider","Tallstrider","8-9","Zephras Isle"},
            {"Fleeting Plainstrider","Tallstrider","12-13","The Barrens"},
            {"Foreststrider","Tallstrider","14-16","Darkshore"},
            {"Strider Clutchmother","Tallstrider","20","Darkshore"},
        },
        [2] = {
            {"Sandstrider","Tallstrider","30-31","Desolace"},
        },
        [3] = {
            {"Roving Tallstrider","Tallstrider","37-38","Riverglades"},
            {"Crazed Sandstrider","Tallstrider","37-39","Desolace"},
        },
        [4] = {
            {"Moonstrider","Tallstrider","56-57","Moonglade"},
        },
        [5] = {
            {"Giant Moonstrider","Tallstrider","60","Moonglade"},
        },
    },

    furioushowl = {
        [1] = {
            -- Prairie Wolf Alpha (Mulgore) removed as a Furious Howl 1 teacher for now (it doesn't
            -- teach it on Forever). Its spawn/area data is kept in case that's a bug and it returns:
            -- {"Prairie Wolf Alpha","Wolf","9-10","Mulgore"},
            {"Worg","Wolf","10-11","Silverpine Forest"},
            {"Coyote Packleader","Wolf","11-12","Westfall"},
            {"Coldrasp","Wolf","12","Tirisfal Glades"},
            {"Gorefang","Wolf","13","Silverpine Forest"},
            {"Mist Howler","Wolf","22","Ashenvale"},
        },
        [2] = {
            {"Black Ravager Mastiff","Wolf","25-26","Duskwood"},
            {"Ghostpaw Alpha","Wolf","27-28","Ashenvale"},
            {"Elder Crag Coyote","Wolf","39-40","Badlands"},
            {"Longtooth Howler","Wolf","43-44","Feralas"},
            {"Silvermane Howler","Wolf","45-46","The Hinterlands"},
        },
        [3] = {
            {"Longtooth Runner","Wolf","40-41","Feralas"},
            {"Snarler","Wolf","42","Feralas"},
            {"Silvermane Wolf","Wolf","43-44","The Hinterlands"},
            {"Felpaw Wolf","Wolf","47-48","Felwood"},
            {"Death Howl","Wolf","49","Felwood"},
        },
        [4] = {
            {"Bloodaxe Worg","Wolf","56-57","Blackrock Spire (Dungeon)"},
            {"Ghostfang Alpha","Wolf","56-57","Mount Hyjal"},
            {"Old Rusthowl","Wolf","57-58","Mount Hyjal"},
        },
    },

    -- Rank 1 intentionally omitted: Petopia lists it as "No known training source"
    lightningbreath = {
        [2] = {
            {"Deviate Coiler","Wind Serpent","15-16","The Barrens"},
            {"Deviate Stinglash","Wind Serpent","16-17","The Barrens"},
            {"Thunderhawk Hatchling","Wind Serpent","18-20","The Barrens"},
            {"Thunderhawk Cloudscraper","Wind Serpent","20-22","The Barrens"},
            {"Deviate Dreadfang","Wind Serpent","20-21","Wailing Caverns (Dungeon)"},
            {"Deviate Venomwing","Wind Serpent","20-21","Wailing Caverns (Dungeon)"},
            {"Greater Thunderhawk","Wind Serpent","23-24","The Barrens"},
        },
        [3] = {
            {"Washte Pawne","Wind Serpent","25","The Barrens"},
            {"Cloud Serpent","Wind Serpent","25-26","Thousand Needles"},
            {"Azzere the Skyblade","Wind Serpent","25","The Barrens"},
            {"Venomous Cloud Serpent","Wind Serpent","26-28","Thousand Needles"},
            {"Elder Cloud Serpent","Wind Serpent","27-29","Thousand Needles"},
        },
        [4] = {
            {"Vale Screecher","Wind Serpent","41-43","Feralas"},
            {"Rogue Vale Screecher","Wind Serpent","44-46","Feralas"},
        },
        [5] = {
            {"Mirrorscale","Wind Serpent","48","Feralas"},
            {"Hakkari Sapper","Wind Serpent","49-50","The Temple of Atal'Hakkar (Dungeon)"},
            {"Hakkari Frostwing","Wind Serpent","49-50","The Temple of Atal'Hakkar (Dungeon)"},
            {"Arash-ethis","Wind Serpent","49","Feralas"},
            {"Spawn of Hakkar","Wind Serpent","50-51","The Temple of Atal'Hakkar (Dungeon)"},
        },
        [6] = {
            {"Son of Hakkar","Wind Serpent","60","Zul'Gurub (Raid)"},
            {"Vale Screamer","Wind Serpent","60","Feralas"},
        },
    },

    prowl = {
        [1] = {
            {"Mountain Lion","Cat","32-33","Alterac Mountains"},
            {"Ridge Stalker","Cat","36-37","Badlands"},
            {"Shadowmaw Panther","Cat","37-38","Stranglethorn Vale"},
            {"Shadow Panther","Cat","39-40","Swamp of Sorrows"},
        },
        [2] = {
            {"Ridge Stalker Patriarch","Cat","40-41","Badlands"},
            {"Elder Shadowmaw Panther","Cat","42-43","Stranglethorn Vale"},
            {"King Bangalash","Cat","43","Stranglethorn Vale"},
            {"Nightsaber Guardian","Cat","57-59","Mount Hyjal"},
        },
        [3] = {
            {"Jaguero Stalker","Cat","50","Stranglethorn Vale"},
            {"Ta'shkal","Cat","57-58","Mount Hyjal"},
            {"Frostsaber Stalker","Cat","59-60","Winterspring"},
        },
    },

    -- Savage Rend is otherwise Raptor-only (see PetAbilitiesData.lua), but
    -- Forever's own data lists a Bear and Birds of Prey teaching it too -
    -- transcribed as-is from the source spreadsheet rather than treated as
    -- an error, since this table is informational "where to find a
    -- teacher" data, independent of the ability's own family-eligibility
    -- list.
    savagerend = {
        [1] = {
            {"Shadowgale Shriekling","Bird of Prey","10-11","Zephras Isle"},
            {"Sunscale Screecher","Raptor","13-15","The Barrens"},
        },
        [2] = {
            {"Highland Raptor","Raptor","23-24","Wetlands"},
            {"Highland Lashtail","Raptor","24-25","Wetlands"},
            {"Mottled Screecher","Raptor","24-25","Wetlands"},
            {"Mottled Scytheclaw","Raptor","25-26","Wetlands"},
            {"Highland Scytheclaw","Raptor","25-26","Wetlands"},
            {"Mottled Razormaw","Raptor","26-27","Wetlands"},
            {"Thicket Lurker","Raptor","27","Excavation Site: Wetlands (Dungeon)"},
            {"Highland Razormaw","Raptor","27-28","Wetlands"},
            {"Elder Razormaw","Raptor","29","Wetlands"},
            {"Young Stranglethorn Raptor","Raptor","30-31","Stranglethorn Vale"},
            {"Razormaw Matriarch","Raptor","31","Wetlands"},
            {"Stranglethorn Raptor","Raptor","33-34","Stranglethorn Vale"},
            {"Young Lashtail Raptor","Raptor","33-34","Stranglethorn Vale"},
        },
        [3] = {
            {"Highland Fleshstalker","Raptor","36-37","Arathi Highlands"},
            {"Bloodfen Screecher","Raptor","36-37","Dustwallow Marsh"},
            {"Young Jungle Stalker","Raptor","36-37","Stranglethorn Vale"},
            {"Bloodfen Scytheclaw","Raptor","37-38","Dustwallow Marsh"},
            {"Bloodfen Razormaw","Raptor","39-40","Dustwallow Marsh"},
            {"Jungle Stalker","Raptor","40-41","Stranglethorn Vale"},
            {"Bloodfen Lashtail","Raptor","40-41","Dustwallow Marsh"},
        },
        [4] = {
            {"Ravasaur Matriarch","Raptor","59-60","The Shaper's Terrace (Dungeon)"},
            {"Ironhide Ravasaur","Raptor","59-60","The Shaper's Terrace (Dungeon)"},
        },
        [5] = {
            {"Venomhide Ravasaur","Raptor","50-51","Un'Goro Crater"},
            {"Ravasaur Stalker","Raptor","58-60","The Shaper's Terrace (Dungeon)"},
            {"Ravasaur Juvenile","Raptor","59-60","The Shaper's Terrace (Dungeon)"},
            {"Ravasaur Hunter","Raptor","60-61","The Shaper's Terrace (Dungeon)"},
        },
    },

    scorpidpoison = {
        [1] = {
            {"Venomtail Scorpid","Scorpid","9-10","Durotar"},
            {"Corrupted Scorpid","Scorpid","10-11","Durotar"},
            {"Death Flayer","Scorpid","11","Durotar"},
            {"Silithid Creeper","Scorpid","20-21","The Barrens"},
            {"Silithid Swarmer","Scorpid","21-22","The Barrens"},
        },
        [2] = {
            {"Scorpashi Snapper","Scorpid","30-31","Desolace"},
            {"Scorpid Reaver","Scorpid","31-32","Thousand Needles"},
            {"Scorpid Terror","Scorpid","33-34","Thousand Needles"},
            {"Scorpashi Lasher","Scorpid","34-35","Desolace"},
            {"Cleft Scorpid","Scorpid","35-36","Uldaman (Dungeon)"},
            {"Vile Sting","Scorpid","35","Thousand Needles"},
            {"Scorpashi Venomlash","Scorpid","38-39","Desolace"},
        },
        [3] = {
            {"Scorpid Hunter","Scorpid","40-41","Tanaris"},
            {"Deadly Cleft Scorpid","Scorpid","42-43","Uldaman (Dungeon)"},
            {"Scorpid Tail Lasher","Scorpid","43-44","Tanaris"},
            {"Scorpid Duneburrower","Scorpid","46-47","Tanaris"},
            {"Scorpid Dunestalker","Scorpid","46-47","Tanaris"},
            {"Scorpok Stinger","Scorpid","50-51","Blasted Lands"},
            {"Deep Stinger","Scorpid","50-52","Blackrock Depths (Dungeon)"},
            {"Venomtip Scorpid","Scorpid","52-53","Burning Steppes"},
            {"Deathlash Scorpid","Scorpid","54-55","Burning Steppes"},
            {"Stonelash Scorpid","Scorpid","54-55","Silithus"},
        },
        [4] = {
            {"Krellack","Scorpid","56","Silithus"},
            {"Stonelash Pincer","Scorpid","56","Silithus"},
            {"Firetail Scorpid","Scorpid","56-57","Burning Steppes"},
            {"Stonelash Flayer","Scorpid","57-58","Silithus"},
        },
    },

    sonicblast = {
        [1] = {
            {"Ressan the Needler","Bat","11-12","Tirisfal Glades"},
            {"Foothills Duskbat","Bat","12-13","Silverpine Forest"},
            {"Blood Seeker","Bat","23-24","Shadowfang Keep (Dungeon)"},
        },
        [2] = {
            {"Bloodwing Bat","Bat","24-26","Hillsbrad Foothills"},
        },
        [3] = {
            {"Roosting Duskbat","Bat","37-38","Riverglades"},
            {"Shrike Bat","Bat","38-39","Uldaman (Dungeon)"},
        },
        [4] = {
            {"Blind Screecher","Bat","41-42","Shen'dralas"},
            {"Plaguebat","Bat","53-55","Eastern Plaguelands"},
        },
        [5] = {
            {"Gargantuan Plaguebat","Bat","60","Eastern Plaguelands"},
        },
    },

    -- Demoralizing Screech (renamed from Screech, Carrion-Bird-exclusive
    -- on Forever): non-Carrion-Bird sources from Petopia's shared-Screech
    -- page removed. No Carrion Bird source is recorded for rank 4.
    screech = {
        [1] = {
            {"Taloned Swoop","Carrion Bird","8-10","Mulgore"},
            {"Young Fleshripper","Carrion Bird","10-11","Westfall"},
            {"Lord Condar","Carrion Bird","15-16","Loch Modan"},
            {"Greater Fleshripper","Carrion Bird","16-17","Westfall"},
        },
        [2] = {
            {"Salt Flats Vulture","Carrion Bird","32-34","Thousand Needles"},
            {"Dread Ripper","Carrion Bird","39-40","Desolace"},
            {"Gharrik","Carrion Bird","40","Badlands"},
            {"Zopilote","Carrion Bird","43","Tanaris"},
        },
        [3] = {
            {"Carrion Vulture","Carrion Bird","50-52","Western Plaguelands"},
        },
        [4] = {
            {"Zaricotl","Carrion Bird","55-56","Badlands"},
        },
    },

    shellshield = {
        [1] = {
            {"Kresh","Turtle","20","Wailing Caverns (Dungeon)"},
            {"Aku'mai Fisher","Turtle","23-24","Blackfathom Deeps (Dungeon)"},
            {"Ghamoo-ra","Turtle","25","Blackfathom Deeps (Dungeon)"},
            {"Aku'mai Snapjaw","Turtle","26-27","Blackfathom Deeps (Dungeon)"},
            {"Snapjaw","Turtle","30-31","Hillsbrad Foothills"},
            {"Cranky Benj","Turtle","32","Alterac Mountains"},
            {"Krek the Noxious","Turtle","42","Riverglades"},
            {"Child of Tortolla","Turtle","57-58","Mount Hyjal"},
        },
    },

    thunderstomp = {
        [1] = {
            {"Mistvale Gorilla","Gorilla","32-33","Stranglethorn Vale"},
            {"Jungle Thunderer","Gorilla","37-38","Stranglethorn Vale"},
        },
        [2] = {
            {"Elder Mistvale Gorilla","Gorilla","40-41","Stranglethorn Vale"},
            {"Groddoc Thunderer","Gorilla","49-50","Feralas"},
        },
        [3] = {
            {"Un'Goro Thunderer","Gorilla","52-53","Un'Goro Crater"},
            {"U'cha","Gorilla","55","Un'Goro Crater"},
            {"Eastgrotto Dweller","Gorilla","60","The Shaper's Terrace (Dungeon)"},
        },
    },

    -- Vuldren Alpha (Zephras Isle) does NOT teach Trickster's Dance 1.
    tricklersdance = {
        [1] = {
            {"Gray Fox","Fox","22-23","Duskwood"},
            {"Rustleaf Fox","Fox","56-57","Mount Hyjal"},
        },
    },

    dismember = {
        [1] = {
            {"Loch Crocolisk","Crocolisk","14-15","Loch Modan"},
            {"Daggerfang","Crocolisk","15","Loch Modan"},
            {"Young Wetlands Crocolisk","Crocolisk","21-22","Wetlands"},
            {"Wetlands Crocolisk","Crocolisk","23-24","Wetlands"},
        },
        [2] = {
            {"Marsh Crocolisk","Crocolisk","26","Excavation Site: Wetlands (Dungeon)"},
            {"Elder Crocolisk","Crocolisk","27","Excavation Site: Wetlands (Dungeon)"},
            {"River Crocolisk","Crocolisk","30-31","Stranglethorn Vale"},
            {"Young Sawtooth Crocolisk","Crocolisk","35-36","Swamp of Sorrows"},
            {"Saltwater Crocolisk","Crocolisk","35-36","Stranglethorn Vale"},
        },
        [3] = {
            {"Drywallow Vicejaw","Crocolisk","36-37","Dustwallow Marsh"},
            {"Hungry Crocolisk","Crocolisk","37-38","Riverglades"},
            {"Freshwater Crocolisk","Crocolisk","38-39","Riverglades"},
            {"Ghostmaw","Crocolisk","42","Riverglades"},
        },
        [4] = {
            {"Elder Daggermaw","Crocolisk","48-49","Dustwallow Marsh"},
            {"Sewer Beast","Crocolisk","50","Stormwind City"},
        },
    },

    mine = {
        [1] = {
            {"Nightscreech","Bird of Prey","10","Teldrassil"},
            {"Child of Jai'vhanel","Bird of Prey","10-12","Darkshore"},
            {"Jai'vhanel","Bird of Prey","12","Darkshore"},
        },
        [3] = {
            {"Marsh Owl","Bird of Prey","34-36","Alterac Mountains"},
        },
        [4] = {
            {"Ironbeak Owl","Bird of Prey","48-49","Felwood"},
            {"Winterspring Owl","Bird of Prey","54-56","Winterspring"},
        },
        [5] = {
            {"Tainted Hyjal Owl","Bird of Prey","55","Mount Hyjal"},
            {"Hyjal Owl","Bird of Prey","56-57","Mount Hyjal"},
            {"Winterspring Screecher","Bird of Prey","57-59","Winterspring"},
        },
    },

    pinch = {
        [1] = {
            {"Tide Crawler","Crab","12-14","Darkshore"},
            {"Sand Crawler","Crab","13-14","Westfall"},
            {"Reef Crawler","Crab","15-17","Darkshore"},
            {"Shore Crawler","Crab","17-18","Westfall"},
            {"Raging Reef Crawler","Crab","20-21","Darkshore; Ashenvale"},
        },
        [2] = {
            {"Barbed Crustacean","Crab","25-26","Blackfathom Deeps (Dungeon)"},
            {"Carrodin","Bird of Prey","25","Wetlands"},
            {"Enraged Reef Crawler","Crab","30-32","Desolace"},
        },
        [3] = {
            {"Sand Crawler","Crab","36-37","Riverglades"},
            {"Chasm Crawler","Crab","36-37","The Drowned City (Dungeon)"},
            {"Silt Crawler","Crab","40-41","Swamp of Sorrows"},
        },
        [4] = {
            {"Shore Crawler","Crab","39-40","Riverglades"},
        },
        [5] = {
            {"Methuselah Crab","Crab","60","Swamp of Sorrows"},
        },
    },

    swipe = {
        [1] = {
            {"Giant Grizzled Bear","Bear","12-13","Silverpine Forest"},
            {"Grizzled Black Bear","Bear","13-14","Loch Modan"},
            {"Mystmane","Bear","13","Zephras Isle"},
            {"Old Vicejaw","Bear","14","Silverpine Forest"},
        },
        [2] = {
            {"Elder Gray Bear","Bear","25-26","Hillsbrad Foothills"},
            {"Maddened Rotclaw","Bear","25-26","Wetlands"},
            {"Big Samras","Bear","27","Hillsbrad Foothills"},
        },
        [3] = {
            {"Ironfur Bear","Bear","41-42","Feralas"},
            {"Grizzled Ironfur Bear","Bear","44-45","Feralas"},
            {"Angerclaw Bear","Bear","47-48","Felwood"},
        },
        [4] = {
            {"Angerclaw Mauler","Bear","49-50","Felwood"},
            {"Hyjal Bear","Bear","55-56","Mount Hyjal"},
            {"Tainted Hyjal Bear","Bear","56-57","Mount Hyjal"},
        },
        [5] = {
            {"Ursius","Bear","56","Winterspring"},
            {"Rabid Shardtooth","Bear","59-60","Winterspring"},
            {"Head Scratcher","Bear","60","Mount Hyjal"},
        },
    },

    tendonrip = {
        [1] = {
            {"Kolkar Packhound","Hyena","13","The Barrens"},
            {"Hecklefang Hyena","Hyena","15-16","The Barrens"},
            {"Hecklefang Snarler","Hyena","18-19","The Barrens"},
            {"Hecklefang Stalker","Hyena","22-23","The Barrens"},
        },
        [2] = {
            {"Galak Packhound","Hyena","24","Thousand Needles"},
            {"Pesterhide Hyena","Hyena","26-27","Thousand Needles"},
            {"Pesterhide Snarler","Hyena","28-29","Thousand Needles"},
            {"Steelsnap","Hyena","30","Thousand Needles"},
            {"Scarlet Tracking Hound","Hyena","33-34","Scarlet Monastery (Dungeon)"},
            {"Giggler","Hyena","34","Desolace"},
        },
        [3] = {
            {"Rabid Bonepaw","Hyena","36-38","Desolace"},
            {"Maraudine Bonepaw","Hyena","37-38","Desolace"},
            {"Blisterpaw Hyena","Hyena","44-45","Tanaris"},
            {"Slavering Hound","Hyena","47","Alcaz Prison (Dungeon)"},
        },
        [4] = {
            {"Snickerfang Hyena","Hyena","49-50","Blasted Lands"},
        },
        [5] = {
            {"Snickerfang Matriarch","Hyena","60","Blasted Lands"},
        },
    },

    web = {
        [1] = {
            {"Moss Stalker","Spider","12-13","Silverpine Forest"},
            {"Sri'skulk","Spider","13","Tirisfal Glades"},
            {"Cliff Lurker","Spider","13-14","Loch Modan"},
            {"Mist Creeper","Spider","13-14","Silverpine Forest"},
            {"Deepmoss Hatchling","Spider","14","Stonetalon Mountains"},
            {"Deep Widow","Spider","15-16","Ruins of Lordaeron (Dungeon)"},
            {"Spider","Spider","15-16","Ruins of Lordaeron (Dungeon)"},
            {"Broodwidow","Spider","16","Ruins of Lordaeron (Dungeon)"},
            {"Deepmoss Venomspitter","Spider","17-18","Stonetalon Mountains"},
            {"Pygmy Venom Web Spider","Spider","18-19","Duskwood"},
            {"Venom Web Spider","Spider","19-20","Duskwood"},
            {"Wildthorn Stalker","Spider","20-21","Ashenvale"},
            {"Cave Stalker","Spider","21-22","Wetlands"},
            {"Leech Stalker","Spider","21-22","Wetlands"},
            {"Deepmoss Matriarch","Spider","22","Stonetalon Mountains"},
        },
        [2] = {
            {"Carrion Recluse","Spider","21-22","Duskwood"},
            {"Giant Moss Creeper","Spider","24-25","Hillsbrad Foothills"},
            {"Wildthorn Venomspitter","Spider","24-25","Ashenvale"},
            {"Black Widow Hatchling","Spider","24-25","Duskwood"},
            {"Highland Lurker","Spider","28-29","Wetlands"},
        },
        [3] = {
            {"Sorrow Spinner","Spider","36-37","Swamp of Sorrows"},
            {"Darkmist Recluse","Spider","36-37","Dustwallow Marsh"},
            {"Darkfang Venomspitter","Spider","37-38","Dustwallow Marsh"},
            {"Venomweb Spitter","Spider","37-38","Riverglades"},
            {"Darkmist Lurker","Spider","37-38","Dustwallow Marsh"},
            {"Darkmist Silkspinner","Spider","38-39","Dustwallow Marsh"},
            {"Giant Darkfang Spider","Spider","40-41","Dustwallow Marsh"},
        },
        [4] = {
            {"Searing Lava Spider","Spider","47-49","Searing Gorge"},
            {"Venom Mist Lurker","Spider","50-51","Western Plaguelands"},
            {"Carrion Lurker","Spider","52-53","Western Plaguelands"},
            {"Sand Skitterer","Spider","55-56","Silithus"},
        },
    },
}
