local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent
local React = require(parent.React)

local function useLocalAnalyticsData(configKey: string, appPage: string, options)
	return React.useMemo(function()
		local options2 = options or {}
		options2.configKey = configKey
		options2.appPage = appPage
		return options2
	end, { configKey, appPage, options })
end

return useLocalAnalyticsData