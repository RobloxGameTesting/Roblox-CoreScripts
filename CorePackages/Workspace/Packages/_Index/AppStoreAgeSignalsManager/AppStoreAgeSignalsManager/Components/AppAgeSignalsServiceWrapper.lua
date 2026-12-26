local AppStoreAgeSignalsManager = script:FindFirstAncestor("AppStoreAgeSignalsManager")
local parent = AppStoreAgeSignalsManager.Parent

local Promise = require(parent.Promise)
local AppAgeSignalsTelemetryConfigs = require(AppStoreAgeSignalsManager.Telemetry.AppAgeSignalsTelemetryConfigs)

local defineFastFlag = game:DefineFastFlag("EnableAppAgeSignalsService", false)

local AppAgeSignalsServiceWrapper = {}

function AppAgeSignalsServiceWrapper.isAvailable()
	if not defineFastFlag then
		return false
	end
	local success, result = pcall(function()
		return game:GetService("AppAgeSignalsService")
	end)
	if not success or not result then
		return false
	end
	local success2, result2 = pcall(function()
		return result:IsAvailable()
	end)
	if not success2 then
		AppAgeSignalsTelemetryConfigs.reportError({
			error = "IsAvailable threw: " .. tostring(result2),
			signalSource = "unknown",
		})
		return false
	end
	return result2
end
function AppAgeSignalsServiceWrapper.getAppAgeSignalsAsync()
	return Promise.new(function(resolve, reject)
		local success, result = pcall(function()
			return game:GetService("AppAgeSignalsService"):GetAppAgeSignalsAsync()
		end)

		if not success then
			reject(result)
			return
		end

		if result.Error and result.Error ~= "" then
			reject(result.Error)
			return
		end

		resolve(result.PlatformPayload)
	end)
end

return AppAgeSignalsServiceWrapper