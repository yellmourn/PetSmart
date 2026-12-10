--------------------------------------------------------------------------
-- PetSmart: AuraBar/PetAuraBar.lua
-- A small free-floating bar showing the pet's buffs and debuffs, framed like
-- the pet experience bar. Drag it to move (unless locked in Options).
-- Per-profile: petAuraBarEnabled / petAuraShowDebuffs / petAuraBarLocked /
-- petAuraBarPos in PROFILE_DEFAULTS.
--------------------------------------------------------------------------
local addonName, ns = ...
local L = ns.L

local panelTemplate = ns.panelTemplate

local AB = {}
ns.PetAuraBar = AB

AB.ICON = 24      -- icon size
AB.GAP = 3        -- space between icons
AB.PAD = 6        -- space inside the border
AB.MAX = 32       -- most icons shown (buffs + debuffs)
AB.EMPTY_W = 120  -- width while there's nothing to show

local function Plain(v)
    if v == nil or ns.AnySecret(v) then return nil end
    return v
end

----------------------------------------------------------------------
-- Frame
----------------------------------------------------------------------
local f = CreateFrame("Frame", "PetSmartPetAuraBar", UIParent, panelTemplate)
AB.frame = f
f:SetSize(AB.EMPTY_W, AB.ICON + AB.PAD * 2)
f:SetPoint("CENTER", UIParent, "CENTER", 0, -135)
f:SetFrameStrata("MEDIUM")
f:SetClampedToScreen(true)
f:SetMovable(true)
f:EnableMouse(true)
f:RegisterForDrag("LeftButton")
f:Hide()
if f.SetBackdrop then
    f:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = ns.LAYOUT.SUBPANEL_BACKDROP.edgeFile,
        tile = true, tileSize = 16, edgeSize = 10, insets = { left = 2, right = 2, top = 2, bottom = 2 } })
    f:SetBackdropColor(0, 0, 0, 0.75)
    f:SetBackdropBorderColor(0.55, 0.45, 0.3, 1)
end
f.empty = f:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
f.empty:SetPoint("CENTER")
f.empty:SetText(L["No pet buffs"])

function AB.Save()
    if not ns.profile then return end
    local point, _, relPoint, x, y = f:GetPoint()
    if point then ns.profile.petAuraBarPos = { point, relPoint, x, y } end
end

f:SetScript("OnDragStart", function(self)
    if ns.profile and not ns.profile.petAuraBarLocked then self:StartMoving() end
end)
f:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    AB.Save()
end)

local function BarTooltip(owner)
    GameTooltip:SetOwner(owner, "ANCHOR_TOP")
    GameTooltip:SetText(L["Pet Buffs"], 1, 0.82, 0)
    if ns.profile and not ns.profile.petAuraBarLocked then
        GameTooltip:AddLine(L["Drag to move."], 0.6, 0.8, 1)
    end
    GameTooltip:Show()
end
f:SetScript("OnEnter", BarTooltip)
f:SetScript("OnLeave", function() GameTooltip:Hide() end)

-- Icon buttons, created as needed.
local icons = {}
local function Icon(i)
    if icons[i] then return icons[i] end
    local b = CreateFrame("Button", nil, f)
    b:SetSize(AB.ICON, AB.ICON)
    b.tex = b:CreateTexture(nil, "ARTWORK")
    b.tex:SetAllPoints()
    b.tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    b.border = b:CreateTexture(nil, "OVERLAY")
    b.border:SetPoint("TOPLEFT", -1, 1)
    b.border:SetPoint("BOTTOMRIGHT", 1, -1)
    b.border:SetColorTexture(0.8, 0.1, 0.1, 1)
    b.border:SetDrawLayer("BACKGROUND")
    b.cd = CreateFrame("Cooldown", nil, b, "CooldownFrameTemplate")
    b.cd:SetAllPoints()
    if b.cd.SetHideCountdownNumbers then b.cd:SetHideCountdownNumbers(true) end
    if b.cd.SetReverse then b.cd:SetReverse(true) end
    b.count = b:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
    b.count:SetPoint("BOTTOMRIGHT", 2, -1)
    b.time = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    b.time:SetPoint("TOP", b, "BOTTOM", 0, -1)
    b:EnableMouse(true)
    b:RegisterForDrag("LeftButton")
    -- Dragging an icon moves the whole bar.
    b:SetScript("OnDragStart", function() f:GetScript("OnDragStart")(f) end)
    b:SetScript("OnDragStop", function() f:GetScript("OnDragStop")(f) end)
    b:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOMRIGHT")
        local ok = false
        if self.filter == "HARMFUL" and GameTooltip.SetUnitDebuff then
            ok = pcall(GameTooltip.SetUnitDebuff, GameTooltip, "pet", self.index)
        elseif GameTooltip.SetUnitBuff then
            ok = pcall(GameTooltip.SetUnitBuff, GameTooltip, "pet", self.index)
        end
        if not ok and self.name then GameTooltip:SetText(self.name, 1, 1, 1) end
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    icons[i] = b
    return b
end

----------------------------------------------------------------------
-- Reading the pet's auras
----------------------------------------------------------------------
-- One aura: { name, icon, count, duration, expires, index, filter }, or nil.
local function ReadAura(index, filter)
    if C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then
        local ok, a = pcall(C_UnitAuras.GetAuraDataByIndex, "pet", index, filter)
        if not ok then return nil end
        if type(a) ~= "table" then return nil end
        return { name = a.name, icon = a.icon, count = a.applications, duration = a.duration,
            expires = a.expirationTime, index = index, filter = filter, kind = a.dispelName }
    end
    if UnitAura then
        local ok, name, icon, count, kind, duration, expires = pcall(UnitAura, "pet", index, filter)
        if not ok or not name then return nil end
        return { name = name, icon = icon, count = count, duration = duration, expires = expires, index = index, filter = filter, kind = kind }
    end
    return nil
end

function AB.Read()
    local list = {}
    local filters = { "HELPFUL" }
    if not (ns.profile and ns.profile.petAuraShowDebuffs == false) then filters[2] = "HARMFUL" end
    for _, filter in ipairs(filters) do
        for i = 1, 40 do
            local a = ReadAura(i, filter)
            if not a then break end
            list[#list + 1] = a
            if #list >= AB.MAX then return list end
        end
    end
    return list
end

-- Debuff border colours by type, the same colours the game's own debuff
-- frames use: Magic blue, Curse purple, Disease mustard brown, Poison green, and
-- red for everything else (bleeds and physical effects).
AB.DEBUFF_COLORS = {
    Magic   = { 0.20, 0.60, 1.00 },
    Curse   = { 0.60, 0.00, 1.00 },
    Disease = { 0.72, 0.60, 0.16 }, -- dirty mustard
    Poison  = { 0.00, 0.60, 0.00 },
    Bleed   = { 0.80, 0.00, 0.00 },
    none    = { 0.80, 0.00, 0.00 },
}
function AB.DebuffColor(kind)
    kind = Plain(kind)
    if type(kind) ~= "string" or kind == "" then kind = "none" end
    local c = AB.DEBUFF_COLORS[kind]
    if not c and DebuffTypeColor and DebuffTypeColor[kind] then
        local d = DebuffTypeColor[kind]
        c = { d.r, d.g, d.b }
    end
    return c or AB.DEBUFF_COLORS.none
end

local function TimeText(a)
    local dur, exp = Plain(a.duration), Plain(a.expires)
    if not (dur and exp) or dur <= 0 then return "" end
    local left = exp - GetTime()
    if left <= 0 then return "" end
    if left >= 3600 then return ("%dh"):format(math.floor(left / 3600 + 0.5)) end
    if left >= 60 then return ("%dm"):format(math.floor(left / 60 + 0.5)) end
    return ("%d"):format(math.floor(left + 0.5))
end

----------------------------------------------------------------------
-- Drawing
----------------------------------------------------------------------
AB.current = {}

function AB.Update()
    if not ns.profile then return end
    local _, class = UnitClass("player")
    if ns.profile.petAuraBarEnabled == false or class ~= "HUNTER" or not UnitExists("pet") then
        f:Hide()
        return
    end
    local list = AB.Read()
    AB.current = list
    local n = #list
    for i, a in ipairs(list) do
        local b = Icon(i)
        b.index, b.filter, b.name, b.aura = a.index, a.filter, Plain(a.name), a
        pcall(b.tex.SetTexture, b.tex, a.icon)
        if a.filter == "HARMFUL" then
            local c = AB.DebuffColor(a.kind)
            b.border:SetColorTexture(c[1], c[2], c[3], 1)
            b.border:Show()
        else
            b.border:Hide()
        end
        local count = Plain(a.count)
        b.count:SetText((count and count > 1) and tostring(count) or "")
        local dur, exp = Plain(a.duration), Plain(a.expires)
        if dur and exp and dur > 0 then
            pcall(b.cd.SetCooldown, b.cd, exp - dur, dur)
            b.cd:Show()
        else
            b.cd:Hide()
        end
        b.time:SetText(TimeText(a))
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", f, "TOPLEFT", AB.PAD + (i - 1) * (AB.ICON + AB.GAP), -AB.PAD)
        b:Show()
    end
    for i = n + 1, #icons do icons[i]:Hide() end
    f.empty:SetShown(n == 0)
    local w = (n == 0) and AB.EMPTY_W or (AB.PAD * 2 + n * AB.ICON + (n - 1) * AB.GAP)
    -- Room under the icons for their time left.
    f:SetSize(w, AB.ICON + AB.PAD * 2 + ((n > 0) and 10 or 0))
    f:Show()
end

-- Restore the saved position and refresh; called at login and whenever the
-- active profile changes.
function AB.Apply()
    if not ns.profile then return end
    local pos = ns.profile.petAuraBarPos
    if pos then
        f:ClearAllPoints()
        f:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4])
    end
    AB.Update()
end

do
    local evf = ns.HunterOnly(CreateFrame("Frame"))
    for _, e in ipairs({ "UNIT_AURA", "UNIT_PET", "PET_UI_UPDATE", "PET_BAR_UPDATE", "PLAYER_ENTERING_WORLD" }) do
        pcall(evf.RegisterEvent, evf, e)
    end
    evf:SetScript("OnEvent", function(_, event, unit)
        if event == "UNIT_AURA" and unit ~= "pet" then return end
        AB.Update()
    end)
    -- Time-left text ticks down twice a second while the bar is shown.
    local since = 0
    f:SetScript("OnUpdate", function(_, elapsed)
        since = since + elapsed
        if since < 0.5 then return end
        since = 0
        for i, a in ipairs(AB.current) do
            local b = icons[i]
            if b and b:IsShown() then b.time:SetText(TimeText(a)) end
        end
    end)
end
