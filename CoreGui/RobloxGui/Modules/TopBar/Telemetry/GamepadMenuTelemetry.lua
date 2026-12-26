local TelemetryService = game:GetService("TelemetryService")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")

local parent = script.Parent.Parent
local gamepadMenu = parent.Components.Presentation.GamepadMenu
local EnumGamepadMenuOptions = require(gamepadMenu.EnumGamepadMenuOptions)
local telemetryServicePlaySessionInfoEnabled = game:GetEngineFeature("TelemetryServicePlaySessionInfoEnabled")
local throttlingPercentage = game:DefineFastInt("GamepadMenuActionThrottleHundrethsPercent", 0)

local function mapProp(p, callback) -- 2 equivalent calls inferred from this helper
	return if p ~= nil then callback(p) else nil
end

local GamepadMenuTelemetry = ({})
GamepadMenuTelemetry.__index = GamepadMenuTelemetry

function GamepadMenuTelemetry.new()
	local self = {}

	return setmetatable(self, GamepadMenuTelemetry)
end
function GamepadMenuTelemetry.onOptionSelected(data)
	local v = {
		eventName = "coreui_gamepad_menu_action",
		backends = { "EventIngest" },
		throttlingPercentage = throttlingPercentage,
		lastUpdated = { 25, 4, 30 },
		description = "Event fired from the client every time GamepadMenu Options are Selected",
		links = "https://github.rbx.com/Roblox/proto-schemas/pull/5803",
	}

	local standardizedFields = {
		Enum.TelemetryStandardizedField.AddPlaceId,
		Enum.TelemetryStandardizedField.AddUniverseId,
		Enum.TelemetryStandardizedField.AddSessionInfo,
	}
	local customFields = {
		menu_option_name = data.menuOptionName,
		used_shortcut = mapProp(data.usedShortcut, tostring), -- inferred equivalent call
		is_toggle_open = mapProp(data.isToggleOpen, tostring), -- inferred equivalent call
	}
	if telemetryServicePlaySessionInfoEnabled then
		table.insert(standardizedFields, Enum.TelemetryStandardizedField.AddPlaySessionId)
	else
		standardizedFields = {
			Enum.TelemetryStandardizedField.AddPlaceId,
			Enum.TelemetryStandardizedField.AddUniverseId,
			Enum.TelemetryStandardizedField.AddSessionInfo,
		}
		customFields.playsessionid = RbxAnalyticsService:GetPlaySessionId()
	end

	TelemetryService:LogEvent(v, { standardizedFields = standardizedFields, customFields = customFields })
end

GamepadMenuTelemetry.default = GamepadMenuTelemetry.new()

return GamepadMenuTelemetry