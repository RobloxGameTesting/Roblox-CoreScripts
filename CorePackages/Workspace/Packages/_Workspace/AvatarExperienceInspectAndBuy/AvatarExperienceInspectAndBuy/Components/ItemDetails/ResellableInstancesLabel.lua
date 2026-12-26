local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local Enums = Foundation.Enums
local IconSize = Enums.IconSize
local Types = require(AvatarExperienceInspectAndBuy.Types)

local function ResellableInstancesLabel(props)
	local tokens = useTokens()
	return React.createElement(Foundation.View, {
		LayoutOrder = props.LayoutOrder,
		tag = "auto-xy size-full-0",
	}, {
		UIPadding = if props.padding
			then React.createElement("UIPadding", {
				PaddingLeft = props.padding.left,
				PaddingRight = props.padding.right,
				PaddingTop = props.padding.top,
				PaddingBottom = props.padding.bottom,
			})
			else nil,

		Inner = React.createElement(Foundation.View, {
			tag = "auto-y padding-medium size-full-0 row align-x-left align-y-center gap-small radius-medium",
			backgroundStyle = tokens.Color.Surface.Surface_300,
		}, {
			Icon = React.createElement(Foundation.Icon, {
				name = Enums.IconName.ShoppingBasketCheck,
				variant = Enums.IconVariant.Filled,
				size = IconSize.Medium,
				LayoutOrder = 1,
			}),
			Text = React.createElement(Foundation.Text, {
				LayoutOrder = 2,
				tag = "auto-xy text-body-medium content-emphasis text-truncate-end",
				Text = props.ownedItemsLabel,
			}),
		}),
	})
end

return ResellableInstancesLabel