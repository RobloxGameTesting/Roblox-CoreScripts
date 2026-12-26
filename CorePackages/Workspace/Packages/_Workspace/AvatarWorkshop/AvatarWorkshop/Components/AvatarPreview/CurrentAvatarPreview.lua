local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)

local FFlagAvatarWorkshopPreviewCategoryFocus = require(AvatarWorkshop.Flags.FFlagAvatarWorkshopPreviewCategoryFocus)
local CurrentAvatarPreviewView = require(script.Parent.CurrentAvatarPreviewView)
local useCurrentAvatarPreviewViewModel = require(script.Parent.useCurrentAvatarPreviewViewModel)

local function CurrentAvatarPreview(p)
	local currentAvatarPreviewViewModel = useCurrentAvatarPreviewViewModel(if FFlagAvatarWorkshopPreviewCategoryFocus then p else nil)
	return React.createElement(CurrentAvatarPreviewView, currentAvatarPreviewViewModel)
end

return CurrentAvatarPreview