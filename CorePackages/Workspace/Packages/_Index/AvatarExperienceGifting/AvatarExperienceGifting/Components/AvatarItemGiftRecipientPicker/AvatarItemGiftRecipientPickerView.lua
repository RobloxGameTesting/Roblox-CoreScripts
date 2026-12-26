local AvatarExperienceGifting = script:FindFirstAncestor("AvatarExperienceGifting")
local parent = AvatarExperienceGifting.Parent

local React = require(parent.React)
local Gifting = require(parent.Gifting)

local RecipientPickerView = Gifting.Components.RecipientPickerView

local function AvatarItemGiftRecipientPickerView(props)
	if not props.isVisible then
		return nil
	end

	return React.createElement(RecipientPickerView, props.pickerProps)
end

return AvatarItemGiftRecipientPickerView