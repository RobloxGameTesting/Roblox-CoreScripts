local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Skeleton = Foundation.Skeleton
local useTokens = Foundation.Hooks.useTokens
local ViewType = require(AvatarExperienceInspectAndBuy.Enums.ViewType)
local Types = require(AvatarExperienceInspectAndBuy.Types)
local ItemCardRowContainer = require(AvatarExperienceInspectAndBuy.Components.ItemsView.ItemCardRowContainer)

local function fn(view, tokens)
	if view == ViewType.WideLandscape then
		return {
			left = UDim.new(0, tokens.Padding.XLarge),
			right = UDim.new(0, tokens.Padding.XLarge),
			bottom = UDim.new(0, tokens.Padding.Large),
		}
	elseif view == ViewType.Compact then
		return {
			left = UDim.new(0, tokens.Padding.Large),
			right = UDim.new(0, tokens.Padding.Large),
			bottom = UDim.new(0, tokens.Padding.Large),
		}
	end
	return {
		top = UDim.new(0, tokens.Padding.Medium),
		left = UDim.new(0, tokens.Margin.Large * 2),
		right = UDim.new(0, tokens.Margin.Large * 2),
		bottom = UDim.new(0, tokens.Padding.Large),
	}
end

local forwardRef = React.forwardRef(function(props, ref)
	local tokens = useTokens()
	local headerHeightOffset = props.headerHeightOffset or 0
	local actionBarHeightOffset = props.actionBarHeightOffset or 0

	local itemCardWidth = React.useMemo(function()
		if props.view == ViewType.Wide then
			return tokens.Size.Size_2500
		end
		return tokens.Size.Size_2000
	end, { props.view, tokens })

	local callback = React.useCallback(function()
		local result = fn(props.view, tokens)

		local children = {
			UIListLayout = React.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = Enum.FillDirection.Vertical,
				Padding = UDim.new(0, tokens.Padding.Large),
			}),
			UIPadding = React.createElement("UIPadding", {
				PaddingTop = result.top,
				PaddingLeft = result.left,
				PaddingRight = result.right,
				PaddingBottom = result.bottom,
			}),
		}

		if props.items and #props.items > 0 then
			for layoutOrder, item in props.items do
				children["Item" .. layoutOrder] = React.createElement(ItemCardRowContainer, {
					item = item,
					view = props.view,
					LayoutOrder = layoutOrder,
					onItemCardActivated = props.onItemCardActivated,
					itemCardWidth = itemCardWidth,
				})
			end
		else
			for i = 1, 5 do
				children["Skeleton" .. i] = React.createElement("Frame", {
					Size = UDim2.new(1, 0, 0, itemCardWidth),
					LayoutOrder = i,
					BackgroundTransparency = 1,
				}, {
					Skeleton = React.createElement(Skeleton, { Size = UDim2.new(1, 0, 1, 0) }),
				})
			end
		end

		return children
	end, { props.items, props.view, actionBarHeightOffset, tokens })

	local udim = React.useMemo(function(): UDim2
		if props.view == ViewType.Compact then
			return UDim2.new(1, 0, 1, -headerHeightOffset - tokens.Padding.Small - actionBarHeightOffset)
		end
		return UDim2.new(1, 0, 1, -headerHeightOffset - tokens.Padding.Small)
	end, { props.view, headerHeightOffset, tokens, actionBarHeightOffset })

	return React.createElement("ScrollingFrame", {
		Size = udim,
		Position = UDim2.new(0, 0, 0, headerHeightOffset),
		CanvasSize = UDim2.new(1, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 0,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 2,
		ref = ref,
	}, callback())
end)

return forwardRef