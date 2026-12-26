local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local ProfileAnalyticsContext = require(script.Parent.ProfileAnalyticsContext)
local React = require(parent.React)

local function useProfileAnalyticsContext()
	return React.useContext(ProfileAnalyticsContext)
end

return useProfileAnalyticsContext