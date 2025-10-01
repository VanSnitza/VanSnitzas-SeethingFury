VanSnitzasSeethingFury = VanSnitzasSeethingFury or {}
local VSSF = VanSnitzasSeethingFury

VSSF.Name = "VanSnitzas-SeethingFury"
VSSF.NameMenu = "VanSnitza's Seething Fury Tracker"
VSSF.NameSpaced = "VanSnitzas_SeethingFury"
VSSF.Author = "@VanSnitza"
VSSF.SavedVar = "VSSFSaved"
VSSF.VersionDisplay = "1.2.0"

local MoltenWhipID = 20805
local SeethingFuryBuffID = 122658
local SeethingFuryID = 122729
local BuffStartTime = 0
local bSkillSloted = false
local bPositionMode = false
local positionModeTimer = nil
local HOTBAR_CATEGORY_SET = {
    [HOTBAR_CATEGORY_PRIMARY] = true,
    [HOTBAR_CATEGORY_BACKUP] = true
}
-------------------------------------------------------------------------------------------------
--
-------------------------------------------------------------------------------------------------
local function CheckHotbar()
    local bSkillExist = false
    for hotbarCategory in pairs(HOTBAR_CATEGORY_SET) do
        if HOTBAR_CATEGORY_SET[hotbarCategory] then
            local hotbar = ACTION_BAR_ASSIGNMENT_MANAGER:GetHotbar(hotbarCategory)
            if hotbar ~= nil then
                for actionSlotIndex, slotData in hotbar:SlotIterator() do
                    if slotData:IsStillValid() then
                        local skilldata = slotData:GetPlayerSkillData()
                        if skilldata ~= nil then
                            if skilldata:IsActive() then
                                if slotData:GetActionId() == MoltenWhipID then
                                    bSkillExist = true
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    if bSkillExist then
        bSkillSloted = true
    else
        bSkillSloted = false
    end
    VanSnitzasSeethingFuryUI:SetHidden(true)
end
-------------------------------------------------------------------------------------------------
local function GetSeethingFuryBuffState()
    for i = 1, GetNumBuffs("player") do
        --- buffIndex wants luaindex so passing integer emits a warning
        --- @diagnostic disable-next-line: param-type-mismatch
        local _, _, _, _, stackCount, _, _, _, _, _, abilityId = GetUnitBuffInfo("player", i)
        if abilityId == SeethingFuryBuffID then
            return true, stackCount
        end
    end
    return false, 0
end

local function OnCombatEvent(_, result, _, _, _, _, sourceName, sourceType, targetName, targetType, hitValue, powerType,
    damageType, log, sourceUnitId, targetUnitId, abilityId, overflow)
    -- Auto-reset position mode when ability is used
    if bPositionMode then
        VSSF:TogglePositionMode(false)
        -- d("[VanSnitzas-SeethingFury] Position Mode deactivated by combat")
    end

    -- Update Seething Fury UI
    local LB = VanSnitzasSeethingFuryUI:GetNamedChild("Info")
    local LS = VanSnitzasSeethingFuryUI:GetNamedChild("Stack")
    local progressBar = VanSnitzasSeethingFuryUI:GetNamedChild("Progress")
    LS:SetText((hitValue))
    VanSnitzasSeethingFuryUI:SetHidden(false)
    local highColor = VSSF.SV_ACC.UI_COLOR_HIGH
    LB:SetColor(highColor.r, highColor.g, highColor.b, VSSF.SV_ACC.UI_ALPHA)
    LS:SetColor(highColor.r, highColor.g, highColor.b, VSSF.SV_ACC.UI_ALPHA)
    progressBar:SetFillColor(highColor.r, highColor.g, highColor.b, highColor.a)

    -- Start progress ring cooldown
    local buffDurationMS = GetAbilityDuration(SeethingFuryID)
    BuffStartTime = (GetGameTimeMilliseconds() / 1000) + (buffDurationMS / 1000)
    progressBar:StartCooldown(buffDurationMS, buffDurationMS, CD_TYPE_RADIAL, CD_TIME_TYPE_TIME_UNTIL, false)
end

local function UpdateUI()
    -- Don't interfere when position mode is active
    if bPositionMode then
        return
    end
    local foundSeethingFuryBuffID, stackCount = GetSeethingFuryBuffState()

    local DURATION = 0
    if foundSeethingFuryBuffID then
        DURATION = BuffStartTime - (GetGameTimeMilliseconds() / 1000)
    end

    if DURATION <= 0 then
        DURATION = 0
    end
    local LB = VanSnitzasSeethingFuryUI:GetNamedChild("Info")
    local LS = VanSnitzasSeethingFuryUI:GetNamedChild("Stack")
    local progressBar = VanSnitzasSeethingFuryUI:GetNamedChild("Progress")
    LB:SetHidden(not VSSF.SV_ACC.UI_SHOW_TIME)
    LS:SetHidden(not VSSF.SV_ACC.UI_SHOW_STACK)

    LB:SetText(string.format("%.0f", DURATION))
    if DURATION == 0 then
        -- Hide UI when buff expires
        VanSnitzasSeethingFuryUI:SetHidden(true)
        LS:SetText((0))
    elseif DURATION < VSSF.SV_ACC.UI_WARNING_TIME then
        -- Warning phase: less than warning time remaining
        VanSnitzasSeethingFuryUI:SetHidden(false)
        local warningColor = VSSF.SV_ACC.UI_COLOR_WARNING
        LB:SetColor(warningColor.r, warningColor.g, warningColor.b, VSSF.SV_ACC.UI_ALPHA)
        LS:SetColor(warningColor.r, warningColor.g, warningColor.b, VSSF.SV_ACC.UI_ALPHA)
        progressBar:SetFillColor(warningColor.r, warningColor.g, warningColor.b, warningColor.a)
    end
end

local lastUpdateTime = GetGameTimeMilliseconds()
function VSSF:onRootFrameUpdate()
    local ms = GetGameTimeMilliseconds()
    if ms < lastUpdateTime then
        return
    end
    lastUpdateTime = ms + 200
    if bSkillSloted then
        UpdateUI()
    end
end

local function OnPlayerActivated()
    VSSF:CheckSkillLines()
end

function VSSF:OnMoveStop()
    VSSF.SV_ACC.UI_LEFT = VanSnitzasSeethingFuryUI:GetLeft()
    VSSF.SV_ACC.UI_TOP = VanSnitzasSeethingFuryUI:GetTop()
end

function VSSF:SetPosition()
    if VSSF.SV_ACC.UI_LEFT == -1 or VSSF.SV_ACC.UI_TOP == -1 then
        -- Center UI on first load
        local screenWidth = GuiRoot:GetWidth()
        local screenHeight = GuiRoot:GetHeight()
        VSSF.SV_ACC.UI_LEFT = (screenWidth / 2) - 50  -- Center minus half UI width
        VSSF.SV_ACC.UI_TOP = (screenHeight / 2) - 50 -- Center minus half UI height
    end
    
    VanSnitzasSeethingFuryUI:ClearAnchors()
    VanSnitzasSeethingFuryUI:SetAnchor(TOPLEFT, GuiRoot, TOPLEFT, VSSF.SV_ACC.UI_LEFT, VSSF.SV_ACC.UI_TOP)
    VanSnitzasSeethingFuryUI:SetAlpha(VSSF.SV_ACC.UI_ALPHA)
    VanSnitzasSeethingFuryUI:SetScale(VSSF.SV_ACC.UI_SIZE)
end

-- Position Mode Toggle Function
function VSSF:TogglePositionMode(enabled)
    bPositionMode = enabled

    if enabled then
        -- Show 3-minute positioning ring
        VanSnitzasSeethingFuryUI:SetHidden(false)

        local progressBar = VanSnitzasSeethingFuryUI:GetNamedChild("Progress")
        local LB = VanSnitzasSeethingFuryUI:GetNamedChild("Info")
        local LS = VanSnitzasSeethingFuryUI:GetNamedChild("Stack")

        local highColor = VSSF.SV_ACC.UI_COLOR_HIGH
        LB:SetColor(highColor.r, highColor.g, highColor.b, VSSF.SV_ACC.UI_ALPHA)
        LS:SetColor(highColor.r, highColor.g, highColor.b, VSSF.SV_ACC.UI_ALPHA)
        progressBar:SetFillColor(highColor.r, highColor.g, highColor.b, highColor.a)

        -- Start 3-minute cooldown
        local threeMins = 180000
        progressBar:StartCooldown(threeMins, threeMins, CD_TYPE_RADIAL, CD_TIME_TYPE_TIME_UNTIL, false)
        -- Set position mode labels
        if LB then
            LB:SetText("14")
        end
        if LS then
            LS:SetText("3")
        end

        -- Auto-reset timer after 3 minutes
        positionModeTimer = zo_callLater(function()
            VSSF:TogglePositionMode(false)
        end, threeMins)

    else
        -- Position mode deactivated
        if positionModeTimer then
            zo_removeCallLater(positionModeTimer)
            positionModeTimer = nil
        end

        -- Save position
        VSSF.SV_ACC.UI_LEFT = VanSnitzasSeethingFuryUI:GetLeft()
        VSSF.SV_ACC.UI_TOP = VanSnitzasSeethingFuryUI:GetTop()

        VanSnitzasSeethingFuryUI:SetHidden(true)
    end
end

local function SkillLineAdded(_, _skillType_, _skillLineIndex_, _advised_)
    VSSF:CheckSkillLines()
end

-- Check skill lines for Molten Whip
function VSSF:CheckSkillLines()
    local function CheckByClassID(_classId_)
        for _classSkillLineIndex_ = 1, GetNumSkillLinesForClass(_classId_), 1 do
            local _skillLineId_ = GetSkillLineIdForClass(_classId_, _classSkillLineIndex_)
            local _skillType_, _skillLineIndex_ = GetSkillLineIndicesFromSkillLineId(_skillLineId_)
            local _rank_, _isAdvised_, _isActive_, _isDiscovered_, _isAccountSkill_, _isInTraining_ =
                GetSkillLineDynamicInfo(_skillType_, _skillLineIndex_)
            if _isActive_ then
                for _skillIndex_ = 1, GetNumSkillAbilities(_skillType_, _skillLineIndex_), 1 do
                    if not IsSkillAbilityPassive(_skillType_, _skillLineIndex_, _skillIndex_) and
                        IsSkillAbilityPurchased(_skillType_, _skillLineIndex_, _skillIndex_) then
                        local _showUpgrade_ = false
                        local _abilityId_ =
                            GetSkillAbilityId(_skillType_, _skillLineIndex_, _skillIndex_, _showUpgrade_)
                        if _abilityId_ == MoltenWhipID then
                            CheckHotbar()
                        end
                    end
                end
            end
        end
    end
    if HasAccessToSubclassing() then
        for index = 1, GetNumClasses(), 1 do
            local _classId_ = GetClassIdByIndex(index)
            CheckByClassID(GetClassIdByIndex(_classId_))
        end
    else
        CheckByClassID(GetUnitClassId('player'))
    end
end
local defaultSV_ACC = {
    UI_LEFT = -1,
    UI_TOP = -1,
    UI_ALPHA = 1,
    UI_SIZE = 1.7,
    UI_SHOW_TIME = false,
    UI_SHOW_STACK = true,
    UI_WARNING_TIME = 4,
    UI_COLOR_HIGH = {
        r = 0,
        g = 1,
        b = 0,
        a = 1
    }, -- Green for > warning time
    UI_COLOR_WARNING = {
        r = 1,
        g = 0,
        b = 0,
        a = 1
    } -- Red for < warning time
}
-------------------------------------------------------------------------------------------------
--
-------------------------------------------------------------------------------------------------
function VSSF.init(event, addonName)
    if addonName ~= VSSF.Name then
        return
    end
    EVENT_MANAGER:UnregisterForEvent(VSSF.Name, EVENT_ADD_ON_LOADED)
    VSSF.SV_ACC = ZO_SavedVars:NewAccountWide(VSSF.SavedVar, 1, nil, defaultSV_ACC)

    -- Always disable position mode on startup
    bPositionMode = false
    if positionModeTimer then
        zo_removeCallLater(positionModeTimer)
        positionModeTimer = nil
    end

    VSSF:InitMenu()
    EVENT_MANAGER:RegisterForEvent(VSSF.Name, EVENT_PLAYER_ACTIVATED, OnPlayerActivated)
    -- Combat Events
    EVENT_MANAGER:RegisterForEvent(VSSF.Name, EVENT_COMBAT_EVENT, OnCombatEvent)
    EVENT_MANAGER:AddFilterForEvent(VSSF.Name, EVENT_COMBAT_EVENT, REGISTER_FILTER_ABILITY_ID, SeethingFuryBuffID)
    EVENT_MANAGER:AddFilterForEvent(VSSF.Name, EVENT_COMBAT_EVENT, REGISTER_FILTER_SOURCE_COMBAT_UNIT_TYPE,
        COMBAT_UNIT_TYPE_PLAYER)
    -- Hotbar Check
    EVENT_MANAGER:RegisterForEvent(VSSF.Name, EVENT_ACTION_SLOTS_ALL_HOTBARS_UPDATED, function()
        CheckHotbar()
    end)
    VSSF:SetPosition()
end
EVENT_MANAGER:RegisterForEvent(VSSF.Name, EVENT_ADD_ON_LOADED, VSSF.init)
