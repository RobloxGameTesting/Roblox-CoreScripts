local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)

local SpinnableAvatarViewportView = require(script.Parent.SpinnableAvatarViewportView)
local useSpinnableAvatarViewportViewModel = require(script.Parent.useSpinnableAvatarViewportViewModel)

local function SpinnableAvatarViewportContainer(p)
	local spinnableAvatarViewportViewModel = useSpinnableAvatarViewportViewModel(p)
	return React.createElement(SpinnableAvatarViewportView, spinnableAvatarViewportViewModel)
end

return SpinnableAvatarViewportContainer