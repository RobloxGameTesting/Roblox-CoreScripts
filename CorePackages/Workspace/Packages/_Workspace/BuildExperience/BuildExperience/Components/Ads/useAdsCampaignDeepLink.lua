local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local FFlagBuildAdsNotificationRouting = require(parent.SharedFlags).FFlagBuildAdsNotificationRouting
local SignalsReact = require(parent.SignalsReact)
local GetAdsCampaignDeepLinkStore = require(BuildExperience.Stores.GetAdsCampaignDeepLinkStore)
local AdCampaignEligibility = require(parent.DataHydration.AdCampaignEligibility)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)

local function useAdsCampaignDeepLink(data)
	local requestStore = data.requestStore or GetAdsCampaignDeepLinkStore(false)
	local eligibilityStore = data.eligibilityStore or AdCampaignEligibility.getAdCampaignEligibilityStore(false)
	local sendEvent = data.sendEvent or sendBuildExperienceEvent
	local chat = React.useMemo(function()
		return requestStore.createChat()
	end, { requestStore })
	local scopeRevision = SignalsReact.useSignalState(chat.getScopeRevision)
	local ref = React.useRef(data.onOpen)
	ref.current = data.onOpen

	React.useEffect(function()
		if FFlagBuildAdsNotificationRouting then
			chat.updateScope(data.universeId, data.sessionId, data.isPageVisible, data.canPresent)
		else
			chat.updateScope(data.universeId, data.sessionId, data.isPageVisible)
		end
	end, { chat, data.universeId, data.sessionId, data.isPageVisible, data.canPresent })

	React.useEffect(function()
		return chat.connect(eligibilityStore, sendEvent, function(p)
			return ref.current(p)
		end)
	end, { chat, eligibilityStore, sendEvent })

	return React.useMemo(function()
		return {
			scopeRevision = scopeRevision,
			clearPresentedRequest = chat.clearPresentedRequest,
			getPresentedRequestId = chat.getPresentedRequestId,
			startCreate = chat.startCreate,
			finishCreate = chat.finishCreate,
		}
	end, { chat, scopeRevision })
end

return useAdsCampaignDeepLink