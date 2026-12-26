local AvatarExperienceSave = script:FindFirstAncestor("AvatarExperienceSave")

local parent = AvatarExperienceSave.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)

local useSaveButtonProps = require(AvatarExperienceSave.SaveButton.useSaveButtonProps)

local function SaveButton(props)
	local tokens = Foundation.Hooks.useTokens()
	local text = props.text or "Save"

	return React.createElement(Foundation.Button, {
		text = text,
		isDisabled = props.disabled,
		size = Foundation.Enums.InputSize.Medium,
		variant =
			if props.disabled then Foundation.Enums.ButtonVariant.Standard else Foundation.Enums.ButtonVariant.Emphasis,
		onActivated = props.onActivated,
		width = UDim.new(0, tokens.Size.Size_2300),
		LayoutOrder = props.LayoutOrder,
	})
end

return SaveButton