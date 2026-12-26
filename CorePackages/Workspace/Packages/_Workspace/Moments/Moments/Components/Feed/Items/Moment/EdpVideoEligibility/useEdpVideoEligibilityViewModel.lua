local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local VerticalPagerContext = require(Moments.Components.VerticalPager.VerticalPagerContext)
local FeedTypes = require(Moments.Components.Feed.FeedTypes)
local GameGetPlayabilityStore = require(parent.DataHydration.GameGetPlayabilityStore)
local isVideoEligibleForPlayability = require(parent.VideoUtils).isVideoEligibleForPlayability

local useSignalState = SignalsReact.useSignalState
local useVerticalPager = VerticalPagerContext.useVerticalPager

local v = {
	data = Signals.createComputed(function()
		return nil
	end),
	status = Signals.createComputed(function()
		return "Ready"
	end),
}

local function useEdpVideoEligibilityViewModel(p)
	local verticalPager = useVerticalPager()
	local gameGetPlayabilityStore = GameGetPlayabilityStore(false)
	local universeId = tostring(p.universeId or 0)
	local flag = p.universeId ~= nil and p.universeId > 0
	local ref = React.useRef(false)

	local result = React.useMemo(function()
		if not flag then
			return v
		end
		return (gameGetPlayabilityStore.getAndFetchPlayability(universeId))
	end, { flag, gameGetPlayabilityStore, universeId })
	local signalState = useSignalState(result.data)
	local signalState2 = useSignalState(result.status)
	local videoEligibleForPlayability = isVideoEligibleForPlayability(signalState2 == "Ready", signalState)

	local status = (not flag or signalState2 == "Failed") and "Ineligible"
		or signalState2 ~= "Ready" and "Loading"
		or videoEligibleForPlayability and "Eligible"
		or "Ineligible"

	React.useEffect(function()
		if status ~= "Ineligible" or ref.current then
			return
		end

		for k, item in verticalPager.store.getItems(false) do
			if item.kind == "moment" and item.moment.momentId == p.momentId then
				ref.current = true
				verticalPager.removeItem(k)
				return
			end
		end
	end, { verticalPager, p.momentId, status })

	return { status = status }
end

return useEdpVideoEligibilityViewModel