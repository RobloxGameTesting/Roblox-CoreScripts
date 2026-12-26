local AvatarExperienceSearch = script:FindFirstAncestor("AvatarExperienceSearch")
local parent = AvatarExperienceSearch.Parent

local React = require(parent.React)
local AXCommon = require(parent.AXCommon)

local SuggestedItem = require(AvatarExperienceSearch.Components.SuggestedItem)
local Divider = require(AvatarExperienceSearch.Components.Divider)

local AXRecentlyViewedSearchItemsIXPTest = AXCommon.Experiments.AXRecentlyViewedSearchItemsIXPTest

local function SuggestedItemList(props)
	local children = React.useMemo(function()
		local children = {}

		children.Layout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Vertical,
		})

		for layoutOrder, item in props.items do
			children[`SuggestedItem{layoutOrder}`] = React.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.XY,
				AnchorPoint = Vector2.new(0, 0),
				Position = UDim2.new(0, 0, 0, 0),
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				LayoutOrder = layoutOrder,
			}, {
				ItemLayout = React.createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					FillDirection = Enum.FillDirection.Vertical,
				}),
				Item = React.createElement(SuggestedItem, {
					text = item.text,
					type = item.type,
					onActivate = item.onActivate,
					onTrailingButtonActivate = item.onRemove,
					layoutOrder = 0,
					ref = if layoutOrder == 1 then props.firstSuggestedItemRef else nil,
				}),
				Divider = if layoutOrder < #props.items then React.createElement(Divider, { layoutOrder = 1 }) else nil,
			})
		end

		return children
	end, { props.items })

	return React.createElement("ScrollingFrame", {
		BorderSizePixel = 0,
		AutomaticCanvasSize = Enum.AutomaticSize.XY,
		AutomaticSize =
			if AXRecentlyViewedSearchItemsIXPTest.isEnabled() and props.disableScroll then Enum.AutomaticSize.Y else nil,
		BackgroundTransparency = 1,

		CanvasSize = UDim2.fromScale(1, 1),
		ScrollBarThickness = 0,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Selectable = false,
		Size = UDim2.fromScale(1, 1),
	}, children)
end

return SuggestedItemList