--------------------------------------------------------------------------
-- PetSmart: Tooltips/TameTooltip.lua
-- Tame info on creature tooltips, and Beast Lore notes.
--
--  * Hovering a creature PetSmart knows is tameable adds "(Tameable)" after
--    its family on the tooltip ("Bat (Tameable)"), and a line with the
--    abilities it already knows when tamed ("Claw (4), Dash (1)"): yellow
--    for one your hunter doesn't know yet, green for one already learned.
--  * While Beast Lore is on a creature, the extra lines it adds to that
--    creature's tooltip are saved (account-wide, by creature ID) and shown
--    on the creature's Compendium pages.
-- Hunters only, and the tame lines can be turned off in Options.
--------------------------------------------------------------------------
local addonName, ns = ...
local L = ns.L

local TT = {}
ns.TameTooltip = TT

local YELLOW = "|cffffd100"
local GREEN = "|cff20ff20"

----------------------------------------------------------------------
-- Lookups
----------------------------------------------------------------------
-- Creature ID -> { creature = <TameableCreatureData entry>, family = "Wolf" }
local byNpc
local function ByNpc()
    if byNpc then return byNpc end
    byNpc = {}
    for familyName, list in pairs(ns.TAMEABLE_CREATURES or {}) do
        for _, c in ipairs(list) do
            if c.npc and not byNpc[c.npc] then
                byNpc[c.npc] = { creature = c, family = familyName }
            end
        end
    end
    return byNpc
end

function TT.Lookup(npc)
    return npc and ByNpc()[npc] or nil
end

-- English ability name ("Furious Howl", "Mine!") -> ability key ("furioushowl").
local SPECIAL_KEYS = {
    ["demoralizingscreech"] = "screech",
    ["trickstersdance"] = "tricklersdance",
}
local function AbilityKey(name)
    local k = name:lower():gsub("[^%a]", "")
    k = SPECIAL_KEYS[k] or k
    return ns.PET_ABILITIES and ns.PET_ABILITIES[k] and k or nil
end

-- "Claw 7, Dive 3" -> { { key, entry, rank, spellId, displayName }, ... }
function TT.ParseKnows(text)
    local out = {}
    if type(text) ~= "string" then return out end
    for piece in (text .. ","):gmatch("%s*(.-)%s*,") do
        local name, rank = piece:match("^(.-)%s+(%d+)$")
        rank = tonumber(rank)
        local key = name and AbilityKey(name)
        local entry = key and ns.PET_ABILITIES[key]
        if entry then
            local spellId
            for _, r in ipairs(entry.ranks or {}) do
                if r.rank == rank then spellId = r.spellId end
            end
            local display = ns.GetAbilityDisplayName and ns.GetAbilityDisplayName(key, entry) or name
            out[#out + 1] = { key = key, entry = entry, rank = rank, spellId = spellId, displayName = display }
        elseif piece ~= "" then
            out[#out + 1] = { displayName = name or piece, rank = rank }
        end
    end
    return out
end

-- Does the hunter already know this rank (Beast Training / spellbook)?
local function Known(a)
    local BT = ns.BeastTraining
    if not (BT and a.spellId) then return false end
    return BT.CanTrain({ spellId = a.spellId, rank = a.rank, displayName = a.displayName, key = a.key }) and true or false
end
TT.Known = Known

-- "Claw (4), Dash (1)" with each ability coloured: green known, yellow not yet.
function TT.AbilityText(knows)
    local parts = {}
    for _, a in ipairs(TT.ParseKnows(knows)) do
        local label = a.rank and ("%s (%d)"):format(a.displayName, a.rank) or a.displayName
        parts[#parts + 1] = (Known(a) and GREEN or YELLOW) .. label .. "|r"
    end
    if #parts == 0 then return nil end
    return table.concat(parts, YELLOW .. ", |r")
end

-- Creature ID from a unit GUID ("Creature-0-...-<id>-<spawn>"), or nil.
local function NpcFromGUID(guid)
    if not guid or ns.AnySecret(guid) or type(guid) ~= "string" then return nil end
    local kind, _, _, _, _, id = strsplit("-", guid)
    if kind ~= "Creature" and kind ~= "Vehicle" then return nil end
    return tonumber(id)
end
TT.NpcFromGUID = NpcFromGUID

local function TooltipLines(tooltip)
    local name = tooltip:GetName()
    local out = {}
    if not name then return out end
    for i = 1, tooltip:NumLines() do
        out[i] = _G[name .. "TextLeft" .. i]
    end
    return out
end

local function SafeText(fs)
    if not fs then return nil end
    local ok, text = pcall(fs.GetText, fs)
    if not ok or text == nil or ns.AnySecret(text) or type(text) ~= "string" then return nil end
    return text
end

----------------------------------------------------------------------
-- Beast Lore notes
----------------------------------------------------------------------
-- PetSmartDB.beastLore[npcId] = { name = "...", lines = { "...", ... }, when = <time()> }
local BL = {}
ns.BeastLore = BL

-- Lines each creature shows WITHOUT Beast Lore, seen this session, so only
-- the lines Beast Lore adds are kept.
local baseline = {}

local function BeastLoreName()
    local n = (C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(1462)) or (GetSpellInfo and GetSpellInfo(1462))
    if type(n) ~= "string" or n == "" then n = "Beast Lore" end
    return n
end

-- Is the player's Beast Lore on this unit right now?
function BL.HasLore(unit)
    local want = BeastLoreName()
    local found = false
    pcall(function()
        if AuraUtil and AuraUtil.FindAuraByName then
            if AuraUtil.FindAuraByName(want, unit, "HARMFUL") or AuraUtil.FindAuraByName(want, unit, "HELPFUL") then
                found = true
                return
            end
        end
        if UnitDebuff then
            for i = 1, 40 do
                local name = UnitDebuff(unit, i)
                if not name then break end
                if not ns.AnySecret(name) and name == want then found = true; return end
            end
        end
        if UnitBuff then
            for i = 1, 40 do
                local name = UnitBuff(unit, i)
                if not name then break end
                if not ns.AnySecret(name) and name == want then found = true; return end
            end
        end
    end)
    return found
end

function BL.Get(npc)
    if not (npc and PetSmartDB and PetSmartDB.beastLore) then return nil end
    return PetSmartDB.beastLore[npc]
end

-- The saved notes for a creature, by its ID or (failing that) its name.
function BL.Find(npc, name)
    local e = BL.Get(npc)
    if e then return e end
    if name and PetSmartDB and PetSmartDB.beastLore then
        for _, v in pairs(PetSmartDB.beastLore) do
            if v.name == name then return v end
        end
    end
    return nil
end

local LEVEL_PREFIX = (type(LEVEL) == "string" and LEVEL ~= "") and LEVEL or "Level"

-- Reads the tooltip of a unit; with Beast Lore on it, saves the lines it
-- added, otherwise remembers the lines as that creature's normal tooltip.
function BL.Capture(tooltip, unit, npc, familyName)
    local lines = {}
    for i, fs in ipairs(TooltipLines(tooltip)) do
        if i > 1 then
            local text = SafeText(fs)
            if text and text ~= "" and text ~= " " then
                local right = SafeText(_G[tooltip:GetName() .. "TextRight" .. i])
                if right and right ~= "" then text = text .. "  " .. right end
                lines[#lines + 1] = text
            end
        end
    end
    if not BL.HasLore(unit) then
        local set = {}
        for _, t in ipairs(lines) do set[t] = true end
        baseline[npc] = set
        return
    end
    local base = baseline[npc]
    local keep = {}
    for _, t in ipairs(lines) do
        local skip
        if base then
            skip = base[t]
        else
            -- No normal tooltip seen yet: drop the level and family lines.
            skip = t:find("^" .. LEVEL_PREFIX) or (familyName and t == familyName)
        end
        if not skip then keep[#keep + 1] = t end
    end
    if #keep == 0 then return end
    PetSmartDB.beastLore = PetSmartDB.beastLore or {}
    local name = UnitName(unit)
    if ns.AnySecret(name) then name = nil end
    local old = PetSmartDB.beastLore[npc]
    local same = old and #old.lines == #keep
    if same then
        for i, t in ipairs(keep) do if old.lines[i] ~= t then same = false; break end end
    end
    if same then return end
    PetSmartDB.beastLore[npc] = { name = name or (old and old.name), lines = keep, when = time() }
    BL.last = npc
    -- Redraw the Compendium if it's on a page that shows these notes.
    local mode = ns.abilitiesMode
    if ns.abilitiesPanel and ns.abilitiesPanel:IsShown()
        and (mode == "creaturedetail" or mode == "raredetail" or mode == "tamedetail") and ns.RefreshAbilitiesPanel then
        ns.RefreshAbilitiesPanel()
    end
end

-- The "Beast Lore" block for a creature's Compendium page.
function BL.AddToPage(ctx, npc, name)
    local e = BL.Find(npc, name)
    ctx.AddLine(" ", 1, 1, 1)
    ctx.AddLine(L["Beast Lore"], 1, 0.82, 0)
    if not e then
        ctx.AddLine(L["Cast Beast Lore on this creature to record what it reveals here."], 0.6, 0.6, 0.6)
        return
    end
    for _, t in ipairs(e.lines) do ctx.AddLine(t, 0.85, 0.85, 1) end
    if e.when and date then
        ctx.AddLine(L["Recorded %s"]:format(date("%Y-%m-%d", e.when)), 0.6, 0.6, 0.6)
    end
end

-- /petsmart lore: the last notes saved this session.
function BL.Debug()
    local function P(...) print("|cff33ff99PetSmart Beast Lore:|r", ...) end
    local npc = BL.last
    local e = BL.Get(npc)
    if not e then
        P("nothing recorded this session yet - cast Beast Lore on a beast and hover it.")
        return
    end
    P(("%s (%s):"):format(tostring(e.name), tostring(npc)))
    for _, t in ipairs(e.lines) do P("  " .. t) end
end

----------------------------------------------------------------------
-- Tooltip hook
----------------------------------------------------------------------
local function Enabled()
    return ns.IsHunter and ns.IsHunter() and not (ns.profile and ns.profile.tameTooltipEnabled == false)
end

-- Adds " (Tameable)" after the family on the tooltip line that shows it
-- ("8 Boar (Tameable)", "Level 8 Boar (Tameable)"). Returns true if it found
-- that line (or the tag is already there).
local function MarkFamily(tooltip, unit, familyName)
    local shown = UnitCreatureFamily and UnitCreatureFamily(unit)
    if ns.AnySecret(shown) or type(shown) ~= "string" or shown == "" then shown = nil end
    local wanted = { shown, ns.LocFamily(familyName), familyName }
    local tag = L["(Tameable)"]
    for i, fs in ipairs(TooltipLines(tooltip)) do
        if i > 1 then
            local text = SafeText(fs)
            if text then
                if text:find(tag, 1, true) then return true end
                -- colour codes stripped, so "|cff..8|r Boar" still matches
                local plain = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
                for _, fam in ipairs(wanted) do
                    if fam and (plain == fam or plain:find("%f[%a]" .. fam:gsub("(%W)", "%%%1") .. "%f[%A]")) then
                        fs:SetText(text .. " " .. tag)
                        return true
                    end
                end
            end
        end
    end
    return false
end

-- Bumped each time a unit tooltip is built, so a delayed check from an
-- older tooltip never touches a newer one.
local tooltipToken = 0

-- The tame lines for one tooltip. Tooltip addons (TipTac and others) often
-- rewrite the level/family line just after the game builds the tooltip, so
-- the tag is checked again one frame later (and put back if it was
-- overwritten); only if the family line can't be found at all does
-- "(Tameable)" get a line of its own.
local function AddTameLines(tooltip, unit, hit, token)
    local abilities = TT.AbilityText(hit.creature.knows)
    local found = MarkFamily(tooltip, unit, hit.family)
    if found and abilities then tooltip:AddLine(abilities, 1, 0.82, 0, true) end
    if found then tooltip:Show() end
    local function again()
        if tooltipToken ~= token or not tooltip:IsShown() then return end
        if MarkFamily(tooltip, unit, hit.family) then
            if not found and abilities then tooltip:AddLine(abilities, 1, 0.82, 0, true) end
        elseif not found then
            tooltip:AddLine(L["(Tameable)"], 1, 1, 1)
            if abilities then tooltip:AddLine(abilities, 1, 0.82, 0, true) end
        end
        tooltip:Show()
    end
    if C_Timer and C_Timer.After then
        C_Timer.After(0, function() pcall(again) end)
    elseif not found then
        tooltip:AddLine(L["(Tameable)"], 1, 1, 1)
        if abilities then tooltip:AddLine(abilities, 1, 0.82, 0, true) end
        tooltip:Show()
    end
end

local function OnUnitTooltip(tooltip)
    if tooltip ~= GameTooltip then return end
    if not ns.IsHunter or not ns.IsHunter() then return end
    tooltipToken = tooltipToken + 1
    local token = tooltipToken
    local ok, _, unit = pcall(tooltip.GetUnit, tooltip)
    if not ok or not unit or ns.AnySecret(unit) then unit = "mouseover" end
    if not UnitExists(unit) then return end
    local npc = NpcFromGUID(UnitGUID(unit))
    if not npc then return end
    local hit = TT.Lookup(npc)
    -- Beast Lore notes come first, from the game's own lines only.
    pcall(BL.Capture, tooltip, unit, npc, hit and hit.family)
    if not hit or not Enabled() then return end
    AddTameLines(tooltip, unit, hit, token)
end
TT.OnUnitTooltip = OnUnitTooltip

if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType and Enum.TooltipDataType.Unit then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, function(tooltip) pcall(OnUnitTooltip, tooltip) end)
elseif GameTooltip and GameTooltip.HookScript then
    pcall(GameTooltip.HookScript, GameTooltip, "OnTooltipSetUnit", function(tooltip) pcall(OnUnitTooltip, tooltip) end)
end
