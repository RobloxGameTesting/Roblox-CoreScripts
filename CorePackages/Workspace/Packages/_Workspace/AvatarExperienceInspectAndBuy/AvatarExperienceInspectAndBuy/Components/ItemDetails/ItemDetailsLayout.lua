local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local ItemDetailsView = require(AvatarExperienceInspectAndBuy.Components.ItemDetails.ItemDetailsView)
local BuyActionBarLayout = require(AvatarExperienceInspectAndBuy.Components.ItemsView.BuyActionBarLayout)
local BuyActionBar = require(AvatarExperienceInspectAndBuy.Components.Common.BuyActionBar)
local useTokens = Foundation.Hooks.useTokens
local ViewType = require(AvatarExperienceInspectAndBuy.Enums.ViewType)
local Cryo = require(parent.Cryo)

local function ItemDetailsLayout(props)
	local tokens = useTokens()

	local size_2700 = tokens.Size.Size_2700

	local props2 = React.useMemo(function()
		return Cryo.Dictionary.join(props.itemDetailsViewProps, { buyActionBarOffset = size_2700 })
	end, { props.itemDetailsViewProps, size_2700 })

	local isCompact = props.view == ViewType.Compact
	return React.createElement(
		Foundation.View,
		{ tag = "size-full" },
		{
			ItemDetailsView = React.createElement(ItemDetailsView, props2),
			BuyActionBarLayout = if isCompact
				then React.createElement(BuyActionBarLayout, {
					buyActionBarProps = props.buyActionBarProps,
					enableTopBorder = true,
					ZIndex = 2,
					Position = UDim2.new(0, 0, 1, 0),
					AnchorPoint = Vector2.new(0, 1),
					padding = UDim.new(0, tokens.Padding.Medium),
					Size = UDim2.new(1, 0, 0, size_2700),
				})
				else nil,
		}
	)
end

return ItemDetailsLayout