local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local View = Foundation.View

local function ItemCardIndicatorStack(props)
	return React.createElement(
		View,
		{ tag = "row align-x-right align-y-center gap-xsmall auto-xy", testId = "item-card-indicator-stack" },
		{
			ItemCardIndicatorStackStatus =
				if props.statusSlot then React.cloneElement(props.statusSlot, { LayoutOrder = 1 }) else nil,

			ItemCardIndicatorStackItemType =
				if props.itemTypeSlot then React.cloneElement(props.itemTypeSlot, {
					LayoutOrder = 2,
				}) else nil,
		}
	)
end

return ItemCardIndicatorStack