local ProfileQRCode = script:FindFirstAncestor("ProfileQRCode")
local parent = ProfileQRCode.Parent
local React = require(parent.React)
local ProfileQRCodeAnalytics = require(script.Parent.ProfileQRCodeAnalytics)

local function useAnalytics()
	return React.useContext(ProfileQRCodeAnalytics)
end

return useAnalytics