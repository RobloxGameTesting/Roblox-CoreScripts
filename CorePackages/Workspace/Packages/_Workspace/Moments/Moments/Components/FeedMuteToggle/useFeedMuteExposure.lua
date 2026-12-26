local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)

local FStringMomentsFeedMuteIxpLayer = require(Moments.Flags.FStringMomentsFeedMuteIxpLayer)
local useIsSettledActiveMoment = require(script.Parent.useIsSettledActiveMoment)

local function useFeedMuteExposure()
	local current = useIsSettledActiveMoment()
	local ref = React.useRef(false)

	React.useEffect(function()
		local refCurrent = ref.current
		ref.current = current
		if current and not refCurrent then
			MomentsCommon.Utils.logMomentsLayerExposure(FStringMomentsFeedMuteIxpLayer)
		end
	end, { current })
end

return useFeedMuteExposure