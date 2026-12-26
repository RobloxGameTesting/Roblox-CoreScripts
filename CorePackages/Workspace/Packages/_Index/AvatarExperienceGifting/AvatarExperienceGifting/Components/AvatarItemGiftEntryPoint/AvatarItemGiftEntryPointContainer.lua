local AvatarExperienceGifting = script:FindFirstAncestor("AvatarExperienceGifting")
local parent = AvatarExperienceGifting.Parent

local React = require(parent.React)

local AvatarItemGiftEntryPointView = require(script.Parent.AvatarItemGiftEntryPointView)
local useAvatarItemGiftEntryPointViewModel = require(script.Parent.useAvatarItemGiftEntryPointViewModel)

local function AvatarItemGiftEntryPointContainer(p)
	local avatarItemGiftEntryPointViewModel = useAvatarItemGiftEntryPointViewModel(p)
	return React.createElement(AvatarItemGiftEntryPointView, avatarItemGiftEntryPointViewModel)
end

return AvatarItemGiftEntryPointContainer