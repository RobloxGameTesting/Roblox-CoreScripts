local EditProfile = script:FindFirstAncestor("EditProfile")
local parent = EditProfile.Parent
local EditProfileAnalyticsContext = require(script.Parent.EditProfileAnalyticsContext)
local React = require(parent.React)

local function useAnalytics()
	return React.useContext(EditProfileAnalyticsContext)
end

return useAnalytics