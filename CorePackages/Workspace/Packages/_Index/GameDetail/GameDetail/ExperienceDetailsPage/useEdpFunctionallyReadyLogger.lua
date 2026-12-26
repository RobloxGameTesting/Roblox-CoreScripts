local GameDetail = script:FindFirstAncestor("GameDetail")
local parent = GameDetail.Parent

local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector

local FetchGamePlayButtonData = require(parent.GamePlayButton).FetchGamePlayButtonData

local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local TimeToInteractiveTracker = require(parent.TimeToInteractiveTracker).TimeToInteractiveTracker
local Milestone = TimeToInteractiveTracker.Milestone

local PageGate = require(parent.PageGate)

local FFlagEDPTTIParityDefinitions = require(parent.SharedFlags).FFlagEDPTTIParityDefinitions

local function useEdpFunctionallyReadyLogger(p, p2: string?)
	local result = useSelector(function(p)
		if p2 then
			return FetchGamePlayButtonData.IsLoading(p, p2)
		end
		return true
	end)

	local ref
	if PageGate.FFlagEnablePLTPrefetchCallbacks then
		ref = React.useRef(false)
	end

	React.useEffect(function()
		if not result and p2 and p.trackOnce then
			p.trackOnce(Milestone.FunctionallyReady)
			if FFlagEDPTTIParityDefinitions then
				local markPlayButtonReady = p.markPlayButtonReady
				if markPlayButtonReady then
					markPlayButtonReady()
				end
			end
			if PageGate.FFlagEnablePLTPrefetchCallbacks and ref and not ref.current then
				ref.current = true
				PageGate.signal(PageGate.Page.ExperienceDetail, PageGate.Milestone.FunctionallyReady)
			end
		end
	end, { result, p2, p })
end

return useEdpFunctionallyReadyLogger