local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local ItemsViewHeader = require(AvatarExperienceInspectAndBuy.Components.ItemsView.ItemsViewHeader)
local AvatarItemsView = require(AvatarExperienceInspectAndBuy.Components.ItemsView.AvatarItemsView)
local BuyActionBarLayout = require(AvatarExperienceInspectAndBuy.Components.ItemsView.BuyActionBarLayout)
local SubheaderLabelPrice = require(AvatarExperienceInspectAndBuy.Components.Common.SubheaderLabelPrice)

local BuyActionBar = require(AvatarExperienceInspectAndBuy.Components.Common.BuyActionBar)

local Types = require(AvatarExperienceInspectAndBuy.Types)
local ViewType = require(AvatarExperienceInspectAndBuy.Enums.ViewType)
local useTokens = Foundation.Hooks.useTokens

local function fn(view, tokens)
	if view == ViewType.Compact then
		return {
			left = UDim.new(0, tokens.Padding.Medium),
			right = UDim.new(0, tokens.Padding.Medium),
		}
	elseif view == ViewType.Wide then
		return {
			top = UDim.new(0, tokens.Padding.XLarge),
			left = UDim.new(0, tokens.Margin.Large * 2),
			right = UDim.new(0, tokens.Margin.Large * 2),
			bottom = UDim.new(0, tokens.Padding.XLarge),
		}
	elseif view == ViewType.WideLandscape then
		return {
			left = UDim.new(0, tokens.Padding.Small),
			right = UDim.new(0, tokens.Padding.Medium),
			top = UDim.new(0, tokens.Padding.XSmall),
		}
	end
	return nil
end

local forwardRef = React.forwardRef(function(props, ref)
	local view = props.view
	local tokens = useTokens()
	local items = props.items
	local onInspectMenuClosed = props.onInspectMenuClosed

	local isCompact = props.view == ViewType.Compact

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
	}, {
		Header = React.createElement(ItemsViewHeader, {
			view = view,
			headerHeight = tokens.Size.Size_1300,
			padding = fn(view, tokens),
			headerText = props.headerText,
			subheaderText = props.subheaderText,
			onBackButtonClick = function()
				onInspectMenuClosed()
			end,
			purchaseButtonProps = props.buyActionBarProps.purchaseButtonProps,
		}),
		List = React.createElement(AvatarItemsView, {
			items = items,
			view = view,
			headerHeightOffset = tokens.Size.Size_1300,
			actionBarHeightOffset = tokens.Size.Size_2700,
			onItemCardActivated = props.onItemCardActivated,
			ref = ref,
		}),
		BuyActionBarLayout = if isCompact
			then React.createElement(BuyActionBarLayout, {
				buyActionBarProps = props.buyActionBarProps,
				enableTopBorder = true,
				ZIndex = 2,
				Position = UDim2.new(0, 0, 1, 0),
				AnchorPoint = Vector2.new(0, 1),
				padding = UDim.new(0, tokens.Padding.Medium),
				Size = UDim2.new(1, 0, 0, tokens.Size.Size_2700),
			})
			else nil,
	})
end)

return forwardRef