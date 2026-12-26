local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)

local PinAvatarView = require(script.Parent.PinAvatarView)
local usePinAvatarViewModel = require(script.Parent.usePinAvatarViewModel)

local function PinAvatarContainer()
	local pinAvatarViewModel = usePinAvatarViewModel()
	return React.createElement(PinAvatarView, pinAvatarViewModel)
end

return PinAvatarContainer