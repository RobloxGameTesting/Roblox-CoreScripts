local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local React = require(parent.React)

local SelectableItemCardRowView = require(script.Parent.SelectableItemCardRowView)
local useSelectableRowViewModel = require(script.Parent.useSelectableRowViewModel)

local function SelectableCardRowContainer(p)
	local selectableRowViewModel = useSelectableRowViewModel(p)
	return React.createElement(SelectableItemCardRowView, selectableRowViewModel)
end

return SelectableCardRowContainer