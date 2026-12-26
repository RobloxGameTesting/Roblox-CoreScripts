local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local AXCommon = require(parent.AXCommon)

local CatalogRowItemCard = AXCommon.Components.CatalogItemCard.CatalogRowItemCard

local function SelectableItemCardRowView(props)
	return React.createElement(Foundation.View, {
		tag = "row align-y-top gap-medium auto-xy",
		testId = "SelectableItemCardRowView",
		LayoutOrder = props.LayoutOrder,
	}, {
		SelectionCheckbox = if props.isSelectionEnabled
			then React.createElement(Foundation.Checkbox, {
				label = "",
				isChecked = props.isSelected,
				isDisabled = props.isSelectionDisabled,
				onActivated = props.onSelectionToggled,
				size = props.checkboxSize or Foundation.Enums.InputSize.Small,
				LayoutOrder = 1,
			})
			else nil,

		ItemCard = React.createElement(CatalogRowItemCard, props.cardProps),
	})
end

return SelectableItemCardRowView