local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Localization = require(parent.Localization)
local React = require(parent.React)
local RealtimeDelivery = require(parent.RealtimeDelivery)
local SignalsReact = require(parent.SignalsReact)

local GetMomentsUsageStore = require(Moments.Stores.GetMomentsUsageStore)
local logMomentsTimeLimitShown = require(Moments.Analytics.logMomentsTimeLimitShown)
local MomentsTimeLimitView = require(script.Parent.MomentsTimeLimitView)

local useLocalization = Localization.Hooks.useLocalization

local v = {
	title = "Feature.Moments.Label.TimeLimitReachedTitle",
	description = "Feature.Moments.Description.TimeLimitReachedBody",
}

local v2 = {
	title = "Feature.Moments.Label.MomentsOffTitle",
	description = "Feature.Moments.Description.MomentsOffBody",
}

local function isLimitChange(p): boolean -- 1 equivalent call inferred from this helper
	local settingsChanged = if type(p) == "table" then p.SettingsChanged else nil
	return type(settingsChanged) == "table" and table.find(settingsChanged, "MomentsUsageLimit") ~= nil
end

local function useMomentsTimeLimitViewModel()
	local momentsUsageStore = GetMomentsUsageStore(false)
	local signalState = SignalsReact.useSignalState(momentsUsageStore.getLimitSeconds)
	local flag = signalState == 0
	local localization = useLocalization(if flag then v2 else v)

	React.useEffect(function()
		logMomentsTimeLimitShown(signalState)
	end, { flag })

	RealtimeDelivery.useRealtimeNamespace("UserSettingsChanged", function(p)
		if isLimitChange(p) then -- inferred equivalent call
			momentsUsageStore.checkForMoreTime()
		end
	end, { momentsUsageStore })

	RealtimeDelivery.useRealtimeConnectionStateChanged(
		"UserSettingsChanged",
		function(_, flag)
			if flag then
				momentsUsageStore.checkForMoreTime()
			end
		end,
		{ momentsUsageStore }
	)

	return {
		title = localization.title,
		description = localization.description,
	}
end

return useMomentsTimeLimitViewModel