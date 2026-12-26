local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)

local AvatarActionBar = require(script.Parent.AvatarActionBar)
local useAvatarActionBarViewModel = require(script.Parent.useAvatarActionBarViewModel)

local function AvatarActionBarContainer(p)
	local avatarActionBarViewModel = useAvatarActionBarViewModel(p)
	return React.createElement(AvatarActionBar, avatarActionBarViewModel)
end

return React.memo(AvatarActionBarContainer)