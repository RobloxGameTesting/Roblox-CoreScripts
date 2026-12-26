local TrustedContacts = script:FindFirstAncestor("TrustedContacts")
local parent = TrustedContacts.Parent

local React = require(parent.React)

local AnalyticsSetup = require(script.Parent.AnalyticsSetup)

local function useTCAnalytics(infoForAllEvents)
	local analyticsSetup = React.useMemo(function()
		return AnalyticsSetup({ infoForAllEvents = infoForAllEvents })
	end, { infoForAllEvents })
	return analyticsSetup
end

return useTCAnalytics