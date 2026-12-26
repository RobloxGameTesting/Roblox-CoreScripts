local AuthAnalytics = script:FindFirstAncestor("AuthAnalytics")
local parent = AuthAnalytics.Parent
local LoggingProtocol = require(parent.LoggingProtocol)
local default = LoggingProtocol.default
local TelemetryConfigs = require(script.Parent.TelemetryConfigs)

local defineFastFlag = game:DefineFastFlag("LuaAppCredentialSheetEventStream", false)

local eventConfigs = {
	[TelemetryConfigs.IosAuthServiceLoginCredentialSheetShownConfig.eventName] = TelemetryConfigs.IosAuthServiceLoginCredentialSheetShownEventConfig,
	[TelemetryConfigs.IosAuthServiceLoginCredentialSheetPasswordSelectedConfig.eventName] = TelemetryConfigs.IosAuthServiceLoginCredentialSheetPasswordSelectedEventConfig,
	[TelemetryConfigs.IosAuthServiceLoginCredentialSheetPasskeySelectedConfig.eventName] = TelemetryConfigs.IosAuthServiceLoginCredentialSheetPasskeySelectedEventConfig,
	[TelemetryConfigs.IosAuthServiceLoginCredentialSheetErrorConfig.eventName] = TelemetryConfigs.IosAuthServiceLoginCredentialSheetErrorEventConfig,
	[TelemetryConfigs.IosAuthServiceLoginCredentialSheetDismissedConfig.eventName] = TelemetryConfigs.IosAuthServiceLoginCredentialSheetDismissedEventConfig,
	[TelemetryConfigs.IosAuthServiceLoginCredentialSheetLoginSuccessConfig.eventName] = TelemetryConfigs.IosAuthServiceLoginCredentialSheetLoginSuccessEventConfig,
	[TelemetryConfigs.IosAuthServiceLoginCredentialSheetLoginFailureConfig.eventName] = TelemetryConfigs.IosAuthServiceLoginCredentialSheetLoginFailureEventConfig,
	[TelemetryConfigs.IosAuthServiceLoginCredentialSheetUnavailableConfig.eventName] = TelemetryConfigs.IosAuthServiceLoginCredentialSheetUnavailableEventConfig,
}

local CredentialSheetTelemetry = {}

function CredentialSheetTelemetry.report(p, p2)
	default:logRobloxTelemetryCounter(p, 1, p2)

	if not defineFastFlag then
		return
	end

	local eventConfig = eventConfigs[p.eventName]
	if eventConfig == nil then
		return
	end

	default:logRobloxTelemetryEvent(eventConfig, nil, p2)
end

return CredentialSheetTelemetry