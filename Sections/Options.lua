--------------------------------------------------------------------------
-- PetSmart: Sections/Options.lua
-- Section: Options and Manage Profiles (profile switching/creating/deleting).
--------------------------------------------------------------------------
local addonName, ns = ...
local L = ns.L

-- Shared from earlier files (see the ns.<name> exports at the end of each).
local ABILITIES_PANEL_HEIGHT = ns.ABILITIES_PANEL_HEIGHT
local ABILITIES_PANEL_WIDTH = ns.ABILITIES_PANEL_WIDTH
local ApplyIconSize = ns.ApplyIconSize
local DEFAULT_PROFILE_NAME = ns.DEFAULT_PROFILE_NAME
local GetCharKey = ns.GetCharKey
local PROFILE_DEFAULTS = ns.PROFILE_DEFAULTS
local Print = ns.Print
local ROW_PADDING = ns.ROW_PADDING
local RefreshActiveProfile = ns.RefreshActiveProfile
local RestoreTrackedRareFromProfile = ns.RestoreTrackedRareFromProfile
local SaveTrackedRaresToProfile = ns.SaveTrackedRaresToProfile
local SetAbilitiesMode = ns.SetAbilitiesMode
local Tame = ns.Tame
local UpdateAbilitiesPanelLockState = ns.UpdateAbilitiesPanelLockState
local abilitiesPanel = ns.abilitiesPanel
local iconSizeSlider = ns.iconSizeSlider
local scrollChild = ns.scrollChild
local toggle = ns.toggle
local XP = ns.XP

----------------------------------------------------------------------
-- Profile manager: switching, creating (blank or copied), and deleting.
----------------------------------------------------------------------

-- Re-points `profile` at the named profile for THIS character and applies
-- everything it controls immediately: icon size, panel lock state, the
-- panel's own saved position/size (or the built-in default, if this
-- profile has never set one), and the rare-tracking map/minimap pins.
local function SwitchToProfile(name)
    PetSmartDB.profileKeys[GetCharKey()] = name
    RefreshActiveProfile()
    ApplyIconSize()
    UpdateAbilitiesPanelLockState()
    XP.Apply()
    if ns.PetAuraBar then ns.PetAuraBar.Apply() end

    abilitiesPanel:ClearAllPoints()
    if ns.profile.abilitiesPanelPos then
        abilitiesPanel:SetPoint(ns.profile.abilitiesPanelPos[1], UIParent,
            ns.profile.abilitiesPanelPos[2], ns.profile.abilitiesPanelPos[3], ns.profile.abilitiesPanelPos[4])
    else
        abilitiesPanel:SetPoint("BOTTOMLEFT", toggle, "TOPLEFT", 0, 4)
    end
    abilitiesPanel:SetSize(
        ns.profile.compendiumSize and ns.profile.compendiumSize[1] or ABILITIES_PANEL_WIDTH,
        ns.profile.compendiumSize and ns.profile.compendiumSize[2] or ABILITIES_PANEL_HEIGHT)

    -- Tracking is profile-scoped: swap `trackedRares` (and the tracked
    -- tame teacher, if any) to match whatever THIS profile has tracked,
    -- rather than leaving whatever the previous profile was tracking
    -- still showing.
    RestoreTrackedRareFromProfile()
    Tame.Restore()
    ns.RefreshAbilitiesPanel()

    -- Minimap icon visibility is also per-profile; refresh it (and its
    -- on-screen position) to match whatever profile we just switched to.
    if ns.UpdateMinimapIconShown then ns.UpdateMinimapIconShown() end
    if ns.UpdateMinimapIconPosition then ns.UpdateMinimapIconPosition() end
end

-- Deep-copies a profile's settings table (abilitiesPanelPos/Size are the
-- only nested values - plain {point, relPoint, x, y} / {w, h} arrays).
local function CopyProfileTable(source)
    local copy = {}
    for k, v in pairs(source) do
        if type(v) == "table" then
            local inner = {}
            for i, vv in ipairs(v) do inner[i] = vv end
            copy[k] = inner
        else
            copy[k] = v
        end
    end
    return copy
end

-- How a profile's name is shown: the built-in "Default" profile in the
-- player's language, every other profile exactly as it was named.
local function ProfileLabel(name)
    if name == DEFAULT_PROFILE_NAME then return L["Default"] end
    return name
end

-- Creates a new profile (blank/default, or copied from `copyFrom` if
-- given and it exists) and immediately switches this character to it.
-- Returns true, or false plus a reason a popup can show.
local function CreateProfile(name, copyFrom)
    name = name and name:match("^%s*(.-)%s*$") -- trim
    if not name or name == "" then
        return false, L["Profile name can't be empty."]
    end
    if PetSmartDB.profiles[name] then
        return false, L["A profile named '%s' already exists."]:format(name)
    end
    if copyFrom and PetSmartDB.profiles[copyFrom] then
        PetSmartDB.profiles[name] = CopyProfileTable(PetSmartDB.profiles[copyFrom])
    else
        PetSmartDB.profiles[name] = CopyProfileTable(PROFILE_DEFAULTS)
    end
    SwitchToProfile(name)
    return true
end

-- Deletes a profile other than "Default", reassigning any character
-- (this one included) that was using it back to "Default".
local function DeleteProfile(name)
    if name == DEFAULT_PROFILE_NAME or not PetSmartDB.profiles[name] then return false end
    local wasActive = (PetSmartDB.profileKeys[GetCharKey()] == name)
    PetSmartDB.profiles[name] = nil
    for charKey, assigned in pairs(PetSmartDB.profileKeys) do
        if assigned == name then
            PetSmartDB.profileKeys[charKey] = DEFAULT_PROFILE_NAME
        end
    end
    if wasActive then
        SwitchToProfile(DEFAULT_PROFILE_NAME)
    else
        ns.RefreshAbilitiesPanel()
    end
    return true
end

--- Resets a profile's settings (tooltip toggles, icon size, pin visibility,
--- panel lock/position/size) back to PROFILE_DEFAULTS, without deleting the
--- profile itself or reassigning any character away from it.
local function ResetProfile(name)
    if not (name and PetSmartDB.profiles[name]) then return false end
    PetSmartDB.profiles[name] = CopyProfileTable(PROFILE_DEFAULTS)
    if PetSmartDB.profileKeys[GetCharKey()] == name then
        SwitchToProfile(name)
    else
        ns.RefreshAbilitiesPanel()
    end
    return true
end

StaticPopupDialogs["PETSMART_NEW_PROFILE"] = {
    text = L["Enter a name for the new profile:"],
    hasEditBox = true,
    maxLetters = 32,
    button1 = L["Create"],
    button2 = CANCEL or L["Cancel"],
    OnShow = function(self)
        -- Newer clients expose these as self.EditBox / self.Text instead of
        -- the classic self.editBox / self.text - support either.
        local textFS = self.Text or self.text
        local editBox = self.EditBox or self.editBox
        local copyFrom = self.data and self.data.copyFrom
        if textFS then
            textFS:SetText(copyFrom
                and L["Copy '%s' as a new profile named:"]:format(ProfileLabel(copyFrom))
                or L["Enter a name for the new profile:"])
        end
        if editBox then
            editBox:SetText("")
            editBox:SetFocus()
        end
    end,
    OnAccept = function(self)
        local editBox = self.EditBox or self.editBox
        local ok, err = CreateProfile(editBox and editBox:GetText(), self.data and self.data.copyFrom)
        if not ok then Print(err) end
    end,
    EditBoxOnEnterPressed = function(self)
        -- Newer clients route the edit box's owning dialog through
        -- self.owningDialog rather than self:GetParent().
        local dialog = self.owningDialog or self:GetParent()
        if dialog and dialog.button1 then dialog.button1:Click() end
    end,
    EditBoxOnEscapePressed = function(self)
        local dialog = self.owningDialog or self:GetParent()
        if dialog then dialog:Hide() end
    end,
    timeout = 0, whileDead = true, hideOnEscape = true,
}

StaticPopupDialogs["PETSMART_DELETE_PROFILE"] = {
    text = L["Delete profile '%s'? This can't be undone."],
    button1 = DELETE or L["Delete"],
    button2 = CANCEL or L["Cancel"],
    OnAccept = function(self, data) DeleteProfile(data) end,
    timeout = 0, whileDead = true, hideOnEscape = true,
}

StaticPopupDialogs["PETSMART_RESET_PROFILE"] = {
    text = L["Reset profile '%s' to its default settings? This can't be undone."],
    button1 = RESET or L["Reset"],
    button2 = CANCEL or L["Cancel"],
    OnAccept = function(self, data) ResetProfile(data) end,
    timeout = 0, whileDead = true, hideOnEscape = true,
}
-- Rare Alerts dropdowns (persistent widgets placed by hand, like the sliders).
local soundDropdown = ns.Dropdown.Create(scrollChild, "PetSmartRareSoundDropdown")
local colorDropdown = ns.Dropdown.Create(scrollChild, "PetSmartRareColorDropdown")

-- Opens the game's colour picker for a custom flash colour, previewing it
-- as it changes; Cancel puts the previous choice back.
local function PickCustomFlashColor(before)
    local cp = ColorPickerFrame
    if not cp then return end
    local _, r, g, b = ns.RareAlert.FlashColor()
    local function picked()
        local nr, ng, nb = cp:GetColorRGB()
        ns.profile.rareAlertFlashColor = { nr, ng, nb }
        ns.RefreshAbilitiesPanel()
    end
    local function cancelled()
        ns.profile.rareAlertFlashColor = before
        ns.RefreshAbilitiesPanel()
    end
    if cp.SetupColorPickerAndShow then
        cp:SetupColorPickerAndShow({ r = r, g = g, b = b, hasOpacity = false,
            swatchFunc = picked, cancelFunc = cancelled })
    else
        cp.hasOpacity = false
        cp.previousValues = { r, g, b }
        cp.func, cp.swatchFunc, cp.cancelFunc = picked, picked, cancelled
        cp:SetColorRGB(r, g, b)
        cp:Hide()
        cp:Show()
    end
end

-- Places a dropdown at the current spot on the Options page.
local function PlaceDropdown(ctx, dd)
    dd:ClearAllPoints()
    dd:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 12, -ctx.y)
    dd:SetWidth(math.max(200, ctx.rowWidth - 24))
    dd:Show()
    ctx.y = ctx.y + 26 + ROW_PADDING
end

----------------------------------------------------------------------
-- Options tabs: a row of buttons at the top of the Options page, one per
-- group of settings (wrapping onto a second row in a narrow window). The
-- open tab is remembered for the session in ns.optionsTab.
----------------------------------------------------------------------
local OPTION_TABS = {
    { key = "general", label = "General" },
    { key = "icon",    label = "Feed Icon" },
    { key = "xp",      label = "XP Bar" },
    { key = "buffs",   label = "Buff Bar" },
    { key = "timers",  label = "Timers" },
    { key = "rares",   label = "Rares" },
}
local TAB_H, TAB_GAP, TAB_PAD = 22, 4, 14

local tabButtons = {}
local function TabButton(i)
    local b = tabButtons[i]
    if b then return b end
    b = CreateFrame("Button", nil, scrollChild)
    b:SetHeight(TAB_H)
    b.bg = b:CreateTexture(nil, "BACKGROUND")
    b.bg:SetAllPoints()
    b.line = b:CreateTexture(nil, "ARTWORK")
    b.line:SetPoint("BOTTOMLEFT")
    b.line:SetPoint("BOTTOMRIGHT")
    b.line:SetHeight(2)
    b.line:SetColorTexture(1, 0.82, 0, 1)
    b.hl = b:CreateTexture(nil, "HIGHLIGHT")
    b.hl:SetAllPoints()
    b.hl:SetColorTexture(1, 1, 1, 0.08)
    b.text = b:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    b.text:SetPoint("CENTER", 0, 1)
    b:RegisterForClicks("LeftButtonUp")
    tabButtons[i] = b
    return b
end

function ns.HideOptionTabs()
    for _, b in pairs(tabButtons) do b:Hide() end
end

-- Draws the tab row at the top of the page and returns the open tab's key.
local function AddOptionTabs(ctx)
    local current = ns.optionsTab or "general"
    local x, y = 0, ctx.y + 2
    for i, t in ipairs(OPTION_TABS) do
        local b = TabButton(i)
        b.text:SetText(L[t.label])
        local w = math.ceil((b.text:GetStringWidth() or 50) + TAB_PAD * 2)
        if x > 0 and x + w > ctx.rowWidth then
            x, y = 0, y + TAB_H + TAB_GAP
        end
        b:SetWidth(w)
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", x, -y)
        local active = (t.key == current)
        if active then
            b.bg:SetColorTexture(0.35, 0.25, 0.05, 0.85)
            b.text:SetTextColor(1, 0.85, 0.2)
        else
            b.bg:SetColorTexture(0, 0, 0, 0.45)
            b.text:SetTextColor(0.75, 0.75, 0.75)
        end
        b.line:SetShown(active)
        b:SetScript("OnClick", function()
            ns.optionsTab = t.key
            if ns.scrollFrame and ns.scrollFrame.SetVerticalScroll then ns.scrollFrame:SetVerticalScroll(0) end
            ns.RefreshAbilitiesPanel()
        end)
        b:Show()
        x = x + w + TAB_GAP
    end
    ctx.y = y + TAB_H + 6
    return current
end

ns.Pages.options = function(ctx)
    abilitiesPanel.title:SetText(L["Options"])

    -- `note` (optional) is shown in grey brackets after the ON/OFF state.
    local function AddToggle(label, dbKey, onToggle, note)
        local on = (ns.profile[dbKey] ~= false)
        local r, g, b = on and 0.2 or 0.6, on and 1 or 0.6, on and 0.2 or 0.6
        local text = L["%s: %s"]:format(L[label], on and L["ON"] or L["OFF"])
        if note then text = text .. "  |cff999999(" .. L[note] .. ")|r" end
        ctx.AddLine(text, r, g, b, function()
            ns.profile[dbKey] = not on
            if onToggle then onToggle(not on) end
            ns.RefreshAbilitiesPanel()
        end)
    end

    -- Tabs across the top: one group of settings at a time.
    local tab = AddOptionTabs(ctx)

    if tab == "general" then
        ctx.AddLine(L["Profile: %s  (manage...)"]:format(ProfileLabel(PetSmartDB.profileKeys[GetCharKey()])), 0.6, 0.8, 1, function()
            SetAbilitiesMode("profiles")
        end)

        ctx.AddLine(" ", 1, 1, 1)
        ctx.AddLine(L["Tooltip"], 1, 0.82, 0)
        AddToggle("Show Tooltip", "tooltipEnabled", nil, "main icon")
        AddToggle("Show Pet Name", "tooltipShowName")
        AddToggle("Show Pet Loyalty", "tooltipShowLoyalty")
        AddToggle("Show Pet Happiness", "tooltipShowHappiness")
        AddToggle("Show Tame Info", "tameTooltipEnabled", nil, "creature tooltips")

        ctx.AddLine(" ", 1, 1, 1)
        ctx.AddLine(L["Minimap"], 1, 0.82, 0)
        AddToggle("Show Minimap Icon", "showMinimapIcon", function() ns.UpdateMinimapIconShown() end)

        ctx.AddLine(" ", 1, 1, 1)
        ctx.AddLine(L["Compendium Panel"], 1, 0.82, 0)
        AddToggle("Lock Panel (Move/Resize)", "abilitiesPanelLocked", function() UpdateAbilitiesPanelLockState() end)

        ctx.AddLine(" ", 1, 1, 1)
        ctx.AddLine(" ", 1, 1, 1)
        ctx.AddLine("PetSmart v" .. ns.VERSION .. " (" .. ns.CLIENT_NAME .. ")", 0.6, 0.6, 0.6)
        ctx.AddLine(L["Author: %s"]:format("Yellmourn"), 0.6, 0.6, 0.6)
        ctx.AddLine(L["Credit: %s"]:format("wowhead.com, wow-petopia.com"), 0.6, 0.6, 0.6)
        ctx.AddLine(L["Special thanks to Nosferatu and Caffinz."], 0.6, 0.6, 0.6)
        ctx.AddLine(" ", 1, 1, 1)
        ctx.AddLine(L["Dedicated to my first WoW pets, Muddles and Puddles, and to Full Murloc of Zul'jin."], 1, 0.82, 0)
    elseif tab == "icon" then
        ctx.AddLine(" ", 1, 1, 1)
        ctx.AddLine(L["Icon"], 1, 0.82, 0)
        AddToggle("Lock Icon (Move)", "iconLocked", nil, "no shift-drag")
        do
            -- The slider is a persistent widget, not a pooled text row, so
            -- it's positioned by hand at the current scroll position (same
            -- spot AddLine would place its next row) and advances yCursor
            -- itself to push everything after it further down.
            local sliderHeight = 44 -- label above + track + min/max labels below
            iconSizeSlider:ClearAllPoints()
            iconSizeSlider:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 6, -(ctx.y + 14))
            iconSizeSlider:SetWidth(math.max(120, ctx.rowWidth - 70))
            iconSizeSlider:SetValue(ns.profile.iconSize or 40)
            iconSizeSlider.label:SetText(L["Icon Size: %dpx"]:format(ns.profile.iconSize or 40))
            iconSizeSlider:Show()
            ctx.y = ctx.y + sliderHeight + ROW_PADDING
        end

    elseif tab == "xp" then
        ctx.AddLine(" ", 1, 1, 1)
        ctx.AddLine(L["Pet Experience Bar"], 1, 0.82, 0)
        AddToggle("Show Experience Bar", "xpBarEnabled", function() XP.Update() end)
        AddToggle("Show Bar Text", "xpBarShowText", function() XP.Update() end)
        AddToggle("Lock Bar (Move/Resize)", "xpBarLocked", function() XP.Update() end)
        do
            local row = XP.colorRow
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 0, -ctx.y)
            row:SetWidth(ctx.rowWidth)
            XP.UpdateSwatch()
            row:Show()
            ctx.y = ctx.y + 22 + ROW_PADDING
        end
        do
            local sliderHeight = 44
            for _, sl in ipairs({ XP.widthSlider, XP.heightSlider }) do
                local val = ns.profile[sl.key] or (sl.key == "xpBarWidth" and XP.DEFAULT_W or XP.DEFAULT_H)
                sl:ClearAllPoints()
                sl:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 6, -(ctx.y + 14))
                sl:SetWidth(math.max(120, ctx.rowWidth - 70))
                sl:SetValue(val)
                sl.label:SetText(sl.labelFmt:format(val))
                sl:Show()
                ctx.y = ctx.y + sliderHeight + ROW_PADDING
            end
        end
        ctx.AddLine(L["The bar can also be moved by dragging it and resized by dragging its corner."], 0.7, 0.7, 0.7)

    elseif tab == "buffs" then
        ctx.AddLine(" ", 1, 1, 1)
        ctx.AddLine(L["Pet Buff Bar"], 1, 0.82, 0)
        local AB = ns.PetAuraBar
        AddToggle("Show Pet Buff Bar", "petAuraBarEnabled", function() AB.Update() end)
        AddToggle("Show Debuffs", "petAuraShowDebuffs", function() AB.Update() end)
        AddToggle("Show \"Pet Buffs\" Header", "petAuraShowHeader", function() AB.Relayout() end)
        AddToggle("Lock Bar (Move)", "petAuraBarLocked", function() AB.Update() end)
        -- Style and growth direction: click to cycle through the choices.
        local function AddChoice(label, current, choices, onPick)
            local idx, text = 1, current
            for i, c in ipairs(choices) do
                if c[1] == current then idx, text = i, c[2] end
            end
            local nextChoice = choices[idx % #choices + 1]
            ctx.AddLine(L["%s: %s"]:format(L[label], L[text]) .. "  |cff999999(" .. L["click to change"] .. ")|r", 0.6, 0.8, 1, function()
                onPick(nextChoice[1])
                AB.Relayout()
                ns.RefreshAbilitiesPanel()
            end)
        end
        AddChoice("Style", AB.Style(), { { "icons", "Icons" }, { "bars", "Bars" } },
            function(v) ns.profile.petAuraStyle = v end)
        if AB.Style() == "bars" then
            AddChoice("Grow", AB.BarGrow(), { { "DOWN", "Down" }, { "UP", "Up" } },
                function(v) ns.profile.petAuraBarGrow = v end)
        else
            AddChoice("Grow", AB.Grow(), { { "RIGHT", "Right" }, { "LEFT", "Left" }, { "CENTER", "Out from Center" } },
                function(v) ns.profile.petAuraGrow = v end)
        end
        do
            local sliderHeight = 44
            local sliders = { AB.sizeSlider }
            if AB.Style() == "bars" then sliders[2] = AB.widthSlider end
            for _, sl in ipairs(sliders) do
                local val = (sl == AB.sizeSlider) and AB.Size() or AB.Width()
                sl:ClearAllPoints()
                sl:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 6, -(ctx.y + 14))
                sl:SetWidth(math.max(120, ctx.rowWidth - 70))
                sl:SetValue(val)
                sl.label:SetText(sl.labelFmt:format(val))
                sl:Show()
                ctx.y = ctx.y + sliderHeight + ROW_PADDING
            end
        end
        ctx.AddLine(L["Shows your pet's buffs and debuffs. Drag it to move it while it's unlocked."], 0.7, 0.7, 0.7)
        ctx.AddLine(L["Debuff borders:"] .. " |cff3399ff" .. L["Magic"] .. "|r, |cff9900ff" .. L["Curse"] .. "|r, |cffb89928" .. L["Disease"] .. "|r, |cff009900" .. L["Poison"] .. "|r, |cffcc0000" .. L["Bleed / Physical"] .. "|r", 0.7, 0.7, 0.7)

    elseif tab == "timers" then
        ctx.AddLine(" ", 1, 1, 1)
        ctx.AddLine(L["Timers"], 1, 0.82, 0)
        do
            local T = ns.Timer
            local function AddStyle(label, key)
                local game = T.UseGame(key)
                local text = L["%s: %s"]:format(L[label], game and L["Game Timer"] or L["PetSmart Timer"])
                ctx.AddLine(text .. "  |cff999999(" .. L["click to change"] .. ")|r", 0.6, 0.8, 1, function()
                    ns.profile[key] = game and "petsmart" or "game"
                    T.Refresh()
                    ns.RefreshAbilitiesPanel()
                end)
            end
            AddStyle("Feed Icon Timer", "eatTimerStyle")
            AddStyle("Pet Buff Bar Timer", "petAuraTimerStyle")
            ctx.AddLine(L["Game Timer lets cooldown text addons (tullaCTC, OmniCC) style it. PetSmart Timer can't be changed by them and uses the settings below."], 0.7, 0.7, 0.7)
            local sliderHeight = 44
            for _, sl in ipairs({ ns.PetAuraBar.timerSizeSlider, ns.PetAuraBar.timerRedSlider }) do
                local val = (sl.key == "timerTextScale") and math.floor(T.Scale() * 100 + 0.5) or T.RedBelow()
                sl:ClearAllPoints()
                sl:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 6, -(ctx.y + 14))
                sl:SetWidth(math.max(120, ctx.rowWidth - 70))
                sl:SetValue(val)
                sl.label:SetText(sl.labelFmt:format(val))
                sl:Show()
                ctx.y = ctx.y + sliderHeight + ROW_PADDING
            end
            AddToggle("Enlarge When Red", "timerEnlargeRed", function() T.Refresh() end)
            ctx.AddLine(L["Set Turn Red At to 0 to keep the text white."], 0.7, 0.7, 0.7)
        end

    elseif tab == "rares" then
        ctx.AddLine(" ", 1, 1, 1)
        ctx.AddLine(L["Rare Spawn Tracking"], 1, 0.82, 0)
        AddToggle("Show World Map Icon While Tracking", "showWorldMapRarePin", function() ns.UpdateRarePin() end)
        AddToggle("Show Minimap Icon While Tracking", "showMinimapRarePin", function() ns.UpdateRarePin() end)
        AddToggle("Multi-Tracking", "multiTrackingEnabled", function(enabled)
            -- Turning it off mid-session doesn't leave several rares
            -- tracked in a mode that no longer allows it - trim down to
            -- just the most recently tracked one, same rule SetTrackedRare
            -- enforces whenever it adds a new rare while this is off.
            if not enabled and #ns.trackedRares > 1 then
                ns.trackedRares = { ns.trackedRares[#ns.trackedRares] }
                SaveTrackedRaresToProfile()
                ns.UpdateRarePin()
            end
        end, "can break immersion")

        ctx.AddLine(" ", 1, 1, 1)
        ctx.AddLine(L["Rare Alerts"], 1, 0.82, 0)
        AddToggle("Alert When a Tameable Rare Is Nearby", "rareAlertEnabled")
        if ns.profile.rareAlertEnabled ~= false then
            AddToggle("Play Sound", "rareAlertSoundEnabled")
            if ns.profile.rareAlertSoundEnabled ~= false then
                local Alert = ns.RareAlert
                local items = {}
                for _, snd in ipairs(Alert.SOUNDS) do
                    items[#items + 1] = { text = L[snd.name], value = snd.name }
                end
                local shared = Alert.SharedSounds()
                if #shared > 0 then
                    items[#items + 1] = { text = L["From other addons:"], header = true }
                    for _, name in ipairs(shared) do
                        items[#items + 1] = { text = name, value = Alert.LSM_PREFIX .. name }
                    end
                end
                soundDropdown:SetLabel(L["Sound:"])
                -- Stays open after a pick so sounds can be tried one after another.
                soundDropdown:SetItems(items, Alert.SoundKey(), function(key)
                    ns.profile.rareAlertSound = key
                    Alert.PlaySound(key)
                    soundDropdown:SetItems(items, key, soundDropdown.onSelect, true)
                end, true)
                PlaceDropdown(ctx, soundDropdown)
            end
            AddToggle("Background Scan", "rareAlertBackgroundScan", function() ns.RareAlert.BuildZoneList() end, "finds rares before they're on screen")
            if ns.profile.rareAlertBackgroundScan ~= false then
                AddToggle("Hide \"Blocked From an Action\" Message", "rareAlertHideBlocked")
            end
            AddToggle("Flash Screen Edges", "rareAlertFlash")
            if ns.profile.rareAlertFlash ~= false then
                local Alert = ns.RareAlert
                local current, cr, cg, cb = Alert.FlashColor()
                local items = {}
                for _, c in ipairs(Alert.FLASH_COLORS) do
                    items[#items + 1] = { text = L[c.name], value = c.name, color = c.color }
                end
                items[#items + 1] = { text = L["Custom..."], value = "Custom",
                    color = current == "Custom" and { cr, cg, cb } or { 1, 1, 1 } }
                colorDropdown:SetLabel(L["Color:"])
                colorDropdown:SetItems(items, current, function(value)
                    if value == "Custom" then
                        PickCustomFlashColor(ns.profile.rareAlertFlashColor)
                        return
                    end
                    ns.profile.rareAlertFlashColor = value
                    Alert.Flash()
                    ns.RefreshAbilitiesPanel()
                end)
                PlaceDropdown(ctx, colorDropdown)
            end
            AddToggle("Show Popup", "rareAlertPopup")
            ctx.AddLine("    " .. L["Test Alert"], 0.6, 0.8, 1, function() ns.RareAlert.Test() end)
            ctx.AddLine(L["Enemy nameplates (V) let rares be spotted from further away."], 0.6, 0.6, 0.6)
            if ns.profile.rareAlertBackgroundScan ~= false then
                ctx.AddLine(L["Background Scan tries to target each rare in your zone; the game blocks it, but only when that rare is close by, which is how it's found. Your target never changes."], 0.6, 0.6, 0.6)
            end
        end

    end
end

ns.Pages.profiles = function(ctx)
    abilitiesPanel.title:SetText(L["Options"])
    abilitiesPanel.subtitle:SetText(L["Manage Profiles"])
    abilitiesPanel.subtitle:Show()

    local charKey = GetCharKey()
    local activeName = PetSmartDB.profileKeys[charKey]
    ctx.AddLine(L["%s is using:"]:format(ns.GetCharName()), 0.8, 0.8, 0.8)
    ctx.AddLine(ProfileLabel(activeName), 1, 0.82, 0)
    ctx.AddLine("    " .. L["Reset this profile to defaults"], 1, 0.6, 0.2, function()
        StaticPopup_Show("PETSMART_RESET_PROFILE", ProfileLabel(activeName), nil, activeName)
    end)
    ctx.AddLine(" ", 1, 1, 1)
    ctx.AddLine(L["Click a profile to switch this character to it."], 0.7, 0.7, 0.7)
    ctx.AddLine(" ", 1, 1, 1)

    local names = {}
    for name in pairs(PetSmartDB.profiles) do names[#names + 1] = name end
    table.sort(names, function(a, b)
        if a == DEFAULT_PROFILE_NAME then return true end
        if b == DEFAULT_PROFILE_NAME then return false end
        return a < b
    end)

    for _, name in ipairs(names) do
        local isActive = (name == activeName)
        if isActive then
            ctx.AddLine(ProfileLabel(name) .. "  " .. L["[Active]"], 1, 0.82, 0)
        else
            ctx.AddLine(ProfileLabel(name), 1, 1, 1, function()
                SwitchToProfile(name)
            end)
        end
        ctx.AddLine("    " .. L["Copy to a new profile..."], 0.6, 0.8, 1, function()
            StaticPopup_Show("PETSMART_NEW_PROFILE", nil, nil, { copyFrom = name })
        end)
        if name ~= DEFAULT_PROFILE_NAME then
            ctx.AddLine("    " .. L["Delete this profile"], 1, 0.4, 0.4, function()
                StaticPopup_Show("PETSMART_DELETE_PROFILE", name, nil, name)
            end)
        end
    end

    ctx.AddLine(" ", 1, 1, 1)
    ctx.AddLine(L["+ Create New Profile"], 0.2, 1, 0.2, function()
        StaticPopup_Show("PETSMART_NEW_PROFILE")
    end)
end
