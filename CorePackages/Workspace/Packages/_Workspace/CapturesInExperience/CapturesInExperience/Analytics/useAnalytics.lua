local parent = script.Parent.Parent
local parent2 = parent.Parent

local React = require(parent2.React)

local CapturesContext = require(parent.Context.CapturesContext)

local function useAnalytics()
	local captures = React.useContext(CapturesContext)

	return { fireEvent = captures.fireAnalyticsEvent }
end

return useAnalytics