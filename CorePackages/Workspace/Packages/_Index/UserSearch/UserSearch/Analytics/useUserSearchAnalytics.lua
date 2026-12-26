local HttpService = game:GetService("HttpService")

local UserSearch = script:FindFirstAncestor("UserSearch")
local parent = UserSearch.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)

local Analytics = require(script.Parent.Analytics)

local function useUserSearchAnalytics(options)
	local userSearchSessionId = options and options.userSearchSessionId or HttpService:GenerateGUID(false)

	local analytics = React.useMemo(function()
		return Analytics({
			infoForAllEvents = Cryo.Dictionary.join(
				options or {},
				{ userSearchSessionId = userSearchSessionId }
			),
		})
	end, { options, userSearchSessionId })

	return analytics
end

return useUserSearchAnalytics