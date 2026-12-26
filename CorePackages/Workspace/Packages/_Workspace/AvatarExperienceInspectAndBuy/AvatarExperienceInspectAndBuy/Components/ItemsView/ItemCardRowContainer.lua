local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local React = require(parent.React)
local AXCommon = require(parent.AXCommon)
local Types = require(AvatarExperienceInspectAndBuy.Types)
local useItemCardRowProps = require(AvatarExperienceInspectAndBuy.Components.useItemCardRowProps)
local ViewType = require(AvatarExperienceInspectAndBuy.Enums.ViewType)

local CatalogRowItemCard = AXCommon.Components.CatalogItemCard.CatalogRowItemCard

return function(props)
	local itemCardRowProps = useItemCardRowProps(
		props.item,
		props.LayoutOrder,
		props.view,
		props.onItemCardActivated,
		props.itemCardWidth
	)
	return React.createElement(CatalogRowItemCard, itemCardRowProps)
end