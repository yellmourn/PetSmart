--------------------------------------------------------------------------
-- PetSmart: AuraBar/PetAuraBar.lua
-- A small free-floating display of the pet's buffs and debuffs, framed like
-- the pet experience bar. Drag it to move (unless locked in Options).
--
-- Two styles:
--   Icons - a row of icons with the time left under each; the row grows
--           right, left or out from its centre as auras come and go.
--   Bars  - one timer bar per aura (icon, name, time left), stacking
--           downward or upward.
-- Timers (Options > Timers): PetSmart's own text by default, which
-- cooldown-count addons (tullaCTC, OmniCC...) can't change, or the game's
-- cooldown timer, which those addons style. The game's Cooldown frames are
-- only created once that option is picked.
--
-- Per-profile settings: petAuraBarEnabled, petAuraShowDebuffs,
-- petAuraBarLocked, petAuraBarPos, petAuraStyle ("icons"/"bars"),
-- petAuraGrow ("RIGHT"/"LEFT"/"CENTER"), petAuraBarGrow ("DOWN"/"UP"),
-- petAuraIconSize, petAuraBarWidth, petAuraShowHeader.
--------------------------------------------------------------------------
local addonName, ns = ...
local L = ns.L

local panelTemplate = ns.panelTemplate
local scrollChild = ns.scrollChild

local AB = {}
ns.PetAuraBar = AB

AB.GAP = 3          -- space between icons / bars
AB.PAD = 6          -- space inside the border
AB.MAX = 32         -- most auras shown (buffs + debuffs)
AB.EMPTY_W = 120    -- width while there's nothing to show
AB.HEADER_H = 14    -- room for the "Pet Buffs" header
AB.MIN_SIZE, AB.MAX_SIZE, AB.DEFAULT_SIZE = 16, 48, 24
AB.MIN_WIDTH, AB.MAX_WIDTH, AB.DEFAULT_WIDTH = 100, 400, 170

local function Plain(v)
    if v == nil or ns.AnySecret(v) then return nil end
    return v
end

local function P(key, default)
    local v = ns.profile and ns.profile[key]
    if v == nil then return default end
    return v
end

function AB.Style() return P("petAuraStyle", "icons") end
function AB.Grow() return P("petAuraGrow", "RIGHT") end
function AB.BarGrow() return P("petAuraBarGrow", "DOWN") end
function AB.Size() return math.max(AB.MIN_SIZE, math.min(AB.MAX_SIZE, P("petAuraIconSize", AB.DEFAULT_SIZE))) end
function AB.Width() return math.max(AB.MIN_WIDTH, math.min(AB.MAX_WIDTH, P("petAuraBarWidth", AB.DEFAULT_WIDTH))) end

----------------------------------------------------------------------
-- Frame
----------------------------------------------------------------------
local f = CreateFrame("Frame", "PetSmartPetAuraBar", UIParent, panelTemplate)
AB.frame = f
f:SetSize(AB.EMPTY_W, AB.DEFAULT_SIZE + AB.PAD * 2)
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
f.empty:SetText(L["No pet buffs"])
f.header = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
f.header:SetPoint("TOP", f, "TOP", 0, -4)
f.header:SetText(L["Pet Buffs"])

-- Which point of the frame stays put as it grows: the left edge when
-- growing right, the right edge when growing left, the middle for centre;
-- for bars, the top when stacking down and the bottom when stacking up.
function AB.AnchorPoint()
    if AB.Style() == "bars" then
        return AB.BarGrow() == "UP" and "BOTTOM" or "TOP"
    end
    local g = AB.Grow()
    if g == "LEFT" then return "TOPRIGHT" elseif g == "CENTER" then return "TOP" end
    return "TOPLEFT"
end

-- Re-anchors the frame on its fixed point (see AnchorPoint) without moving
-- it, and saves that position.
function AB.Save()
    if not ns.profile then return end
    local left, right, top, bottom = f:GetLeft(), f:GetRight(), f:GetTop(), f:GetBottom()
    if not (left and right and top and bottom) then return end
    local point = AB.AnchorPoint()
    local x = (point:find("LEFT") and left) or (point:find("RIGHT") and right) or (left + right) / 2
    local y = (point:find("BOTTOM") and bottom) or top
    f:ClearAllPoints()
    f:SetPoint(point, UIParent, "BOTTOMLEFT", x, y)
    ns.profile.petAuraBarPos = { point, "BOTTOMLEFT", x, y }
end

f:SetScript("OnDragStart", function(self)
    if ns.profile and not ns.profile.petAuraBarLocked then self:StartMoving() end
end)
f:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    AB.Save()
end)

-- The display's own tooltip is only a moving hint, so it only shows while
-- the display can be moved.
f:SetScript("OnEnter", function(self)
    if not ns.profile or ns.profile.petAuraBarLocked then return end
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:SetText(L["Pet Buffs"], 1, 0.82, 0)
    GameTooltip:AddLine(L["Drag to move."], 0.6, 0.8, 1)
    GameTooltip:Show()
end)
f:SetScript("OnLeave", function() GameTooltip:Hide() end)

----------------------------------------------------------------------
-- Aura widgets (one per aura; each has both an icon look and a bar look)
----------------------------------------------------------------------
local widgets = {}
local function Widget(i)
    if widgets[i] then return widgets[i] end
    local b = CreateFrame("Button", nil, f)
    b.border = b:CreateTexture(nil, "BACKGROUND")
    b.tex = b:CreateTexture(nil, "ARTWORK")
    b.tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    -- Icon look: a dark veil over the part of the icon whose time has run out.
    b.veil = b:CreateTexture(nil, "OVERLAY")
    b.veil:SetColorTexture(0, 0, 0, 0.55)
    b.count = b:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
    b.time = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    -- Bar look: a status bar beside the icon with the name and time on it.
    b.bar = CreateFrame("StatusBar", nil, b)
    b.bar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
    b.bar:SetMinMaxValues(0, 1)
    b.bar.bg = b.bar:CreateTexture(nil, "BACKGROUND")
    b.bar.bg:SetAllPoints()
    b.bar.bg:SetColorTexture(0, 0, 0, 0.5)
    b.bar.time = b.bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    b.bar.time:SetPoint("RIGHT", -4, 0)
    b.bar.name = b.bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    b.bar.name:SetPoint("LEFT", 4, 0)
    b.bar.name:SetPoint("RIGHT", b.bar.time, "LEFT", -4, 0)
    b.bar.name:SetJustifyH("LEFT")
    b.bar.name:SetWordWrap(false)
    b:EnableMouse(true)
    b:RegisterForDrag("LeftButton")
    -- Dragging an aura moves the whole display.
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
    widgets[i] = b
    return b
end

----------------------------------------------------------------------
-- Reading the pet's auras
----------------------------------------------------------------------
-- One aura: { name, icon, count, duration, expires, index, filter, kind }, or nil.
local function ReadAura(index, filter)
    if C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then
        local ok, a = pcall(C_UnitAuras.GetAuraDataByIndex, "pet", index, filter)
        if not ok or type(a) ~= "table" then return nil end
        return { name = a.name, icon = a.icon, count = a.applications, duration = a.duration,
            expires = a.expirationTime, index = index, filter = filter, kind = a.dispelName }
    end
    if UnitAura then
        local ok, name, icon, count, kind, duration, expires = pcall(UnitAura, "pet", index, filter)
        if not ok or not name then return nil end
        return { name = name, icon = icon, count = count, duration = duration, expires = expires,
            index = index, filter = filter, kind = kind }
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

-- Debuff colours by type, the same colours the game's own debuff frames
-- use: Magic blue, Curse purple, Disease mustard brown, Poison green, and
-- red for everything else (bleeds and physical effects).
AB.DEBUFF_COLORS = {
    Magic   = { 0.20, 0.60, 1.00 },
    Curse   = { 0.60, 0.00, 1.00 },
    Disease = { 0.72, 0.60, 0.16 }, -- dirty mustard
    Poison  = { 0.00, 0.60, 0.00 },
    Bleed   = { 0.80, 0.00, 0.00 },
    none    = { 0.80, 0.00, 0.00 },
}
AB.BUFF_COLOR = { 0.25, 0.65, 0.35 }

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

-- Seconds left and the fraction of the duration left, or nil for an aura
-- with no timer (or one the game keeps hidden).
local function TimeLeft(a)
    local dur, exp = Plain(a.duration), Plain(a.expires)
    if not (dur and exp) or dur <= 0 then return nil end
    local left = math.max(0, exp - GetTime())
    return left, math.max(0, math.min(1, left / dur))
end

AB.TIME_TEXT_SIZE = 10 -- PetSmart's own timer text at 100% Timer Text Size

local function UseGameTimer()
    return ns.Timer and ns.Timer.UseGame("petAuraTimerStyle")
end

-- The game's cooldown timer on an aura's icon (created the first time it's
-- needed), and the start time it was last given, by widget.
local cooldowns, cdStarts = {}, {}
local function GameCooldown(b)
    local cd = cooldowns[b]
    if not cd then
        cd = CreateFrame("Cooldown", nil, b, "CooldownFrameTemplate")
        if cd.SetHideCountdownNumbers then cd:SetHideCountdownNumbers(false) end
        if cd.SetReverse then cd:SetReverse(true) end
        if cd.SetDrawEdge then cd:SetDrawEdge(false) end
        cooldowns[b] = cd
    end
    cd:ClearAllPoints()
    cd:SetAllPoints(b.tex)
    return cd
end

-- Starts (or clears) the game timer on a widget for this aura.
local function SetGameTimer(b, a)
    local dur, exp = Plain(a.duration), Plain(a.expires)
    if UseGameTimer() and dur and exp and dur > 0 then
        local cd = GameCooldown(b)
        if cdStarts[b] ~= exp - dur then
            cdStarts[b] = exp - dur
            pcall(cd.SetCooldown, cd, exp - dur, dur)
        end
        cd:Show()
    elseif cooldowns[b] then
        cdStarts[b] = nil
        cooldowns[b]:Hide()
    end
end

local function Tick()
    local size = AB.Size()
    local bars = AB.Style() == "bars"
    local game = UseGameTimer()
    for i, a in ipairs(AB.current) do
        local b = widgets[i]
        if b and b:IsShown() then
            local left, frac = TimeLeft(a)
            if bars then
                b.bar:SetValue(frac or 1)
                if game then b.bar.time:SetText("") else ns.Timer.Apply(b.bar.time, left, AB.TIME_TEXT_SIZE) end
            elseif game then
                b.time:SetText("")
                b.veil:Hide()
            else
                ns.Timer.Apply(b.time, left, AB.TIME_TEXT_SIZE)
                if frac and frac < 1 then
                    b.veil:SetHeight(math.max(0.01, size * (1 - frac)))
                    b.veil:Show()
                else
                    b.veil:Hide()
                end
            end
        end
    end
end

local function LayoutIcon(b, a, i, size, top)
    b:SetSize(size, size)
    b.bar:Hide()
    b.tex:ClearAllPoints()
    b.tex:SetAllPoints()
    b.border:ClearAllPoints()
    b.border:SetPoint("TOPLEFT", -1, 1)
    b.border:SetPoint("BOTTOMRIGHT", 1, -1)
    b.veil:ClearAllPoints()
    b.veil:SetPoint("TOPLEFT")
    b.veil:SetPoint("TOPRIGHT")
    b.count:ClearAllPoints()
    b.count:SetPoint("BOTTOMRIGHT", 2, -1)
    b.time:ClearAllPoints()
    b.time:SetPoint("TOP", b, "BOTTOM", 0, -1)
    b.time:Show()
    -- Icons fill from the fixed side: right-growing rows start at the left,
    -- left-growing rows at the right; centred rows are laid out left to right
    -- and the whole display stays centred on its saved spot.
    local step = size + AB.GAP
    b:ClearAllPoints()
    if AB.Grow() == "LEFT" then
        b:SetPoint("TOPRIGHT", f, "TOPRIGHT", -(AB.PAD + (i - 1) * step), -top)
    else
        b:SetPoint("TOPLEFT", f, "TOPLEFT", AB.PAD + (i - 1) * step, -top)
    end
end

local function LayoutBar(b, a, i, size, top, width)
    b:SetSize(width, size)
    b.time:Hide()
    b.veil:Hide()
    b.tex:ClearAllPoints()
    b.tex:SetPoint("TOPLEFT")
    b.tex:SetSize(size, size)
    b.border:ClearAllPoints()
    b.border:SetPoint("TOPLEFT", b.tex, "TOPLEFT", -1, 1)
    b.border:SetPoint("BOTTOMRIGHT", b.tex, "BOTTOMRIGHT", 1, -1)
    b.count:ClearAllPoints()
    b.count:SetPoint("BOTTOMRIGHT", b.tex, "BOTTOMRIGHT", 2, -1)
    b.bar:ClearAllPoints()
    b.bar:SetPoint("TOPLEFT", b.tex, "TOPRIGHT", 2, 0)
    b.bar:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 0, 0)
    local c = (a.filter == "HARMFUL") and AB.DebuffColor(a.kind) or AB.BUFF_COLOR
    b.bar:SetStatusBarColor(c[1], c[2], c[3])
    b.bar.name:SetText(Plain(a.name) or "")
    b.bar:Show()
    -- Stacking down: first aura at the top; stacking up: first at the bottom.
    local step = size + AB.GAP
    b:ClearAllPoints()
    if AB.BarGrow() == "UP" then
        b:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", AB.PAD, AB.PAD + (i - 1) * step)
    else
        b:SetPoint("TOPLEFT", f, "TOPLEFT", AB.PAD, -(top + (i - 1) * step))
    end
end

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
    local size, width = AB.Size(), AB.Width()
    local bars = AB.Style() == "bars"
    local showHeader = ns.profile.petAuraShowHeader == true
    f.header:SetShown(showHeader)
    local top = AB.PAD + (showHeader and AB.HEADER_H or 0)

    for i, a in ipairs(list) do
        local b = Widget(i)
        b.index, b.filter, b.name = a.index, a.filter, Plain(a.name)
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
        if bars then LayoutBar(b, a, i, size, top, width) else LayoutIcon(b, a, i, size, top) end
        SetGameTimer(b, a)
        b:Show()
    end
    for i = n + 1, #widgets do widgets[i]:Hide() end

    -- Size of the whole display.
    local w, h
    if n == 0 then
        w, h = bars and (width + AB.PAD * 2) or AB.EMPTY_W, size + AB.PAD * 2
    elseif bars then
        w, h = width + AB.PAD * 2, n * size + (n - 1) * AB.GAP + AB.PAD * 2
    else
        w = AB.PAD * 2 + n * size + (n - 1) * AB.GAP
        h = size + AB.PAD * 2 + 12 -- room under the icons for their time left
    end
    if showHeader then
        h = h + AB.HEADER_H
        w = math.max(w, (f.header:GetStringWidth() or 50) + AB.PAD * 2)
    end
    f.empty:ClearAllPoints()
    f.empty:SetPoint("CENTER", f, "CENTER", 0, showHeader and -AB.HEADER_H / 2 or 0)
    f.empty:SetShown(n == 0)
    f:SetSize(w, h)
    Tick()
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

-- A layout setting changed: keep the display where it is, re-anchored on
-- the side that now stays put, then redraw.
function AB.Relayout()
    AB.Save()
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
    -- Timers tick ten times a second while the display is shown.
    local since = 0
    f:SetScript("OnUpdate", function(_, elapsed)
        since = since + elapsed
        if since < 0.1 then return end
        since = 0
        Tick()
    end)
end

----------------------------------------------------------------------
-- Options-page widgets: Size and Bar Width sliders (positioned by hand,
-- like the experience bar's sliders).
----------------------------------------------------------------------
local function MakeSlider(name, lo, hi, labelFmt, key, onChange)
    local sl = CreateFrame("Slider", name, scrollChild)
    sl:SetOrientation("HORIZONTAL")
    sl:SetHeight(16)
    sl:SetHitRectInsets(0, 0, -8, -8)
    sl:SetMinMaxValues(lo, hi)
    sl:SetValueStep(1)
    if sl.SetObeyStepOnDrag then sl:SetObeyStepOnDrag(true) end
    sl:SetThumbTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
    sl:GetThumbTexture():SetSize(24, 24)
    local track = sl:CreateTexture(nil, "BACKGROUND")
    track:SetColorTexture(0, 0, 0, 0.6)
    track:SetPoint("TOPLEFT", 0, -5)
    track:SetPoint("BOTTOMRIGHT", 0, 5)
    sl.label = sl:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    sl.label:SetPoint("BOTTOMLEFT", sl, "TOPLEFT", 0, 2)
    sl.label:SetJustifyH("LEFT")
    sl.low = sl:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    sl.low:SetPoint("TOPLEFT", sl, "BOTTOMLEFT", 0, -1)
    sl.low:SetText(tostring(lo))
    sl.high = sl:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    sl.high:SetPoint("TOPRIGHT", sl, "BOTTOMRIGHT", 0, -1)
    sl.high:SetText(tostring(hi))
    sl.labelFmt, sl.key = labelFmt, key
    sl:SetScript("OnValueChanged", function(self, value)
        value = math.floor(value + 0.5)
        self.label:SetText(self.labelFmt:format(value))
        if not ns.profile or ns.profile[self.key] == value then return end
        ns.profile[self.key] = value
        if onChange then onChange(value) else AB.Relayout() end
    end)
    sl:Hide()
    return sl
end
AB.sizeSlider = MakeSlider("PetSmartAuraSizeSlider", AB.MIN_SIZE, AB.MAX_SIZE, L["Icon Size: %dpx"], "petAuraIconSize")
AB.widthSlider = MakeSlider("PetSmartAuraWidthSlider", AB.MIN_WIDTH, AB.MAX_WIDTH, L["Bar Width: %dpx"], "petAuraBarWidth")
-- Timers section (shared by the feed icon and this bar; see Core\Timers.lua).
AB.timerSizeSlider = MakeSlider("PetSmartTimerSizeSlider", ns.Timer.MIN_SCALE, ns.Timer.MAX_SCALE,
    L["Timer Text Size: %d%%"], "timerTextScale", function() ns.Timer.Refresh() end)
AB.timerRedSlider = MakeSlider("PetSmartTimerRedSlider", ns.Timer.MIN_RED, ns.Timer.MAX_RED,
    L["Turn Red At: %d seconds"], "timerRedBelow", function() ns.Timer.Refresh() end)

function AB.HideOptionWidgets()
    AB.sizeSlider:Hide()
    AB.widthSlider:Hide()
    AB.timerSizeSlider:Hide()
    AB.timerRedSlider:Hide()
end
