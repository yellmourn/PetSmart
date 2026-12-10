--------------------------------------------------------------------------
-- PetSmart: Feeding/FeedButton.lua
-- The on-screen Feed Pet icon: happiness border, tooltip, and the food panel.
--------------------------------------------------------------------------
local addonName, ns = ...
local L = ns.L

-- Shared from earlier files (see the ns.<name> exports at the end of each).
local BUTTON_SIZE = ns.BUTTON_SIZE
local BuildFoodList = ns.BuildFoodList
local COLUMNS = ns.COLUMNS
local GetFeedSpellName = ns.GetFeedSpellName
local MAX_BUTTONS = ns.MAX_BUTTONS
local PADDING = ns.PADDING
local Tame = ns.Tame

----------------------------------------------------------------------
-- UI: toggle icon
----------------------------------------------------------------------
local BORDER_THICKNESS = 3
local panel -- forward declaration; the food panel frame is created below,
local toggle = CreateFrame("Button", "PetSmartToggleButton", UIParent)
toggle:SetSize(40, 40)
toggle:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
toggle:SetFrameStrata("MEDIUM")
toggle:SetClampedToScreen(true)
toggle:SetMovable(true)
toggle:RegisterForDrag("LeftButton")
toggle:RegisterForClicks("LeftButtonUp", "RightButtonUp", "MiddleButtonUp")
toggle:Hide()

-- Colored border frame: sits behind the icon; a strip of it shows on all
-- four sides as a happiness-colored ring around the button.
local border = CreateFrame("Frame", nil, toggle)
border:SetAllPoints()
border:SetFrameLevel(math.max(toggle:GetFrameLevel() - 1, 0))

border.tex = border:CreateTexture(nil, "BACKGROUND")
border.tex:SetAllPoints()
border.tex:SetColorTexture(0x80 / 255, 0x80 / 255, 0x80 / 255, 1) -- neutral grey until happiness data is available (#808080, matches NEUTRAL_BORDER_COLOR below)

toggle.icon = toggle:CreateTexture(nil, "ARTWORK")
toggle.icon:SetPoint("TOPLEFT", BORDER_THICKNESS, -BORDER_THICKNESS)
toggle.icon:SetPoint("BOTTOMRIGHT", -BORDER_THICKNESS, BORDER_THICKNESS)
toggle.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
toggle:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
toggle:SetPushedTexture("Interface\\Buttons\\UI-Quickslot-Depress")

-- Round the corners of both the border and the icon using a shared
-- rounded-rect alpha mask shipped with the addon.
local MASK_PATH = "Interface\\AddOns\\PetSmart\\Media\\UI-Elements\\RoundMask"

local borderMask = border:CreateMaskTexture()
borderMask:SetTexture(MASK_PATH, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
borderMask:SetAllPoints(border.tex)
border.tex:AddMaskTexture(borderMask)

local iconMask = toggle:CreateMaskTexture()
iconMask:SetTexture(MASK_PATH, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
iconMask:SetAllPoints(toggle.icon)
toggle.icon:AddMaskTexture(iconMask)

-- Icon size (Options panel): the icon/border textures are anchored to
-- `toggle` itself (TOPLEFT/BOTTOMRIGHT with a fixed border inset, or
-- SetAllPoints), so simply resizing the button scales everything else
-- along with it.
local function ApplyIconSize()
    local size = (ns.profile and ns.profile.iconSize) or 40
    toggle:SetSize(size, size)
end

----------------------------------------------------------------------
-- Happiness border color
----------------------------------------------------------------------
-- Classic-style happiness (1 = Unhappy, 2 = Content, 3 = Happy). Some
-- client versions removed GetPetHappiness entirely; if it's missing the
-- border just stays neutral grey instead of erroring.
local HAPPINESS_COLOR = {
    [1] = { 0x9c / 255, 0x00 / 255, 0x00 / 255 }, -- Unhappy - #9c0000
    [2] = { 0xbd / 255, 0xad / 255, 0x00 / 255 }, -- Content  - #bdad00
    [3] = { 0x0d / 255, 0x7a / 255, 0x2b / 255 }, -- Happy    - #0d7a2b
}
-- The game's own words when it has them (PET_HAPPINESS1-3), otherwise ours.
local HAPPINESS_LABEL = {
    [1] = _G.PET_HAPPINESS1 or L["Unhappy"],
    [2] = _G.PET_HAPPINESS2 or L["Content"],
    [3] = _G.PET_HAPPINESS3 or L["Happy"],
}
-- Shown instead of a happiness color whenever there's nothing to report
-- one (no pet out, or the happiness API/data isn't available) - a neutral
-- grey ring rather than no ring at all, so the border always shows
-- something instead of silently vanishing.
local NEUTRAL_BORDER_COLOR = { 0x80 / 255, 0x80 / 255, 0x80 / 255 } -- #808080

-- Newer clients moved this off the global namespace and onto the
-- C_PetInfo table; fall back to the old global if that doesn't exist.
local function GetHappinessState()
    if C_PetInfo and C_PetInfo.GetPetHappiness then
        return C_PetInfo.GetPetHappiness()
    end
    if GetPetHappiness then
        return GetPetHappiness()
    end
    return nil
end

local function UpdateHappiness()
    -- Grey out the icon whenever there's no active pet to feed.
    if UnitExists("pet") then
        toggle.icon:SetVertexColor(1, 1, 1)
        toggle.hasPet = true
    else
        toggle.icon:SetVertexColor(0.4, 0.4, 0.4)
        toggle.hasPet = false
        if panel:IsShown() and not InCombatLockdown() then panel:Hide() end
    end

    if not UnitExists("pet") then
        border.tex:SetColorTexture(NEUTRAL_BORDER_COLOR[1], NEUTRAL_BORDER_COLOR[2], NEUTRAL_BORDER_COLOR[3], 1) -- grey: no pet out
        border.state = nil
        return
    end
    local state = GetHappinessState()
    if not state then
        border.tex:SetColorTexture(NEUTRAL_BORDER_COLOR[1], NEUTRAL_BORDER_COLOR[2], NEUTRAL_BORDER_COLOR[3], 1) -- grey: no happiness API/data available
        border.state = nil
        return
    end
    local c = HAPPINESS_COLOR[state] or HAPPINESS_COLOR[2]
    border.tex:SetColorTexture(c[1], c[2], c[3], 1)
    border.state = state
end

----------------------------------------------------------------------
-- Loyalty (shown in the tooltip only, e.g. "Loyalty: Best Friend")
----------------------------------------------------------------------
-- C_PetInfo.GetPetLoyalty() returns the rank name as a string directly
-- (not a number to look up). The 6 ranks, lowest to highest:
--   1 Rebellious, 2 Unruly, 3 Submissive/Compliant, 4 Dependable,
--   5 Faithful, 6 Best Friend
-- Kept only as a fallback in case a future client instead returns a
-- plain numeric rank.
local LOYALTY_LABEL = {
    [1] = L["Rebellious"],
    [2] = L["Unruly"],
    [3] = L["Submissive"],
    [4] = L["Dependable"],
    [5] = L["Faithful"],
    [6] = L["Best Friend"],
}

local function GetLoyaltyLabel()
    if not (C_PetInfo and C_PetInfo.GetPetLoyalty) then return nil end
    local result = C_PetInfo.GetPetLoyalty()
    if type(result) == "string" and result ~= "" then
        return result
    end
    if type(result) == "number" then
        return LOYALTY_LABEL[result] or L["Level %s"]:format(tostring(result))
    end
    return nil
end

-- Pulled out of OnEnter so the middle-click handler can also call it, to
-- immediately drop the "Middle-click: Untrack ..." line the moment a rare
-- is untracked while the tooltip is still open (otherwise it would keep
-- showing that option, stale, until the mouse left and re-entered).
local function ShowToggleTooltip(self)
    -- Options > Tooltip > Show Tooltip turned off: no tooltip at all.
    if ns.profile and ns.profile.tooltipEnabled == false then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText("PetSmart")
    local petName = (ns.profile.tooltipShowName and UnitExists("pet")) and UnitName("pet") or nil
    if petName and petName ~= "" then
        local pr, pg, pb = 0x56 / 255, 0x99 / 255, 0x65 / 255 -- #569965
        GameTooltip:AddLine(petName, pr, pg, pb)
        local fs = _G["GameTooltipTextLeft" .. GameTooltip:NumLines()]
        if fs then
            if GameTooltipHeaderText then
                fs:SetFontObject(GameTooltipHeaderText)
            end
            fs:SetTextColor(pr, pg, pb) -- re-apply after font object, which resets color
        end
    end
    if ns.profile.tooltipShowHappiness and border.state then
        GameTooltip:AddLine(L["Happiness: %s"]:format(HAPPINESS_LABEL[border.state] or L["Unknown"]), 1, 1, 1)
    end
    if ns.profile.tooltipShowLoyalty and UnitExists("pet") then
        GameTooltip:AddLine(L["Loyalty: %s"]:format(GetLoyaltyLabel() or L["Unknown"]), 1, 1, 1)
    end
    GameTooltip:AddLine(L["Left-click: Feed Pet"], 1, 1, 1)
    GameTooltip:AddLine(L["Right-click: Open/Close Compendium"], 1, 1, 1)
    local untrackCount, untrackName = Tame.UntrackTarget()
    if untrackCount == 1 then
        GameTooltip:AddLine(L["Middle-click: Untrack %s"]:format(ns.LocCreature(untrackName)), 1, 1, 1)
    elseif untrackCount > 1 then
        GameTooltip:AddLine(L["Middle-click: Untrack All (%d)"]:format(untrackCount), 1, 1, 1)
    end
    if not (ns.profile and ns.profile.iconLocked) then
        GameTooltip:AddLine(L["Shift-drag: move"], 0.7, 0.7, 0.7)
    end
    GameTooltip:Show()
end
toggle:SetScript("OnEnter", ShowToggleTooltip)
toggle:SetScript("OnLeave", function() GameTooltip:Hide() end)

----------------------------------------------------------------------
-- UI: food panel
----------------------------------------------------------------------
local panelTemplate = BackdropTemplateMixin and "BackdropTemplate" or nil
panel = CreateFrame("Frame", "PetSmartPanel", UIParent, panelTemplate)
panel:SetFrameStrata("DIALOG")
panel:SetClampedToScreen(true)
-- Without this, empty/backdrop areas of the panel (anywhere that isn't
-- itself a button) let clicks fall straight through to whatever's behind
-- them - including the 3D world, which both clicked that NPC/object and
-- (via the WorldFrame hook below) closed the panel on the same click.
panel:EnableMouse(true)
panel:Hide()
if panel.SetBackdrop then
    panel:SetBackdrop({
        bgFile   = "Interface\\Tooltips\\UI-Tooltip-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 14,
        insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    panel:SetBackdropColor(0, 0, 0, 0.9)
end

panel.title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
panel.title:SetPoint("TOPLEFT", 10, -8)

panel.empty = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
panel.empty:SetPoint("TOPLEFT", 10, -30)
panel.empty:SetText(L["No suitable pet food in your bags."])
panel.empty:Hide()

local buttons = {}
ns.pendingRefresh = false

local function CreateFoodButton(index)
    local b = CreateFrame("Button", "PetSmartFoodButton" .. index, panel, "SecureActionButtonTemplate")
    b:SetSize(BUTTON_SIZE, BUTTON_SIZE)
    b:RegisterForClicks("AnyUp", "AnyDown")
    b:SetAttribute("type", "macro")

    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetAllPoints()
    b.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)

    b.count = b:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
    b.count:SetPoint("BOTTOMRIGHT", -2, 2)

    b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")

    b:SetScript("OnEnter", function(self)
        if not self.link then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetHyperlink(self.link)
        GameTooltip:AddLine(L["Pet food: %s"]:format(self.ftype and ns.LocFood(self.ftype) or "?"), 0.3, 1, 0.6)
        GameTooltip:AddLine(L["Click to feed your pet"], 1, 1, 1)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)

    -- Close the panel after a feed click (only possible out of combat)
    b:SetScript("PostClick", function()
        if not InCombatLockdown() then panel:Hide() end
    end)
    return b
end

local function RefreshPanel()
    if InCombatLockdown() then
        ns.pendingRefresh = true
        return
    end
    ns.pendingRefresh = false

    local spell = GetFeedSpellName()
    local list = BuildFoodList()
    if #list > MAX_BUTTONS then
        for i = #list, MAX_BUTTONS + 1, -1 do list[i] = nil end
    end

    for i, item in ipairs(list) do
        local b = buttons[i] or CreateFoodButton(i)
        buttons[i] = b
        local col = (i - 1) % COLUMNS
        local row = math.floor((i - 1) / COLUMNS)
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", panel, "TOPLEFT",
            PADDING + 6 + col * (BUTTON_SIZE + PADDING),
            -(26 + row * (BUTTON_SIZE + PADDING)))
        b.icon:SetTexture(item.icon)
        b.count:SetText(item.count > 1 and item.count or "")
        b.link, b.ftype = item.link, item.ftype
        -- Feed Pet puts the cursor into "target an item" mode; /use then targets the bag slot.
        b:SetAttribute("macrotext", string.format("/cast %s\n/use %d %d", spell, item.bag, item.slot))
        b:Show()
    end
    for i = #list + 1, #buttons do buttons[i]:Hide() end

    local petName = UnitExists("pet") and UnitName("pet") or nil
    panel.title:SetText(petName and L["Feed %s"]:format(petName) or L["Feed Pet"])

    local cols = math.max(1, math.min(COLUMNS, #list))
    local rows = math.max(1, math.ceil(#list / COLUMNS))
    -- Never narrower than the "Feed <pet name>" title (plus its 10px margins).
    local titleW = math.ceil((panel.title:GetStringWidth() or 0) + 20)
    if #list == 0 then
        panel.empty:SetText(UnitExists("pet") and L["No suitable pet food in your bags."] or L["You have no pet summoned."])
        panel.empty:Show()
        local emptyW = math.ceil((panel.empty:GetStringWidth() or 0) + 20)
        panel:SetSize(math.max(200, titleW, emptyW), 52)
    else
        panel.empty:Hide()
        panel:SetSize(math.max(cols * (BUTTON_SIZE + PADDING) + PADDING + 12, titleW), rows * (BUTTON_SIZE + PADDING) + 32)
    end
end

panel:SetScript("OnShow", RefreshPanel)
tinsert(UISpecialFrames, "PetSmartPanel") -- ESC closes it

----------------------------------------------------------------------
-- Eating timer: a cooldown sweep over the icon while the pet has the
-- "Feed Pet Effect" buff (it's eating), hidden the rest of the time.
----------------------------------------------------------------------
local FEED_EFFECT_ID = 1539          -- Feed Pet Effect
local FEED_EFFECT_FALLBACK = 20      -- seconds, if the game gives no duration

-- Two ways to show it (Options > Timers): the game's own cooldown sweep,
-- which cooldown-count addons (tullaCTC, OmniCC...) put their numbers on,
-- or PetSmart's own: a dark veil over the part of the icon that's done
-- and PetSmart's timer text, which those addons can't touch.
local eatTimer = CreateFrame("Cooldown", "PetSmartEatTimer", toggle, "CooldownFrameTemplate")
eatTimer:SetAllPoints(toggle.icon)
eatTimer:SetDrawEdge(false)
if eatTimer.SetHideCountdownNumbers then eatTimer:SetHideCountdownNumbers(false) end
eatTimer:Hide()

local ownTimer = CreateFrame("Frame", nil, toggle)
ownTimer:SetAllPoints(toggle.icon)
ownTimer:SetFrameLevel(toggle:GetFrameLevel() + 3)
ownTimer.veil = ownTimer:CreateTexture(nil, "OVERLAY")
ownTimer.veil:SetColorTexture(0, 0, 0, 0.6)
ownTimer.veil:SetPoint("TOPLEFT")
ownTimer.veil:SetPoint("TOPRIGHT")
ownTimer.text = ownTimer:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
ownTimer.text:SetPoint("CENTER", 0, 0)
ownTimer:Hide()
local OWN_TEXT_SIZE = 16 -- at 100% Timer Text Size
local ownStart, ownDuration, ownSince = nil, nil, 0

local function TickOwnTimer()
    local start, duration = ownStart, ownDuration
    if not (start and duration and duration > 0) then return end
    local left = math.max(0, start + duration - GetTime())
    local h = toggle.icon:GetHeight() or 0
    ownTimer.veil:SetHeight(math.max(0.01, h * (1 - left / duration)))
    ns.Timer.Apply(ownTimer.text, left, OWN_TEXT_SIZE)
end
ownTimer:SetScript("OnUpdate", function(_, elapsed)
    ownSince = ownSince + elapsed
    if ownSince < 0.1 then return end
    ownSince = 0
    TickOwnTimer()
end)

-- Shows the timer for start/duration (nil = hide it) in the chosen style.
local function ShowEatTimer(start, duration)
    local useGame = ns.Timer and ns.Timer.UseGame("eatTimerStyle")
    if start and useGame then
        ownTimer:Hide()
        eatTimer:Show()
        eatTimer:SetCooldown(start, duration)
    elseif start then
        eatTimer:SetCooldown(0, 0)
        eatTimer:Hide()
        ownStart, ownDuration = start, duration
        ownTimer:Show()
        TickOwnTimer()
    else
        eatTimer:SetCooldown(0, 0)
        eatTimer:Hide()
        ownStart, ownDuration = nil, nil
        ownTimer:Hide()
    end
end

local seenStart -- when the buff was first seen, for clients with no aura durations

-- The game's name for the buff (any client language), plus the English one.
local function FeedEffectNames()
    local names = { ["Feed Pet Effect"] = true }
    local n = (C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(FEED_EFFECT_ID))
        or (GetSpellInfo and GetSpellInfo(FEED_EFFECT_ID))
    if n then names[n] = true end
    return names
end
local feedEffectNames

-- One of the pet's buffs as name, duration, expirationTime, spellId - using
-- whichever aura API this client has (C_UnitAuras, UnitBuff or UnitAura).
-- Some clients hide aura data ("secret" values) during combat and raise an
-- error if an addon reads it, so the read is guarded and anything secret is
-- treated as unreadable.
local function Secret(v)
    return issecretvalue and v ~= nil and issecretvalue(v)
end
local function PetBuff(i)
    if C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then
        local ok, a = pcall(C_UnitAuras.GetAuraDataByIndex, "pet", i, "HELPFUL")
        if not ok or not a or Secret(a) or Secret(a.name) then return nil end
        return a.name, a.duration, a.expirationTime, a.spellId
    end
    local fn = UnitBuff or (UnitAura and function(u, n) return UnitAura(u, n, "HELPFUL") end)
    if not fn then return nil end
    local name, _, _, _, duration, expires, _, _, _, spellId = fn("pet", i)
    return name, duration, expires, spellId
end

-- start, duration of the pet's Feed Pet Effect, or nil if it isn't eating.
local function FindFeedEffect()
    if not UnitExists("pet") then return nil end
    feedEffectNames = feedEffectNames or FeedEffectNames()
    for i = 1, 40 do
        local name, duration, expires, spellId = PetBuff(i)
        if not name then break end
        if spellId == FEED_EFFECT_ID or feedEffectNames[name] then
            if duration and duration > 0 and expires and expires > 0 then
                seenStart = nil
                return expires - duration, duration
            end
            seenStart = seenStart or GetTime()
            return seenStart, FEED_EFFECT_FALLBACK
        end
    end
    return nil
end

-- Aura data can't be read in combat on some clients, and a pet can't be fed
-- in combat anyway: the timer is left running as it is until combat ends.
local function InCombat()
    return (InCombatLockdown and InCombatLockdown())
        or (UnitAffectingCombat and (UnitAffectingCombat("player") or UnitAffectingCombat("pet")))
end

local shownStart, shownDuration
-- `restyle` = the timer style changed in Options: redraw a running timer.
local function UpdateEatTimer(restyle)
    if restyle == true and shownStart then ShowEatTimer(shownStart, shownDuration) end
    if InCombat() then return end
    local start, duration = FindFeedEffect()
    if start then
        if shownStart ~= start then
            shownStart, shownDuration = start, duration
            ShowEatTimer(start, duration)
        end
    elseif shownStart then
        shownStart, shownDuration, seenStart = nil, nil, nil
        ShowEatTimer(nil)
    end
end

-- /ps eat: prints what PetSmart can read of the pet's buffs (troubleshooting).
function ns.EatTimerDebug()
    local api = (C_UnitAuras and C_UnitAuras.GetAuraDataByIndex and "C_UnitAuras")
        or (UnitBuff and "UnitBuff") or (UnitAura and "UnitAura") or "none"
    print(("PetSmart eat timer: pet=%s, aura API=%s"):format(tostring(UnitExists("pet")), api))
    if InCombat() then print("  In combat - pet buffs aren't read until combat ends.") return end
    for i = 1, 40 do
        local name, duration, expires, spellId = PetBuff(i)
        if not name then break end
        print(("  %d: %s (id %s) duration %s, ends %s"):format(i, tostring(name), tostring(spellId),
            tostring(duration), expires and expires > 0 and ("in %.1fs"):format(expires - GetTime()) or tostring(expires)))
    end
    local start, duration = FindFeedEffect()
    print(start and ("  Feed Pet Effect found: %.1fs left"):format(start + duration - GetTime()) or "  Feed Pet Effect not found")
    UpdateEatTimer()
end

local eatEvents = ns.HunterOnly(CreateFrame("Frame"))
eatEvents:RegisterEvent("UNIT_AURA")
eatEvents:RegisterEvent("UNIT_PET")
eatEvents:RegisterEvent("PLAYER_ENTERING_WORLD")
eatEvents:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
eatEvents:RegisterEvent("PLAYER_REGEN_ENABLED") -- combat over: look again
eatEvents:SetScript("OnEvent", function(_, event, unit)
    if event == "UNIT_AURA" and unit ~= "pet" then return end
    if (event == "UNIT_PET" or event == "UNIT_SPELLCAST_SUCCEEDED") and unit ~= "player" then return end
    UpdateEatTimer()
    -- The buff can land a moment after the Feed Pet cast; look again shortly.
    if event == "UNIT_SPELLCAST_SUCCEEDED" and C_Timer then C_Timer.After(0.3, function() UpdateEatTimer() end) end
end)
-- Safety net for clients that don't send UNIT_AURA for the pet: a cheap
-- once-a-second look while a pet is out.
if C_Timer and C_Timer.NewTicker then
    C_Timer.NewTicker(1, function()
        if not ns.dormant and (UnitExists("pet") or shownStart) then UpdateEatTimer() end
    end)
end

-- Exported for the other PetSmart files.
ns.ApplyIconSize = ApplyIconSize
ns.UpdateEatTimer = UpdateEatTimer
ns.GetLoyaltyLabel = GetLoyaltyLabel
ns.RefreshPanel = RefreshPanel

-- The food panel holds secure (protected) feed buttons, so it can't be shown,
-- hidden or moved during combat - doing so is blocked (ADDON_ACTION_BLOCKED).
-- Every "close the food panel" goes through here: it only acts when the panel
-- is actually open and we're out of combat. (It's already closed when combat
-- starts - see PLAYER_REGEN_DISABLED - so nothing is left open by this.)
function ns.HideFoodPanel()
    if panel:IsShown() and not InCombatLockdown() then panel:Hide() end
end
ns.ShowToggleTooltip = ShowToggleTooltip
ns.UpdateHappiness = UpdateHappiness
ns.panel = panel
ns.panelTemplate = panelTemplate
ns.toggle = toggle
