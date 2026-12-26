local SocialBlockingModal = script:FindFirstAncestor("SocialBlockingModal")
local parent = SocialBlockingModal.Parent

local React = require(parent.React)

local AnalyticsSetup = require(script.Parent.AnalyticsSetup)

local function useSocialBlockingModalAnalytics(infoForAllEvents)
	local analyticsSetup = React.useMemo(function()
		return AnalyticsSetup({ infoForAllEvents = infoForAllEvents })
	end, { infoForAllEvents })
	return analyticsSetup
end

return useSocialBlockingModalAnalytics