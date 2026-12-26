local AuthAnalytics = script:FindFirstAncestor("AuthAnalytics")
local parent = AuthAnalytics.Parent

local TelemetryConfigs = require(AuthAnalytics.RobloxTelemetry.TelemetryConfigs)
local LoginStatus = require(parent.RobloxAppEnums).LoginStatus

local SharedFlags = require(parent.SharedFlags)
local FFlagUseSignalsForAuthenticationStatus = SharedFlags.FFlagUseSignalsForAuthenticationStatus

local getAuthenticationStatusStore = if FFlagUseSignalsForAuthenticationStatus
	then require(parent.AuthenticationStatus).GetAuthenticationStatusStore
	else nil

local statusSet = {
	[LoginStatus.UNKNOWN] = true,
	[LoginStatus.LOGGED_OUT] = true,
	[LoginStatus.LOGGED_IN] = true,
}

local function normalizeAuthenticationStatusForTelemetry(status: string?): string? -- 1 equivalent call inferred from this helper
	if status == nil then
		return "NIL"
	end
	if statusSet[status] then
		return status
	end
	return "UNRECOGNIZED"
end

return function(p, object, callback)
	return function(object2)
		local status = if FFlagUseSignalsForAuthenticationStatus
			then getAuthenticationStatusStore(false).getStatus(false)
			else object2:getState().AuthenticationStatus.status

		if status == LoginStatus.LOGGED_IN then
			return
		end

		callback(p)
			:andThen(function(_)
				object:logRobloxTelemetryCounter(TelemetryConfigs.ValidCookieForNoCachedUserTelemetryConfig, 1, {
					authenticationStatus = normalizeAuthenticationStatusForTelemetry(status), -- inferred equivalent call
				})
			end)
			:catch(function(_) end)
	end
end