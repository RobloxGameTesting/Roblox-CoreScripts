local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local useSignalState = SignalsReact.useSignalState

local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local useNetworking = AvatarExperienceCommon.Hooks.useNetworking
local sendAXCounterV2 = require(parent.AvatarExperienceAnalytics).sendAXCounterV2

local Constants = require(AvatarExperienceCatalog.Constants)

local createFaeFeatureAccessStore = require(script.Parent.createFaeFeatureAccessStore)

return function(data)
	local networking = useNetworking()

	React.useEffect(function()
		if data.getFetchStatus(false) ~= "idle" then
			return
		end
		data.fetch(networking):catch(function(err)
			if err then
				sendAXCounterV2(Constants.COUNTERS.FetchFaeFeatureAccessError)
			end
		end)
	end, { data, networking })

	return {
		canClaimFaeItem = useSignalState(data.getCanClaimFaeItem),

		showFaeUpsell = useSignalState(data.getShowFaeUpsell),

		fetchStatus = useSignalState(data.getFetchStatus),
	}
end