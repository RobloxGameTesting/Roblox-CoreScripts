local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)

local InGameAvatarPreviewView = require(script.Parent.InGameAvatarPreviewView)
local useInGameAvatarPreviewViewModel = require(script.Parent.useInGameAvatarPreviewViewModel)

local function InGameAvatarPreviewContainer(p)
	local inGameAvatarPreviewViewModel = useInGameAvatarPreviewViewModel(p)
	return React.createElement(InGameAvatarPreviewView, inGameAvatarPreviewViewModel)
end

return InGameAvatarPreviewContainer