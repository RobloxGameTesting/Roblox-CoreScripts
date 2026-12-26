local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local itemCardThumbnail = require(parent.AvatarExperienceUIKit).ItemCardComponents.ItemCardThumbnail

local Types = require(AvatarExperienceInspectAndBuy.Types)
local PriceStatus = require(AvatarExperienceInspectAndBuy.Enums.PriceStatus)
local getItemThumbnailUrl = require(AvatarExperienceInspectAndBuy.Utils.getItemThumbnailUrl)
local getCatalogCardItemType = require(AvatarExperienceInspectAndBuy.Utils.getCatalogCardItemType)
local getPriceLineContent = require(AvatarExperienceInspectAndBuy.Utils.getPriceLineContent)
local getPriceStatus = require(AvatarExperienceInspectAndBuy.Utils.getPriceStatus)
local SelectableItemCardRowView = require(script.Parent.SelectableItemCardRowView)

local function useSelectableRowViewModel(props)
	local tokens = useTokens()
	local itemData = props.itemData

	local v
	if props.isSelectionEnabled then
		v = props.itemCardWidth - (tokens.Size.Size_400 + tokens.Gap.Medium)
	else
		v = props.itemCardWidth
	end

	local isOwned = React.useMemo(function()
		return getPriceStatus(itemData) == PriceStatus.Owned
	end, { itemData })

	local itemThumbnailUrl = React.useMemo(function()
		if itemData.id == nil or itemData.itemType == nil then
			return nil
		end
		return getItemThumbnailUrl({ id = itemData.id, itemType = itemData.itemType })
	end, { itemData })

	local onItemCardActivated = props.onItemCardActivated
	local onActivated = React.useCallback(function()
		onItemCardActivated(itemData)
	end, { itemData, onItemCardActivated })

	local isSelected = props.isSelected
	local onSelectionChanged = props.onSelectionChanged

	local onSelectionToggled = React.useCallback(function()
		onSelectionChanged(itemData, not isSelected)
	end, { itemData, isSelected, onSelectionChanged })

	return {
		cardProps = {
			title = itemData.name,
			presentationSlot =
				if itemThumbnailUrl then React.createElement(itemCardThumbnail, { url = itemThumbnailUrl }) else nil,

			itemSubType = props.itemSubTypeLabel,
			itemType = getCatalogCardItemType(itemData.itemRestrictions),
			creator = if itemData.creator
				then {
					name = itemData.creator.creatorName or "",
					verified = itemData.creator.creatorHasVerifiedBadge,
				}
				else nil,

			priceLineContent = getPriceLineContent(
				itemData,
				tokens,
				props.priceStatusLabels,
				props.priceOptions
			),
			isOwned = isOwned,
			onActivated = onActivated,
			headerSize = UDim2.fromOffset(v, v),
			footerAutomaticSize = Enum.AutomaticSize.XY,
			AutomaticSize = Enum.AutomaticSize.XY,
			LayoutOrder = 2,
		},
		isSelectionEnabled = props.isSelectionEnabled,
		isSelected = isSelected,
		onSelectionToggled = onSelectionToggled,
		isSelectionDisabled = props.isSelectionDisabled,
		checkboxSize = props.checkboxSize,
		LayoutOrder = props.LayoutOrder,
	}
end

return useSelectableRowViewModel