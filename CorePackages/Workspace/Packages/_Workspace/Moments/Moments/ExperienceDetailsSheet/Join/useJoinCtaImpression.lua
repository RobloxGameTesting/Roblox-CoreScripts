local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local MomentsCommon = require(parent.MomentsCommon)
local VerticalPager = require(Moments.Components.VerticalPager)
local useMomentsSession = require(Moments.Stores.GetMomentsStore.MomentsSessionContext).useMomentsSession
local makeJoinImpressionFields = require(Moments.Analytics.makeJoinImpressionFields)
local MomentImpressionMemory = require(Moments.Components.Feed.Items.Moment.MomentImpressionMemory)
local FFlagMomentsFixOverlayRemountImpressions = require(Moments.Flags.FFlagMomentsFixOverlayRemountImpressions)

local Analytics = MomentsCommon.Analytics
local EventNames = Analytics.EventNames

local useSignalState = SignalsReact.useSignalState
local useVerticalPager = VerticalPager.useVerticalPager
local usePagerItem = VerticalPager.usePagerItem

local function useJoinCtaImpression(a: boolean, b: boolean)
	local verticalPager = useVerticalPager()
	local pagerItem = usePagerItem()
	local momentsSession = useMomentsSession()

	local item = pagerItem.item

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p): boolean
			if item == nil then
				return false
			end
			return verticalPager.store.getCurrentItem(p) == item
		end)
	end, { verticalPager, item })

	local current = useSignalState(computed)

	local ref = if FFlagMomentsFixOverlayRemountImpressions
		then MomentImpressionMemory.useImpressionRef("joinCta")
		else React.useRef(false)
	React.useEffect(function()
		local refCurrent = ref.current
		ref.current = current

		if not b or a then
			return
		end
		if not current or refCurrent then
			return
		end

		if item == nil or item.kind ~= "moment" then
			return
		end

		local joinImpressionFields = makeJoinImpressionFields(item.moment, momentsSession.getSessionSource(false))
		if joinImpressionFields ~= nil then
			Analytics.fireAnalyticsEvent(EventNames.FeedExperienceJoinImpression, joinImpressionFields)
		end
	end, { current, b, a, item, momentsSession })
end

return useJoinCtaImpression