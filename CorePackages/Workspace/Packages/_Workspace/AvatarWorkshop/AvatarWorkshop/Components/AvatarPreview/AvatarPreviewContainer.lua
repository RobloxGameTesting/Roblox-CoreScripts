local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)

local AvatarPreviewView = require(script.Parent.AvatarPreviewView)
local useAvatarPreviewViewModel = require(script.Parent.useAvatarPreviewViewModel)

local function AvatarPreviewContainer(p)
	local avatarPreviewViewModel = useAvatarPreviewViewModel(p)
	return React.createElement(AvatarPreviewView, avatarPreviewViewModel)
end

return AvatarPreviewContainer