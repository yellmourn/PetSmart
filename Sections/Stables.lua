--------------------------------------------------------------------------
-- PetSmart: Sections/Stables.lua
-- Section: your stabled pets. The list comes from the in-game stable (read
-- each time you visit a Stable Master); each pet's abilities, experience
-- and stats are recorded while it is your active pet.
--------------------------------------------------------------------------
local addonName, ns = ...
local L = ns.L

local abilitiesPanel = ns.abilitiesPanel
local scrollChild = ns.scrollChild
local SetAbilitiesMode = ns.SetAbilitiesMode

local Stables = {}
ns.Stables = Stables

-- Saved per character in PetSmartDB.stables[charKey]:
--   slots     = { [0] = current pet, [1..n] = stable slots }, each
--               { name, level, family, icon, loyalty } (or false = empty)
--   purchased = stable slots bought, total = stable slots the game has
--   visited   = time() of the last Stable Master visit
--   pets      = { ["Name|Family"] = snapshot } - recorded while a pet is out
function Stables.Store()
    if not (PetSmartDB and ns.GetCharKey) then return nil end
    PetSmartDB.stables = PetSmartDB.stables or {}
    local key = ns.GetCharKey()
    local s = PetSmartDB.stables[key]
    if not s then
        s = { slots = {}, pets = {} }
        PetSmartDB.stables[key] = s
    end
    s.slots = s.slots or {}
    s.pets = s.pets or {}
    return s
end

local function PetKey(name, family)
    return tostring(name) .. "|" .. tostring(family)
end

local function Plain(v)
    if v == nil or ns.AnySecret(v) then return nil end
    return v
end

----------------------------------------------------------------------
-- Recording
----------------------------------------------------------------------
-- One stable slot, from whichever stable API the client has.
local function ReadSlot(index)
    if C_StableInfo and C_StableInfo.GetStablePetInfo then
        local ok, info = pcall(C_StableInfo.GetStablePetInfo, index)
        if ok and type(info) == "table" and Plain(info.name) then
            return { name = info.name, level = Plain(info.level), family = Plain(info.familyName) or Plain(info.family),
                icon = Plain(info.icon), loyalty = Plain(info.loyalty) }
        end
    end
    if GetStablePetInfo then
        local ok, icon, name, level, family, loyalty = pcall(GetStablePetInfo, index)
        if ok and Plain(name) then
            return { name = name, level = Plain(level), family = Plain(family), icon = Plain(icon),
                loyalty = type(loyalty) == "string" and Plain(loyalty) or nil }
        end
    end
    return nil
end

-- Reads the whole stable (only possible while the Stable Master window is open).
function Stables.ReadStable()
    local s = Stables.Store()
    if not s then return end
    local total = (type(NUM_PET_STABLE_SLOTS) == "number" and NUM_PET_STABLE_SLOTS) or 2
    local purchased = total
    if GetNumStableSlots then
        local ok, n = pcall(GetNumStableSlots)
        if ok and type(Plain(n)) == "number" then purchased = n end
    end
    if purchased > total then total = purchased end
    -- Clients number the stable differently (some list the current pet at
    -- 0, some also at 1), so read a little past the end and drop the entry
    -- that is the pet you have out; what's left are the stabled pets.
    local current
    if UnitExists("pet") then
        local name = Plain(UnitName("pet"))
        local family = Plain(UnitCreatureFamily and UnitCreatureFamily("pet"))
        if name then current = { name = name, family = family } end
    end
    -- No pet out: the game may still list the last one as "current" at 0.
    if not current then current = ReadSlot(0) end
    local stabled, skipped = {}, false
    for i = 1, total + 1 do
        local pet = ReadSlot(i)
        if pet then
            if not skipped and current and pet.name == current.name then
                skipped = true
            else
                stabled[#stabled + 1] = pet
            end
        end
    end
    local slots = {}
    for i = 1, total do slots[i] = stabled[i] or false end
    s.slots, s.purchased, s.total, s.visited = slots, purchased, total, time()
    Stables.Refresh()
end

-- /petsmart stable (debug): what the game's stable functions return.
function Stables.Debug()
    local function P(...) print("|cff33ff99PetSmart Stable:|r", ...) end
    P("NUM_PET_STABLE_SLOTS", tostring(NUM_PET_STABLE_SLOTS), "GetNumStableSlots", GetNumStableSlots and tostring((select(2, pcall(GetNumStableSlots)))) or "n/a")
    P("pet out:", tostring(UnitExists("pet") and UnitName("pet")))
    for i = 0, 5 do
        local r = ReadSlot(i)
        P(i, r and (tostring(r.name) .. " / " .. tostring(r.family) .. " / " .. tostring(r.level)) or "-")
    end
end

-- The pet you have out can't also be in the stable: if the saved list still
-- shows it there (it was taken out since the last read), clear that slot.
function Stables.DropActiveFromSlots()
    if not UnitExists("pet") then return end
    local s = Stables.Store()
    if not (s and s.slots) then return end
    local name = Plain(UnitName("pet"))
    local family = Plain(UnitCreatureFamily and UnitCreatureFamily("pet"))
    if not name then return end
    for i = 1, (s.total or 0) do
        local slot = s.slots[i]
        if slot and slot.name == name then
            s.slots[i] = false
            Stables.Refresh()
            return
        end
    end
end

-- Does the active pet know this ability rank (its own spellbook only)?
local function PetKnowsSpell(spellId)
    if IsSpellKnown then
        local ok, known = pcall(IsSpellKnown, spellId, true)
        if ok and known and not ns.AnySecret(known) then return true end
    end
    if C_SpellBook and C_SpellBook.IsSpellInSpellBook and Enum and Enum.SpellBookSpellBank then
        local ok, known = pcall(C_SpellBook.IsSpellInSpellBook, spellId, Enum.SpellBookSpellBank.Pet)
        if ok and known and not ns.AnySecret(known) then return true end
    end
    return false
end

-- Records everything about the active pet (only values the game hands out
-- as ordinary numbers/text are kept).
function Stables.SnapshotActivePet()
    if not UnitExists("pet") then return end
    local s = Stables.Store()
    if not s then return end
    local name = Plain(UnitName("pet"))
    local family = Plain(UnitCreatureFamily and UnitCreatureFamily("pet"))
    if not (name and family) then return end
    local snap = { name = name, family = family, when = time() }
    snap.level = Plain(UnitLevel("pet"))
    snap.loyalty = Plain(ns.GetLoyaltyLabel and ns.GetLoyaltyLabel())
    if GetPetExperience then
        local cur, nextXP = GetPetExperience()
        snap.xp, snap.xpMax = Plain(cur), Plain(nextXP)
        -- Right after a pet is summoned the game can report 0 / 0; keep the
        -- last good reading instead of calling it max level.
        if snap.xpMax == 0 and not (snap.level and snap.level >= (Plain(UnitLevel("player")) or 60)) then
            snap.xp, snap.xpMax = nil, nil
        end
    end
    if UnitAttackSpeed then snap.speed = Plain((UnitAttackSpeed("pet"))) end
    snap.health = Plain(UnitHealthMax("pet"))
    do
        local base, effective = UnitArmor("pet")
        snap.armor = Plain(effective) or Plain(base)
    end
    do
        local minD, maxD = UnitDamage("pet")
        snap.minDamage, snap.maxDamage = Plain(minD), Plain(maxD)
    end
    do
        local base, pos, neg = UnitAttackPower("pet")
        if Plain(base) and Plain(pos) and Plain(neg) then snap.ap = base + pos + neg end
    end
    if GetPetTrainingPoints then
        local ok, total, spent = pcall(GetPetTrainingPoints)
        if ok then snap.tpTotal, snap.tpSpent = Plain(total), Plain(spent) end
    end
    snap.resist = {}
    for _, t in ipairs(ns.PetPage and ns.PetPage.RESIST or {}) do
        local _, total = UnitResistance("pet", t[2])
        snap.resist[t[2]] = Plain(total)
    end
    snap.spells = {}
    for _, entry in pairs(ns.PET_ABILITIES or {}) do
        for _, r in ipairs(entry.ranks or {}) do
            if PetKnowsSpell(r.spellId) then snap.spells[r.spellId] = true end
        end
    end
    -- Also read the pet's spellbook directly (spell IDs, or names + ranks).
    pcall(function()
        local count = HasPetSpells and HasPetSpells()
        if ns.AnySecret(count) or type(count) ~= "number" then return end
        local book = BOOKTYPE_PET or "pet"
        local byId = {}
        for _, entry in pairs(ns.PET_ABILITIES or {}) do
            for _, r in ipairs(entry.ranks or {}) do byId[r.spellId] = true end
        end
        for i = 1, count do
            local id
            if GetSpellBookItemInfo then
                local _, sid = GetSpellBookItemInfo(i, book)
                id = Plain(sid)
            end
            if id and byId[id] then
                snap.spells[id] = true
            elseif GetSpellBookItemName and ns.TameTooltip then
                local name, sub = GetSpellBookItemName(i, book)
                name, sub = Plain(name), Plain(sub)
                local rank = sub and tonumber(sub:match("(%d+)"))
                if name and rank then
                    for _, a in ipairs(ns.TameTooltip.ParseKnows(name .. " " .. rank)) do
                        if a.spellId then snap.spells[a.spellId] = true end
                    end
                end
            end
        end
    end)
    -- The icon the stable shows for it, kept from the last visit.
    local old = s.pets[PetKey(name, family)]
    snap.icon = old and old.icon
    -- Anything the game didn't hand over this time keeps its last value.
    if old then
        for _, k in ipairs({ "xp", "xpMax", "speed", "health", "armor", "minDamage", "maxDamage", "ap", "loyalty", "tpTotal", "tpSpent" }) do
            if snap[k] == nil then snap[k] = old[k] end
        end
    end
    for i = 1, (s.total or 0) do
        local slot = s.slots[i]
        if slot and slot.name == name and slot.family == family and slot.icon then snap.icon = slot.icon end
    end
    s.pets[PetKey(name, family)] = snap
end

-- Snapshots are taken a moment after the pet changes (its spellbook and
-- stats fill in a little after it's summoned), at most once a second.
local pending = false
local function QueueSnapshot()
    if pending then return end
    pending = true
    local function run()
        pending = false
        pcall(Stables.SnapshotActivePet)
        Stables.Refresh()
    end
    if C_Timer and C_Timer.After then C_Timer.After(1, run) else run() end
end
Stables.QueueSnapshot = QueueSnapshot

function Stables.Refresh()
    if abilitiesPanel and abilitiesPanel:IsShown() and ns.abilitiesMode == "stables" and ns.RefreshAbilitiesPanel then
        ns.RefreshAbilitiesPanel()
    end
end

do
    local f = ns.HunterOnly(CreateFrame("Frame"))
    for _, e in ipairs({ "PET_STABLE_SHOW", "PET_STABLE_UPDATE", "PET_STABLE_CLOSED", "UNIT_PET", "PET_UI_UPDATE",
        "UNIT_PET_EXPERIENCE", "UNIT_LEVEL", "PLAYER_ENTERING_WORLD", "SPELLS_CHANGED", "PET_BAR_UPDATE", "PLAYER_LOGOUT" }) do
        pcall(f.RegisterEvent, f, e) -- not every event exists on every client
    end
    -- While the Stable Master window is open, swapping pets updates the
    -- game's stable list a moment after the event, so read it again shortly
    -- after (and once more when the window closes).
    local stableOpen = false
    local function ReadSoon()
        pcall(Stables.ReadStable)
        if C_Timer and C_Timer.After then
            C_Timer.After(0.3, function() if stableOpen then pcall(Stables.ReadStable) end end)
            C_Timer.After(1.0, function() if stableOpen then pcall(Stables.ReadStable) end end)
        end
    end
    f:SetScript("OnEvent", function(_, event, unit)
        if event == "PET_STABLE_SHOW" or event == "PET_STABLE_UPDATE" then
            stableOpen = true
            ReadSoon()
            QueueSnapshot()
        elseif event == "PET_STABLE_CLOSED" then
            if stableOpen then pcall(Stables.ReadStable) end
            stableOpen = false
        elseif event == "UNIT_PET" and unit == "player" then
            if stableOpen then ReadSoon() end
            pcall(Stables.DropActiveFromSlots)
            QueueSnapshot()
        elseif event == "PLAYER_LOGOUT" then
            pcall(Stables.SnapshotActivePet)
        elseif event == "UNIT_LEVEL" then
            if unit == "pet" then QueueSnapshot() end
        else
            QueueSnapshot()
        end
    end)
end

----------------------------------------------------------------------
-- Ability lists for a recorded pet (same rules as the current pet's
-- Learned / Unlearned lists, but from what that pet knew when recorded).
----------------------------------------------------------------------
local function FamilyCanLearn(families, familyId)
    if not families or not familyId then return true end
    for _, fid in ipairs(families) do
        if fid == familyId then return true end
    end
    return false
end

function Stables.AbilityLists(snap)
    local learned, unlearned = {}, {}
    if not (snap and ns.PET_ABILITY_ORDER) then return learned, unlearned end
    local familyId = ns.FAMILY_BY_NAME and ns.FAMILY_BY_NAME[snap.family]
    if not familyId and snap.family == "Owl" then familyId = 26 end
    local refLevel = (snap.level or 60) + 2
    for _, key in ipairs(ns.PET_ABILITY_ORDER) do
        local entry = ns.PET_ABILITIES[key]
        if entry and FamilyCanLearn(entry.families, familyId) then
            local displayName = ns.GetAbilityDisplayName and ns.GetAbilityDisplayName(key, entry) or key
            local maxKnown = 0
            for _, r in ipairs(entry.ranks) do
                if snap.spells and snap.spells[r.spellId] and r.rank > maxKnown then maxKnown = r.rank end
            end
            for _, r in ipairs(entry.ranks) do
                local data = { key = key, spellId = r.spellId, rank = r.rank, petLevel = r.petLevel,
                    tpCost = r.tpCost, source = r.source, moneyCost = r.moneyCost,
                    families = entry.families, displayName = displayName }
                local text = L["%s (Rank %d)"]:format(displayName, r.rank)
                if snap.spells and snap.spells[r.spellId] then
                    learned[#learned + 1] = { text = text, data = data }
                elseif r.rank > maxKnown and r.petLevel <= refLevel then
                    unlearned[#unlearned + 1] = { text = text, data = data }
                end
            end
        end
    end
    return learned, unlearned
end

----------------------------------------------------------------------
-- Page
----------------------------------------------------------------------
local SLOT_SIZE = 46
local SLOT_GAP = 14
local SLOT_LABEL_H = 28
local EMPTY_ICON = "Interface\\PaperDoll\\UI-Backpack-EmptySlot"

local slotButtons = {}
local function SlotButton(i)
    local b = slotButtons[i]
    if b then return b end
    b = CreateFrame("Button", nil, scrollChild)
    b:SetSize(SLOT_SIZE, SLOT_SIZE)
    b.bg = b:CreateTexture(nil, "BACKGROUND")
    b.bg:SetPoint("TOPLEFT", -4, 4)
    b.bg:SetPoint("BOTTOMRIGHT", 4, -4)
    b.bg:SetColorTexture(0, 0, 0, 0.55)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetAllPoints()
    b.border = b:CreateTexture(nil, "OVERLAY")
    b.border:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
    b.border:SetBlendMode("ADD")
    b.border:SetPoint("CENTER")
    b.border:SetSize(SLOT_SIZE * 1.8, SLOT_SIZE * 1.8)
    b.border:SetVertexColor(1, 0.82, 0.2)
    b.border:Hide()
    b.hl = b:CreateTexture(nil, "HIGHLIGHT")
    b.hl:SetAllPoints()
    b.hl:SetTexture("Interface\\Buttons\\ButtonHilight-Square")
    b.hl:SetBlendMode("ADD")
    b.label = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    b.label:SetPoint("TOP", b, "BOTTOM", 0, -6)
    b.label:SetWidth(SLOT_SIZE + SLOT_GAP + 10)
    b.label:SetHeight(SLOT_LABEL_H - 6)
    b.label:SetJustifyV("TOP")
    b:RegisterForClicks("LeftButtonUp")
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    slotButtons[i] = b
    return b
end

function Stables.HideWidgets()
    for _, b in pairs(slotButtons) do b:Hide() end
end

-- The stable slots to show, in order (only stabled pets; the pet you have
-- out is on the Pet page).
-- Each item: { title, slot = <slot info or nil>, snap = <snapshot or nil>, state = "pet"|"empty"|"locked" }
local function Items(s)
    local items = {}
    local function snapFor(slot)
        return slot and s.pets[PetKey(slot.name, slot.family)] or nil
    end
    local total = s.total or ((type(NUM_PET_STABLE_SLOTS) == "number" and NUM_PET_STABLE_SLOTS) or 2)
    -- The pet you have out is never shown as stabled, whatever the saved
    -- list says; the stabled pets fill the first slots.
    local activeName = UnitExists("pet") and Plain(UnitName("pet")) or nil
    local pets, skipped = {}, false
    for i = 1, total + 1 do
        local slot = s.slots[i]
        if slot then
            if not skipped and activeName and slot.name == activeName then
                skipped = true
            else
                pets[#pets + 1] = slot
            end
        end
    end
    for i = 1, total do
        local slot = pets[i]
        local state = "empty"
        if slot then state = "pet"
        elseif s.purchased and i > s.purchased then state = "locked" end
        items[#items + 1] = { title = L["Slot %d"]:format(i), slot = slot or nil, snap = snapFor(slot), state = state }
    end
    return items
end

local function Num(n)
    n = math.floor((n or 0) + 0.5)
    if BreakUpLargeNumbers then return BreakUpLargeNumbers(n) end
    return tostring(n)
end

local function FamilyIcon(family)
    return "Interface\\Icons\\Ability_Hunter_BeastTaming"
end

local function DrawDetails(ctx, item)
    local slot, snap = item.slot, item.snap
    local name = (snap and snap.name) or (slot and slot.name)
    local family = (snap and snap.family) or (slot and slot.family)
    local level = (snap and snap.level) or (slot and slot.level)
    ctx.AddLine(name or L["Unknown"], 1, 0.82, 0)
    ctx.AddLine(L["Level %s %s"]:format(level or "?", ns.LocFamily(family or "")), 0.9, 0.9, 0.9)
    local loyalty = (snap and snap.loyalty) or (slot and slot.loyalty)
    if loyalty then ctx.AddLine(L["Loyalty: %s"]:format(loyalty), 0.9, 0.9, 0.9) end
    if not snap then
        ctx.AddLine(" ", 1, 1, 1)
        ctx.AddLine(L["Not recorded yet. Take this pet out of the stable (make it your active pet) once to record its abilities, experience and stats."], 1, 0.5, 0.5)
        return
    end
    if snap.xp and snap.xpMax and snap.xpMax > 0 then
        ctx.AddLine(L["Experience: %s / %s  (%d%%)"]:format(Num(snap.xp), Num(snap.xpMax), math.floor(snap.xp / snap.xpMax * 100)), 0.6, 0.8, 1)
    elseif snap.xpMax == 0 and snap.level and snap.level >= (Plain(UnitLevel("player")) or 60) then
        ctx.AddLine(L["Experience: Max Level"], 0.6, 0.8, 1)
    end
    if snap.speed and snap.speed > 0 then
        ctx.AddLine(L["Attack Speed (seconds):"] .. " " .. ("%.2f"):format(snap.speed), 0.9, 0.9, 0.9)
    end
    if snap.tpTotal then
        ctx.AddLine(L["Training Points: %s"]:format(Num((snap.tpTotal or 0) - (snap.tpSpent or 0))), 0.9, 0.9, 0.9)
    end
    if snap.health then ctx.AddLine(L["%s:"]:format(L["Health"]) .. " " .. Num(snap.health), 0.9, 0.9, 0.9) end
    if snap.armor then ctx.AddLine(L["%s:"]:format(L["Armor"]) .. " " .. Num(snap.armor), 0.9, 0.9, 0.9) end
    if snap.minDamage and snap.maxDamage then
        ctx.AddLine(L["%s:"]:format(L["Damage"]) .. " " .. ("%s - %s"):format(Num(math.floor(snap.minDamage)), Num(math.ceil(snap.maxDamage))), 0.9, 0.9, 0.9)
    end
    if snap.ap then ctx.AddLine(L["%s:"]:format(L["Attack Power"]) .. " " .. Num(snap.ap), 0.9, 0.9, 0.9) end
    if snap.resist and ns.PetPage and ns.PetPage.RESIST then
        local parts = {}
        for _, t in ipairs(ns.PetPage.RESIST) do
            if snap.resist[t[2]] then parts[#parts + 1] = t[1] .. " " .. Num(snap.resist[t[2]]) end
        end
        if #parts > 0 then ctx.AddLine(L["Resistances: %s"]:format(table.concat(parts, ", ")), 0.9, 0.9, 0.9) end
    end

    local learned, unlearned = Stables.AbilityLists(snap)
    local BT = ns.BeastTraining
    ctx.AddLine(" ", 1, 1, 1)
    ctx.AddLine(L["Learned"], 1, 0.82, 0)
    local items = {}
    for _, e in ipairs(learned) do
        items[#items + 1] = { text = (BT and (BT.Paw(e.data) .. " ") or "") .. e.text, color = { 0.9, 1, 0.9 } }
    end
    ctx.AddList(items, L["No trained abilities found for this pet."])
    ctx.AddLine(" ", 1, 1, 1)
    ctx.AddLine(L["Unlearned"], 1, 0.82, 0)
    items = {}
    for _, e in ipairs(unlearned) do
        items[#items + 1] = { text = (BT and (BT.Paw(e.data) .. " ") or "") .. e.text, color = { 1, 1, 1 },
            onClick = function() SetAbilitiesMode("detail", e.data, "stables") end }
    end
    ctx.AddList(items, L["No unlearned ranks within reach of this pet's level."])
    if BT and (#learned + #unlearned) > 0 and ns.AddPawKey then ns.AddPawKey(ctx) end
    if snap.when and date then
        ctx.AddLine(L["Recorded %s"]:format(date("%Y-%m-%d %H:%M", snap.when)), 0.6, 0.6, 0.6)
    end
end

ns.Pages.stables = function(ctx)
    abilitiesPanel.title:SetText(L["Stables"])
    local s = Stables.Store()
    if not s then return end
    -- The active pet's record is kept fresh while this page is open.
    if UnitExists("pet") then pcall(Stables.SnapshotActivePet) end

    local items = Items(s)
    if not ns.selectedStableIndex or not items[ns.selectedStableIndex] then
        ns.selectedStableIndex = 1
        for i, it in ipairs(items) do
            if it.state == "pet" then ns.selectedStableIndex = i; break end
        end
    end

    -- Slot row(s), like the in-game stable: active pet, then each slot.
    local perRow = math.max(1, math.floor((ctx.rowWidth + SLOT_GAP) / (SLOT_SIZE + SLOT_GAP)))
    local y = ctx.y + 8
    for i, it in ipairs(items) do
        local b = SlotButton(i)
        local row = math.floor((i - 1) / perRow)
        local col = (i - 1) % perRow
        local inRow = math.min(perRow, #items - row * perRow)
        local rowW = inRow * SLOT_SIZE + (inRow - 1) * SLOT_GAP
        local x = math.floor((ctx.rowWidth - rowW) / 2) + col * (SLOT_SIZE + SLOT_GAP)
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", x, -(y + row * (SLOT_SIZE + SLOT_LABEL_H + 8)))
        if it.state == "pet" then
            b.icon:SetTexture((it.slot and it.slot.icon) or (it.snap and it.snap.icon) or FamilyIcon(it.slot and it.slot.family))
            b.icon:SetDesaturated(false)
            b.icon:SetVertexColor(1, 1, 1)
            b.label:SetText(it.title .. "\n|cffffffff" .. tostring(it.slot and it.slot.name or "") .. "|r")
        elseif it.state == "locked" then
            b.icon:SetTexture(EMPTY_ICON)
            b.icon:SetVertexColor(1, 0.3, 0.3)
            b.label:SetText(it.title .. "\n|cffff6060" .. L["Locked"] .. "|r")
        else
            b.icon:SetTexture(EMPTY_ICON)
            b.icon:SetVertexColor(1, 1, 1)
            b.label:SetText(it.title .. "\n|cff999999" .. L["Empty"] .. "|r")
        end
        b.border:SetShown(ns.selectedStableIndex == i)
        b:SetScript("OnClick", function()
            ns.selectedStableIndex = i
            ns.RefreshAbilitiesPanel()
        end)
        b:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            if it.state == "pet" and it.slot then
                GameTooltip:SetText(it.slot.name, 1, 1, 1)
                GameTooltip:AddLine(L["Level %s %s"]:format(it.slot.level or "?", ns.LocFamily(it.slot.family or "")), 1, 0.82, 0)
            elseif it.state == "locked" then
                GameTooltip:SetText(L["Locked"], 1, 0.4, 0.4)
                GameTooltip:AddLine(L["Buy this stable slot from a Stable Master."], 0.8, 0.8, 0.8, true)
            else
                GameTooltip:SetText(L["Empty"], 0.8, 0.8, 0.8)
            end
            GameTooltip:Show()
        end)
        b:Show()
    end
    for i = #items + 1, #slotButtons do slotButtons[i]:Hide() end
    local rowsUsed = math.ceil(#items / perRow)
    ctx.y = y + rowsUsed * (SLOT_SIZE + SLOT_LABEL_H + 8) + 6

    local sel = items[ns.selectedStableIndex]
    if sel and sel.state == "pet" then
        DrawDetails(ctx, sel)
    elseif sel and sel.state == "locked" then
        ctx.AddLine(L["This stable slot hasn't been bought yet."], 0.8, 0.8, 0.8)
    else
        ctx.AddLine(L["No pet in this slot."], 0.8, 0.8, 0.8)
    end

    -- How the page gets its information.
    ctx.AddLine(" ", 1, 1, 1)
    if not s.visited then
        ctx.AddLine(L["Visit a Stable Master to load your stabled pets."], 1, 0.5, 0.5)
    end
    ctx.AddLine(L["The stable list updates each time you visit a Stable Master. A pet's abilities, experience and stats are recorded while it is your active pet, so take each stabled pet out once to record it."], 0.6, 0.6, 0.6)
end
