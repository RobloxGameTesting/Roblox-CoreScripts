local AppStoreAgeSignalsManager = script:FindFirstAncestor("AppStoreAgeSignalsManager")
local parent = AppStoreAgeSignalsManager.Parent

local Promise = require(parent.Promise)

local AppAgeSignalsServiceWrapper = require(script.Parent.AppAgeSignalsServiceWrapper)
local AppStoreAgeSignalsProvider = require(AppStoreAgeSignalsManager.Utils.AppStoreAgeSignalsProvider)
local AppAgeSignalsTelemetryConfigs = require(AppStoreAgeSignalsManager.Telemetry.AppAgeSignalsTelemetryConfigs)

local function requestAppAgeSignals()
	if not AppAgeSignalsServiceWrapper.isAvailable() then
		return Promise.reject("AppAgeSignalsService is not available")
	end

	return AppStoreAgeSignalsProvider.checkEligibility():andThen(function(p)
		if not p.eligible then
			return Promise.reject("User is not eligible for app age signals")
		end

		return AppAgeSignalsServiceWrapper.getAppAgeSignalsAsync()
			:andThen(function(p2)
				return AppStoreAgeSignalsProvider.publishResult(p.signalSource, p2, "Complete")
			end)
			:catch(function(err)
				AppAgeSignalsTelemetryConfigs.reportError({
					error = tostring(err),
					signalSource = p.signalSource,
				})
				return Promise.reject(err)
			end)
	end)
end

return { requestAppAgeSignals = requestAppAgeSignals }