local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent
local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
local sendAXStat = AvatarExperienceAnalytics.sendAXStat
local AnalyticsService = AvatarExperienceAnalytics.AnalyticsService
local LuauPolyfill = require(parent.LuauPolyfill)
local FFlagAXSendModelMismatchCounter = require(AvatarExperienceCatalog.Flags.FFlagAXSendModelMismatchCounter)

local function makeAXResponseHandler(object, callback, p)
	local latencyCounter = if p then p.latencyCounter else nil
	local modelMismatchCounter = if p then p.modelMismatchCounter else nil

	local now = if latencyCounter then os.clock() else nil
	local promise = object:andThen(function(p)
		if latencyCounter and now then
			local now2 = os.clock()
			sendAXStat({
				statName = latencyCounter,
				deltaMs = (now2 - now) * 1000,
			})
		end

		local v, message = callback(if p then p.responseBody else nil)
		if message then
			if FFlagAXSendModelMismatchCounter and modelMismatchCounter then
				AnalyticsService.EventStream:sendEventDeferred(
					modelMismatchCounter,
					"marketplaceModelMismatchMetric",
					{}
				)
			end

			warn(message)
		end

		return v
	end)

	return promise
end

return makeAXResponseHandler