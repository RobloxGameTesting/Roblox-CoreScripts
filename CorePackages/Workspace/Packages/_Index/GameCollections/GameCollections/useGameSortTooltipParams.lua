local GameCollections = script:FindFirstAncestor("GameCollections")

local parent = GameCollections.Parent
local React = require(parent.React)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useLocalization = require(parent.Localization).Hooks.useLocalization
local closeCentralOverlay = require(parent.CentralOverlay).Thunks.CloseCentralOverlay
local Responsive = require(parent.Responsive)
local usePreferredInput = Responsive.usePreferredInput
local DiscoveryTypes = require(parent.DiscoveryTypes)
local GameTopicIds = DiscoveryTypes.GameTopicIds
local OpenInfoPeekView = require(parent.DiscoveryRouting).OpenInfoPeekView
local OpenCloseOnlyInteractiveAlert = require(parent.DiscoveryRouting).OpenCloseOnlyInteractiveAlert

local function isSponsoredSort(p, flag: boolean): boolean -- 1 equivalent call inferred from this helper
	if flag then
		if p and p.topicId == GameTopicIds.Sponsored then
			return true
		end
	elseif p and p.gameSetTypeId == "27" then
		return true
	end

	return false
end

local function useGameSortTooltipParams(p, flag: boolean, p2: string?)
	local dispatch = useDispatch()
	local localization = useLocalization({
		SponsoredDisclosure = "CoreScripts.Ads.Label.SponsoredAdsDisclosureStatic",
		SponsoredTitle = "CoreScripts.Ads.Label.SponsoredAds",
	})
	local preferredInput = usePreferredInput()
	local sponsoredDisclosure = localization.SponsoredDisclosure
	local sponsoredTitle = localization.SponsoredTitle
	local sponsoredSort = isSponsoredSort(p, flag) -- inferred equivalent call

	local v = if sponsoredSort and p2 == nil then sponsoredDisclosure else p2
	local v2 = if sponsoredSort then sponsoredTitle else p and p.displayName or ""

	local callback = React.useCallback(function()
		if preferredInput == Responsive.Input.Touch then
			dispatch(OpenInfoPeekView(v2, v))
		else
			dispatch(OpenCloseOnlyInteractiveAlert(v2, v, function()
				return dispatch(closeCentralOverlay())
			end))
		end
	end, { v2, v, preferredInput })

	return callback, v
end

return useGameSortTooltipParams