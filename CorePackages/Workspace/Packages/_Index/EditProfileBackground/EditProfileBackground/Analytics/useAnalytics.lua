local EditProfileBackground = script:FindFirstAncestor("EditProfileBackground")
local parent = EditProfileBackground.Parent
local EditProfileBackgroundAnalyticsContext = require(script.Parent.EditProfileBackgroundAnalyticsContext)
local React = require(parent.React)

local function useAnalytics()
	return React.useContext(EditProfileBackgroundAnalyticsContext)
end

return useAnalytics