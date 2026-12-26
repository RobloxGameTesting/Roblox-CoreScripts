local parent = script.Parent.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local Cryo = require(parent4.Cryo)

local React = require(parent4.React)
local LuauPolyfill = require(parent4.LuauPolyfill)
local Object = LuauPolyfill.Object

local InteractableList = require(parent3.Core.Control.InteractableList)
local SelectionMode = require(parent3.Core.Control.Enum.SelectionMode)
local useCursor = require(parent3.App.SelectionCursor.useCursor)

local IconTab = require(script.Parent.IconTab)
local HorizontalContainer = require(script.Parent.HorizontalContainer)

local Types = require(script.Parent.Types)

local Constants = require(script.Parent.Constants)

local v = {
	selection = { 1 },
	items = {},
	padding = {
		left = Constants.ICON_TAB_PADDING,
		right = Constants.ICON_TAB_PADDING,
	},
	itemSpacing = UDim.new(0, Constants.ICON_TAB_ITEM_SPACING),
	itemPadding = {
		left = Constants.ICON_TAB_ITEM_PADDING_LEFT,
		right = Constants.ICON_TAB_ITEM_PADDING_RIGHT,
	},
}

local function IconTabGroup(p)
	local result = Object.assign({}, v, p)
	local selectionImageObject = useCursor(UDim.new(0.5, 0), 0)
	return HorizontalContainer({
		size = UDim2.new(0, 0, 0, Constants.ICON_TAB_GROUP_HEIGHT),
		showRoundedBackground = false,
		automaticSize = Enum.AutomaticSize.X,
		padding = result.padding,
	}, {
		MainTabList = React.createElement(InteractableList, {
			size = UDim2.new(0, 0, 1, 0),
			automaticSize = Enum.AutomaticSize.X,
			fillDirection = Enum.FillDirection.Horizontal,
			horizontalAlignment = Enum.HorizontalAlignment.Left,
			sortOrder = Enum.SortOrder.LayoutOrder,
			itemList = result.items,
			itemSize = UDim2.fromScale(0, 0),
			renderItem = function(item, controlState, selected: boolean)
				local v = {
					LayoutOrder = Cryo.List.find(result.items, item),

					AutomaticSize = Enum.AutomaticSize.XY,
					SelectionImageObject = selectionImageObject,
				}
				return React.createElement(IconTab, {
					item = item,
					selected = selected,
					controlState = controlState,
					padding = result.itemPadding,
				}), v
			end,

			onSelectionChanged = function(list)
				local item = result.items[list[1]]
				if item ~= nil and item.onActivated ~= nil then
					item.onActivated()
				end
			end,
			selection = result.selection,
			selectionMode = SelectionMode.Single,
			padding = result.itemSpacing,
		}),
	})
end

return IconTabGroup