local AvatarExperienceGifting = script:FindFirstAncestor("AvatarExperienceGifting")
local parent = AvatarExperienceGifting.Parent

local React = require(parent.React)
local Gifting = require(parent.Gifting)

local GiftIconButtonView = Gifting.Components.GiftIconButtonView

local function AvatarItemGiftEntryPointView(props)
	if not props.isVisible then
		return nil
	end

	return React.createElement(GiftIconButtonView, props.buttonProps)
end

return AvatarItemGiftEntryPointView