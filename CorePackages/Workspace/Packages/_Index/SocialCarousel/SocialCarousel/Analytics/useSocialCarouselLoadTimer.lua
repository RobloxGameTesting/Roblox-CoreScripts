local SocialCarousel = script:FindFirstAncestor("SocialCarousel")
local parent = SocialCarousel.Parent
local React = require(parent.React)
local Cryo = require(parent.Cryo)
local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)

local useLoadingTimers = SocialLuaAnalytics.Analytics.Timing.useLoadingTimers

return function(callback)
	local loadingTimers = useLoadingTimers({})
	local ref = React.useRef({})

	local onSuccessfulRender = React.useCallback(function(key: string)
		if ref.current[key] then
			return
		end

		ref.current = Cryo.Dictionary.join(ref.current, { [key] = true })

		local time = loadingTimers.getTime("carouselLoadingTime")
		callback(key, time)
	end, {})

	React.useEffect(function()
		loadingTimers.start("carouselLoadingTime")
	end, {})

	return { onSuccessfulRender = onSuccessfulRender }
end