VanSnitzasSeethingFury = VanSnitzasSeethingFury or {}
local VSSF = VanSnitzasSeethingFury

local optionsTable = {}

local function AddSendFeedBack()
    table.insert(optionsTable, {
        type = "button",
        name = "Donate",
        tooltip = "Main - EU Server",
        func = function()
              local function PrefillMail()
                ZO_MailSendToField:SetText(VSSF.Author)
                ZO_MailSendSubjectField:SetText(VSSF.NameSpaced)
                ZO_MailSendBodyField:TakeFocus()
              end
                SCENE_MANAGER:Show('mailSend')
                zo_callLater(PrefillMail, 250)
        end,
        width = "half",
        warning = "",	
    })
end
--
local function AddTexture(control, strIcon, strDesciption)
	table.insert(control, {
        type = "texture",
        image =  strIcon,
		tooltip = strDesciption,
        imageWidth = 32,
        imageHeight = 32,
        width = "half",
	})
end

local function AddDivider(control)
	table.insert(control, {
		type = "divider",
	})
end

local function AddSettings()
	table.insert(optionsTable, {
        type = "header",
        name = "Display Settings",
    })	
	table.insert(optionsTable, {
		type = "slider",
		name = "UI Scale",
		tooltip = "Scale of the UI element",
		min = 0.5,
		max = 2.0,
		step = 0.1,
		default = 1.0,	
		getFunc = function() return VSSF.SV_ACC.UI_SIZE end,
		setFunc = function(value)
			VSSF.SV_ACC.UI_SIZE = value
			VSSF:SetPosition()
		end,
	})
	table.insert(optionsTable, {
		type = "slider",
		name = "UI Alpha",
		tooltip = "Transparency of the UI element",
		min = 0.1,
		max = 1,
		step = 0.1,
		default = 1,	
		getFunc = function() return VSSF.SV_ACC.UI_ALPHA end,
		setFunc = function(value)
			VSSF.SV_ACC.UI_ALPHA = value
			VSSF:SetPosition()
		end,
	})
	table.insert(optionsTable, {
		type = "checkbox",
		name = "Show Time",
		tooltip = "Show remaining time on the progress ring",
		getFunc = function() return VSSF.SV_ACC.UI_SHOW_TIME end,
		setFunc = function(value) 
			VSSF.SV_ACC.UI_SHOW_TIME = value
		end,
	})
	table.insert(optionsTable, {
		type = "checkbox",
		name = "Show Stack",
		tooltip = "Show stack count next to the progress ring",
		getFunc = function() return VSSF.SV_ACC.UI_SHOW_STACK end,
		setFunc = function(value) 
			VSSF.SV_ACC.UI_SHOW_STACK = value
		end,
	})
	table.insert(optionsTable, {
		type = "checkbox",
		name = "Show Only in Combat",
		tooltip = "Only show the UI element during combat",
		getFunc = function() return VSSF.SV_ACC.UI_ONLYCOMBAT end,
		setFunc = function(value) 
			VSSF.SV_ACC.UI_ONLYCOMBAT = value
		end,
	})
	
	table.insert(optionsTable, {
        type = "header",
        name = "Color & Warning Settings",
    })
	table.insert(optionsTable, {
		type = "slider",
		name = "Warning Time Threshold",
		tooltip = "When remaining time falls below this value, colors switch to warning mode",
		min = 0,
		max = 10,
		step = 1,
		default = 4,	
		getFunc = function() return VSSF.SV_ACC.UI_WARNING_TIME end,
		setFunc = function(value)
			VSSF.SV_ACC.UI_WARNING_TIME = value
		end,
	})
	table.insert(optionsTable, {
		type = "colorpicker",
		name = "High Time Color",
		tooltip = "Color when remaining time is above warning threshold",
		getFunc = function()
			local color = VSSF.SV_ACC.UI_COLOR_HIGH
			return color.r, color.g, color.b, color.a
		end,
		setFunc = function(r, g, b, a)
			VSSF.SV_ACC.UI_COLOR_HIGH = {r = r, g = g, b = b, a = a}
		end,
		default = {r = 0, g = 1, b = 0, a = 1},
	})
	table.insert(optionsTable, {
		type = "colorpicker",
		name = "Warning Time Color",
		tooltip = "Color when remaining time is below warning threshold",
		getFunc = function()
			local color = VSSF.SV_ACC.UI_COLOR_WARNING
			return color.r, color.g, color.b, color.a
		end,
		setFunc = function(r, g, b, a)
			VSSF.SV_ACC.UI_COLOR_WARNING = {r = r, g = g, b = b, a = a}
		end,
		default = {r = 1, g = 0, b = 0, a = 1},
	})
	
	table.insert(optionsTable, {
        type = "header",
        name = "Position Settings",
    })
	table.insert(optionsTable, {
		type = "checkbox",
		name = "Position Mode",
		tooltip = "Enable positioning mode - shows a 3-minute ring that you can move around. Auto-resets when ability is used or after 3 minutes. Not saved - always starts disabled.",
		getFunc = function() return bPositionMode end,  -- Aktueller Status, nicht gespeichert
		setFunc = function(value) 
			VSSF:TogglePositionMode(value)
		end,
	})	
end

--
function VSSF:InitMenu()
	-- the panel for the addons menu
	local panelData = {
		type = "panel",
		name = VSSF.NameMenu,
		displayName = VSSF.NameSpaced,
		author = VSSF.Author,
		version = VSSF.VersionDisplay,
		registerForRefresh = true,
	}	
	
	AddSendFeedBack()
	AddSettings()	
		
    local addonpanel = LibAddonMenu2:RegisterAddonPanel(VSSF.NameSpaced, panelData)
    LibAddonMenu2:RegisterOptionControls(VSSF.NameSpaced, optionsTable)
			
	CALLBACK_MANAGER:RegisterCallback("LAM-PanelOpened", function(currentpanel) if addonpanel == currentpanel then VanSnitzasSeethingFuryUI:SetHidden(false) end end )
	CALLBACK_MANAGER:RegisterCallback("LAM-PanelClosed", function(currentpanel) if addonpanel == currentpanel then VanSnitzasSeethingFuryUI:SetHidden(true) end end )
end