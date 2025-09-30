VanSnitzasSeethingFury = VanSnitzasSeethingFury or {}
local VSSF = VanSnitzasSeethingFury

VSSF.Name = "VanSnitzas-SeethingFury"
-- AddonInfo
VSSF.NameMenu = "VanSnitza's Seething Fury Tracker"
VSSF.NameSpaced = "VanSnitzas_SeethingFury"
VSSF.Author = "@VanSnitza"
VSSF.SavedVar = "VSSFSaved"
VSSF.VersionDisplay = "1.2.0"

local MoltenWhipID = 20805
local SeethingFuryID = 122729
local BuffStartTime = 0
local bSkillSloted = false
local bPositionMode = false
local positionModeTimer = nil
--/script d(IsSlotItemConsumable( 1, HOTBAR_CATEGORY_PRIMARY) )
local HOTBAR_CATEGORY_SET =
{
    [HOTBAR_CATEGORY_PRIMARY] = true,
    [HOTBAR_CATEGORY_BACKUP] = true,
}
local bCombat = false
local function OnCombatState(_, inCombat)	
	bCombat = inCombat
	if bSkillSloted and VSSF.SV_ACC.UI_ONLYCOMBAT then
		if inCombat then
			VanSnitzasSeethingFuryUI:SetHidden(false)
		else
			VanSnitzasSeethingFuryUI:SetHidden(true)
		end
	end
end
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
		if not VSSF.SV_ACC.UI_ONLYCOMBAT then
			VanSnitzasSeethingFuryUI:SetHidden(false)
		end
		bSkillSloted = true
	else
		VanSnitzasSeethingFuryUI:SetHidden(true)
		bSkillSloted = false
	end
end
-------------------------------------------------------------------------------------------------
local function OnCombatEvent( _, result, _, _, _, _, sourceName, sourceType, targetName, targetType, hitValue, powerType, damageType, log, sourceUnitId, targetUnitId, abilityId, overflow )
	-- Position Mode Auto-Reset wenn echte Fähigkeit aktiviert wird
	if bPositionMode and (result == ACTION_RESULT_EFFECT_GAINED or result == ACTION_RESULT_DAMAGE) then
		VSSF:TogglePositionMode(false)
		d("[VanSnitzas-SeethingFury] Position Mode durch Kampf deaktiviert")
	end
	
	local LS = VanSnitzasSeethingFuryUI:GetNamedChild("Stack")
	local progressBar = VanSnitzasSeethingFuryUI:GetNamedChild("Progress")
	
	if result == ACTION_RESULT_EFFECT_GAINED and abilityId == SeethingFuryID then
		-- Seething Fury Buff Update - Stack und Timer setzen
		LS:SetText((hitValue))
		if hitValue == 0 then
			-- Bei Stack 0: Label ausblenden
			LS:SetHidden(true)
		else
			-- Nur anzeigen wenn Setting aktiviert und Stack > 0
			LS:SetHidden(not VSSF.SV_ACC.UI_SHOW_STACK)
			-- Stack Farben basierend auf Wert: 3=high, 2=mittel, 1=warning
			if hitValue == 3 then
				local highColor = VSSF.SV_ACC.UI_COLOR_HIGH
				LS:SetColor(highColor.r, highColor.g, highColor.b, VSSF.SV_ACC.UI_ALPHA)
			elseif hitValue == 2 then
				-- Mischfarbe zwischen high und warning für Stack 2
				local highColor = VSSF.SV_ACC.UI_COLOR_HIGH
				local warningColor = VSSF.SV_ACC.UI_COLOR_WARNING
				LS:SetColor((highColor.r + warningColor.r) / 2, (highColor.g + warningColor.g) / 2, (highColor.b + warningColor.b) / 2, VSSF.SV_ACC.UI_ALPHA)
			else
				local warningColor = VSSF.SV_ACC.UI_COLOR_WARNING
				LS:SetColor(warningColor.r, warningColor.g, warningColor.b, VSSF.SV_ACC.UI_ALPHA)
			end
		end		
		
		-- Progress Ring starten
		local buffDurationMS = GetAbilityDuration(SeethingFuryID)
		BuffStartTime = (GetGameTimeMilliseconds()/1000) + (buffDurationMS/1000)
		progressBar:StartCooldown(buffDurationMS, buffDurationMS, CD_TYPE_RADIAL, CD_TIME_TYPE_TIME_UNTIL, false)
		
	elseif result == ACTION_RESULT_EFFECT_FADED and abilityId == SeethingFuryID then
		-- Seething Fury Buff ist abgelaufen/verbraucht - Stack und Timer zurücksetzen
		LS:SetText("0")
		LS:SetHidden(true)
		BuffStartTime = 0
		-- Progress Bar auf 0 forcieren
		progressBar:StartCooldown(1, 1, CD_TYPE_RADIAL, CD_TIME_TYPE_TIME_UNTIL, false)
		zo_callLater(function() progressBar:StopCooldown() end, 50)
	end
end
local function UpdateUI()
	-- Position Mode hat Vorrang - nicht eingreifen
	if bPositionMode then
		return
	end
	
	local DURATION = BuffStartTime - (GetGameTimeMilliseconds()/1000)
	if DURATION <= 0 then 
		DURATION = 0 
	end			
	local LB = VanSnitzasSeethingFuryUI:GetNamedChild("Info")
	local progressBar = VanSnitzasSeethingFuryUI:GetNamedChild("Progress")
	local LS = VanSnitzasSeethingFuryUI:GetNamedChild("Stack")
	
	LB:SetText(string.format("%.0f", DURATION))		
	if DURATION == 0 then
		-- Bei 0 Sekunden: Time und Stack Labels ausblenden
		LB:SetHidden(true)
		LS:SetHidden(true)
		-- Ring in Warning-Farbe (normalerweise rot)
		local warningColor = VSSF.SV_ACC.UI_COLOR_WARNING
		progressBar:SetFillColor(warningColor.r, warningColor.g, warningColor.b, warningColor.a)
	elseif DURATION < VSSF.SV_ACC.UI_WARNING_TIME then
		-- Warning Phase: Weniger als warning time übrig
		LB:SetHidden(not VSSF.SV_ACC.UI_SHOW_TIME)
		LS:SetHidden(not VSSF.SV_ACC.UI_SHOW_STACK)
		local warningColor = VSSF.SV_ACC.UI_COLOR_WARNING
		LB:SetColor(warningColor.r, warningColor.g, warningColor.b, VSSF.SV_ACC.UI_ALPHA)
		progressBar:SetFillColor(warningColor.r, warningColor.g, warningColor.b, warningColor.a)
	else
		-- Normal Phase: Mehr als warning time übrig
		LB:SetHidden(not VSSF.SV_ACC.UI_SHOW_TIME)
		LS:SetHidden(not VSSF.SV_ACC.UI_SHOW_STACK)
		local highColor = VSSF.SV_ACC.UI_COLOR_HIGH
		LB:SetColor(highColor.r, highColor.g, highColor.b, VSSF.SV_ACC.UI_ALPHA)				
		progressBar:SetFillColor(highColor.r, highColor.g, highColor.b, highColor.a)
	end
end
local function ToggleUI(oldState, newState)
	if bSkillSloted then 
		if newState == SCENE_SHOWN then			--bCombat
			if VSSF.SV_ACC.UI_ONLYCOMBAT and bCombat then
				VanSnitzasSeethingFuryUI:SetHidden(false)
			else
				VanSnitzasSeethingFuryUI:SetHidden(false)
			end
		elseif newState == SCENE_HIDDEN then
			VanSnitzasSeethingFuryUI:SetHidden(true)
		end
	end
end
local lastUpdateTime = GetGameTimeMilliseconds()
function VSSF:onRootFrameUpdate()
	local ms = GetGameTimeMilliseconds()
	if ms < lastUpdateTime then return end  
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
	if VSSF.SV_ACC.UI_LEFT ~= -250 and VSSF.SV_ACC.UI_TOP ~= 0 then
		VanSnitzasSeethingFuryUI:ClearAnchors()
		VanSnitzasSeethingFuryUI:SetAnchor(TOPLEFT, GuiRoot, TOPLEFT, VSSF.SV_ACC.UI_LEFT, VSSF.SV_ACC.UI_TOP)
	end
	VanSnitzasSeethingFuryUI:SetAlpha(VSSF.SV_ACC.UI_ALPHA)
	VanSnitzasSeethingFuryUI:SetScale(VSSF.SV_ACC.UI_SIZE)
end

-- Position Mode Toggle Funktion
function VSSF:TogglePositionMode(enabled)
	bPositionMode = enabled
	-- Position Mode wird NICHT gespeichert - nur temporär aktiv
	
	if enabled then
		-- Position Mode aktiviert: 3-Minuten Ring anzeigen
		VanSnitzasSeethingFuryUI:SetHidden(false)
		
		local progressBar = VanSnitzasSeethingFuryUI:GetNamedChild("Progress")
		local LB = VanSnitzasSeethingFuryUI:GetNamedChild("Info")
		local LS = VanSnitzasSeethingFuryUI:GetNamedChild("Stack")
		
		-- 3-Minuten Cooldown starten
		local threeMins = 180000 -- 3 Minuten in Millisekunden
		progressBar:StartCooldown(threeMins, threeMins, CD_TYPE_RADIAL, CD_TIME_TYPE_TIME_UNTIL, false)
		progressBar:SetFillColor(0, 1, 0, 0.8) -- Grün für Position Mode
		
		-- Labels für Position Mode setzen
		if LB then
			LB:SetText("14")
			LB:SetColor(0, 1, 0, 1)
			LB:SetHidden(false)
		end
		if LS then
			LS:SetText("3")
			LS:SetColor(0, 1, 0, 1)
			LS:SetHidden(false)
		end
		
		-- Auto-Reset Timer nach 3 Minuten
		positionModeTimer = zo_callLater(function()
			VSSF:TogglePositionMode(false)
			d("[VanSnitzas-SeethingFury] Position Mode automatisch deaktiviert")
		end, threeMins)
		
		d("[VanSnitzas-SeethingFury] Position Mode aktiviert - Ring ist bewegbar für 3 Minuten")
	else
		-- Position Mode deaktiviert
		if positionModeTimer then
			zo_removeCallLater(positionModeTimer)
			positionModeTimer = nil
		end
		
		-- Position speichern
		VSSF.SV_ACC.UI_LEFT = VanSnitzasSeethingFuryUI:GetLeft()
		VSSF.SV_ACC.UI_TOP = VanSnitzasSeethingFuryUI:GetTop()
		
		-- Normale Visibility-Logik wiederherstellen
		if not bSkillSloted or (VSSF.SV_ACC.UI_ONLYCOMBAT and not bCombat) then
			VanSnitzasSeethingFuryUI:SetHidden(true)
		end
		
		d("[VanSnitzas-SeethingFury] Position gespeichert: " .. VSSF.SV_ACC.UI_LEFT .. ", " .. VSSF.SV_ACC.UI_TOP)
	end
end
local function SkillLineAdded(_, _skillType_, _skillLineIndex_, _advised_)
	VSSF:CheckSkillLines()
end
-- Prepeare for subclasing
function VSSF:CheckSkillLines() -- /script VSSFury:CheckSkillLines()	
	local function CheckByClassID(_classId_)			
		for _classSkillLineIndex_ = 1, GetNumSkillLinesForClass(_classId_), 1 do 
			local _skillLineId_ = GetSkillLineIdForClass(_classId_, _classSkillLineIndex_)				
			local _skillType_, _skillLineIndex_ = GetSkillLineIndicesFromSkillLineId(_skillLineId_)				
			local _rank_, _isAdvised_, _isActive_, _isDiscovered_, _isAccountSkill_, _isInTraining_ =  GetSkillLineDynamicInfo(_skillType_, _skillLineIndex_)
			-- Active skill lines
			if _isActive_ then
				--d(GetSkillLineNameById(_skillLineId_))
				for _skillIndex_ = 1, GetNumSkillAbilities(_skillType_, _skillLineIndex_), 1 do				
					if not IsSkillAbilityPassive(_skillType_, _skillLineIndex_, _skillIndex_) 
					and IsSkillAbilityPurchased(_skillType_, _skillLineIndex_, _skillIndex_) then						
						local _showUpgrade_ = false
						local _abilityId_ = GetSkillAbilityId(_skillType_, _skillLineIndex_, _skillIndex_, _showUpgrade_)
						--d(zo_strformat("[<<1>>] Name[<<2>>]", _abilityId_, GetAbilityName(_abilityId_)))
						if _abilityId_ == MoltenWhipID then
							CheckHotbar()
						end
					end
				end	
			end			
		end	
	end
	if HasAccessToSubclassing() then
		-- Check
		for index = 1, GetNumClasses(), 1 do
			local _classId_ = GetClassIdByIndex(index)			
			CheckByClassID(GetClassIdByIndex(_classId_))			
		end		
	else
		CheckByClassID(GetUnitClassId('player'))
	end
end
local defaultSV_ACC = {	
	UI_LEFT = -250,
	UI_TOP  = 0,
	UI_ALPHA = 1,
	UI_SIZE = 1.0,
	UI_ONLYCOMBAT = false,
	UI_SHOW_TIME = true,
	UI_SHOW_STACK = true,
	UI_WARNING_TIME = 4,
	UI_COLOR_HIGH = {r = 0, g = 1, b = 0, a = 1},     -- Grün für > warning time
	UI_COLOR_WARNING = {r = 1, g = 0, b = 0, a = 1},  -- Rot für < warning time
}
-------------------------------------------------------------------------------------------------
--
-------------------------------------------------------------------------------------------------
function VSSF.init(event, addonName)	
	if addonName ~= VSSF.Name then
		return 
	end
	EVENT_MANAGER:UnregisterForEvent(VSSF.Name, 	EVENT_ADD_ON_LOADED)	
	--
	VSSF.SV_ACC = ZO_SavedVars:NewAccountWide(VSSF.SavedVar, 1, nil, defaultSV_ACC)	
	
	-- Position Mode beim Start immer deaktiviert
	bPositionMode = false
	if positionModeTimer then
		zo_removeCallLater(positionModeTimer)
		positionModeTimer = nil
	end
	
	VSSF:InitMenu()
	--
	EVENT_MANAGER:RegisterForEvent(VSSF.Name, EVENT_PLAYER_ACTIVATED, OnPlayerActivated)
	-- Hide on opening menu
	SCENE_MANAGER:GetScene("hud"):RegisterCallback("StateChange", ToggleUI)
	SCENE_MANAGER:GetScene("hudui"):RegisterCallback("StateChange", ToggleUI)
	-- Combat Events
	EVENT_MANAGER:RegisterForEvent(VSSF.Name, EVENT_COMBAT_EVENT, OnCombatEvent)	
	EVENT_MANAGER:AddFilterForEvent(VSSF.Name, EVENT_COMBAT_EVENT, REGISTER_FILTER_ABILITY_ID, SeethingFuryID)
	EVENT_MANAGER:AddFilterForEvent(VSSF.Name, EVENT_COMBAT_EVENT, REGISTER_FILTER_SOURCE_COMBAT_UNIT_TYPE, COMBAT_UNIT_TYPE_PLAYER)	
	-- Combat State
	EVENT_MANAGER:RegisterForEvent(VSSF.Name, EVENT_PLAYER_COMBAT_STATE, 	OnCombatState)	
	-- Hotbar Check		
	EVENT_MANAGER:RegisterForEvent(VSSF.Name, EVENT_ACTION_SLOTS_ALL_HOTBARS_UPDATED, function() CheckHotbar() end)
	--
	VSSF:SetPosition()
end
EVENT_MANAGER:RegisterForEvent(VSSF.Name, EVENT_ADD_ON_LOADED, VSSF.init)
