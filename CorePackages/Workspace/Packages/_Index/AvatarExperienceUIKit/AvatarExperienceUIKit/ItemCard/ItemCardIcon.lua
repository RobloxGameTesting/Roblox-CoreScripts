local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Icon = Foundation.Icon
local useTokens = Foundation.Hooks.useTokens
local IconSize = Foundation.Enums.IconSize

local FFlagAXItemCardComponentsMemo = require(parent.AvatarExperienceFlags).FFlagAXItemCardComponentsMemo

local function ItemCardIcon(props)
	local tokens = useTokens()
	return React.createElement(Icon, {
		name = props.icon,
		style = props.iconStyle or tokens.Color.Content.Emphasis,
		size = IconSize.Small,
		LayoutOrder = props.LayoutOrder,
		testId = `icon-{props.icon}`,
	})
end
return if FFlagAXItemCardComponentsMemo then React.memo(ItemCardIcon) else ItemCardIcon