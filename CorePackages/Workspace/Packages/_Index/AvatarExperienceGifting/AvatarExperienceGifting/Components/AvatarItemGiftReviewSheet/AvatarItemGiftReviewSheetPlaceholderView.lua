local AvatarExperienceGifting = script:FindFirstAncestor("AvatarExperienceGifting")
local parent = AvatarExperienceGifting.Parent

local React = require(parent.React)
local Gifting = require(parent.Gifting)

local GiftSheetLayoutView = Gifting.Components.GiftSheetLayoutView

local function AvatarItemGiftReviewSheetPlaceholderView(props)
	if not props.isVisible then
		return nil
	end

	return React.createElement(GiftSheetLayoutView, {
		isOpen = true,
		titleText = "Purchase prompt",
		content = nil,
		onBack = props.onBack,
		onClose = props.onClose,
	})
end

return AvatarItemGiftReviewSheetPlaceholderView