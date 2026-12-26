local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local CampaignLocalizations = require(RobloxSubscriptionPurchaseApp.Store.CampaignLocalizations)
local CampaignStringsLoadingStatus = require(RobloxSubscriptionPurchaseApp.Enums.CampaignStringsLoadingStatus)

local function hasAllStrings(dict, items): boolean -- 1 equivalent call inferred from this helper
	for _, item in items do
		local entry = dict[item]
		if type(entry) ~= "string" or entry == "" then
			return false
		end
	end
	return true
end

local function useCampaignStringsLoading(p, items, duration: number)
	local getStringsLoadingStatus = CampaignLocalizations.getStringsLoadingStatus
	local signalState = SignalsReact.useSignalState(getStringsLoadingStatus)
	local allStrings = hasAllStrings(p, items) -- inferred equivalent call
	local flag = not allStrings
		and signalState ~= CampaignStringsLoadingStatus.Ready
		and signalState ~= CampaignStringsLoadingStatus.Unavailable
	local state, setState = React.useState(false)

	React.useEffect(function()
		if signalState ~= CampaignStringsLoadingStatus.Idle or not flag then
			return nil
		end
		setState(false)
		local thread = task.delay(duration, setState, true)
		return function()
			task.cancel(thread)
		end
	end, { signalState, flag, duration })

	local isPending = flag and (signalState == CampaignStringsLoadingStatus.Pending or not state)
	return {
		isLoading = isPending,
		isMissing = not isPending and not allStrings,
	}
end

return useCampaignStringsLoading