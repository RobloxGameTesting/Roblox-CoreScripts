local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)

local CommunityVerificationModal = require(script.Parent.CommunityVerificationModal)
local useCommunityVerificationModalRouteViewModel = require(script.Parent.useCommunityVerificationModalRouteViewModel)

return function()
	local communityVerificationModalRouteViewModel = useCommunityVerificationModalRouteViewModel()
	return React.createElement(CommunityVerificationModal, communityVerificationModalRouteViewModel)
end