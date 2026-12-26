local SocialLuaAnalytics = script:FindFirstAncestor("SocialLuaAnalytics")
local parent = SocialLuaAnalytics.Parent

local React = require(parent.React)

local Timers = require(script.Parent.Timers)
local SimpleTimer = require(script.Parent.SimpleTimer)

local function useLoadingTimers(p)
	local ref = React.useRef(Timers(p))
	return ref.current
end

return useLoadingTimers