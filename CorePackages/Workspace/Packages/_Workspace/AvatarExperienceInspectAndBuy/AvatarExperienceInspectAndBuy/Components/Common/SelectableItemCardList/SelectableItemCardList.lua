local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local AvatarExperienceModel = require(parent.AvatarExperienceModel)

local Types = require(AvatarExperienceInspectAndBuy.Types)
local PriceStatus = require(AvatarExperienceInspectAndBuy.Enums.PriceStatus)
local getPriceLineContent = require(AvatarExperienceInspectAndBuy.Utils.getPriceLineContent)
local SelectableCardRowContainer = require(AvatarExperienceInspectAndBuy.Components.Common.SelectableItemCardRow.SelectableCardRowContainer)

local v = { isShopContext = true }

local function SelectableItemCardList(props)
	local rows = props.rows
	local priceStatusLabels = props.priceStatusLabels
	local itemSubTypeLabels = props.itemSubTypeLabels
	local itemCardWidth = props.itemCardWidth
	local onSelectionChanged = props.onSelectionChanged
	local priceOptions = props.priceOptions or v

	local children = React.useMemo(
		function()
			local children = {}
			for layoutOrder, row in rows do
				local isEquipped = row.isEquipped
				local itemSubTypeLabel
				if itemSubTypeLabels ~= nil and row.itemData.itemType ~= nil then
					itemSubTypeLabel = itemSubTypeLabels[row.itemData.itemType]
				end

				local props = {
					itemData = row.itemData,
					priceStatusLabels = priceStatusLabels,
					itemSubTypeLabel = if itemSubTypeLabel ~= nil and row.itemData.itemSubType ~= nil
						then itemSubTypeLabel[tostring(row.itemData.itemSubType)]
						else nil,

					LayoutOrder = layoutOrder,
					itemCardWidth = itemCardWidth,
					isSelectionEnabled = true,
					isSelected = isEquipped,
					onSelectionChanged = onSelectionChanged,
					onItemCardActivated = function(p)
						onSelectionChanged(p, not isEquipped)
					end,
					priceOptions = priceOptions,
				}
				local text
				if row.itemData and row.itemData.id ~= nil and row.itemData.itemType ~= nil then
					text = "Row_" .. tostring(row.itemData.id) .. "-" .. tostring(row.itemData.itemType)
				else
					text = "Row_" .. tostring(layoutOrder)
				end
				children[text] = React.createElement(SelectableCardRowContainer, props)
			end
			return children
		end,
		{
			rows,
			priceStatusLabels,
			itemSubTypeLabels,
			itemCardWidth,
			onSelectionChanged,
			priceOptions,
		}
	)

	return React.createElement(Foundation.View, {
		tag = "col gap-medium size-full-0 auto-y",
		testId = "SelectableItemCardList",
		LayoutOrder = props.LayoutOrder,
	}, children)
end

return SelectableItemCardList