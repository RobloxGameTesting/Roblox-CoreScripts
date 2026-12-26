local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent
local React = require(parent.React)

local AvatarMomentView = require(script.Parent.AvatarMomentView)
local useAvatarMomentViewModel = require(script.Parent.useAvatarMomentViewModel)

local function AvatarMomentContainer(p)
	local avatarMomentViewModel = useAvatarMomentViewModel(p)
	return React.createElement(AvatarMomentView, avatarMomentViewModel)
end

return AvatarMomentContainer