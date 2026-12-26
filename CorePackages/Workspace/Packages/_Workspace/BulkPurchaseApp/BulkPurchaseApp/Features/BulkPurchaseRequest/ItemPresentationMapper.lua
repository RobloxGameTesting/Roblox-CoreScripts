local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
local React = require(parent.React)
local Style = require(parent.Style)
local AvatarExperienceUIKit = require(parent.AvatarExperienceUIKit)
local ItemCardComponents = AvatarExperienceUIKit.ItemCardComponents
local ItemCardThumbnail = ItemCardComponents.ItemCardThumbnail
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local ItemStatusToItemStatusKey = require(BulkPurchaseApp.Enums.ItemStatusToItemStatusKey)

local FFlagBulkPurchaseEnablePurchaseOptions = require(BulkPurchaseApp.Flags.FFlagBulkPurchaseEnablePurchaseOptions)

local BulkPurchaseRequestItem = require(script.Parent.BulkPurchaseRequestItem)
local BulkPurchaseRequestOwnedItem = require(script.Parent.BulkPurchaseRequestOwnedItem)
local BulkPurchaseRequestUnpurchasableItem = require(script.Parent.BulkPurchaseRequestUnpurchasableItem)

local function toCardPropsWithId(props, id: string) -- 3 equivalent calls inferred from this helper
	local clone = table.clone(props)
	clone.id = id
	return clone
end

local ItemPresentationMapper = {}

function ItemPresentationMapper.mapItemsToRowPresentation(items, object)
	local cardPropsWithIds = {}
	for _, item in items do
		local priceLineContent = { { type = "price", price = item.cost } }
		if item.originalPrice then
			table.insert(priceLineContent, { type = "price", price = item.originalPrice, strikethrough = true })
		end

		if FFlagBulkPurchaseEnablePurchaseOptions and object and item.timedOptionDays and item.timedOptionDays > 0 then
			local timedOptionDays = item.timedOptionDays
			local text = timedOptionDays == 1 and "Feature.Durables.ItemDetails.WearTimeOptions.Button.XDay"
				or "Feature.Durables.ItemDetails.WearTimeOptions.Button.XDays"
			local text2 = object:Format(text, { num = tostring(timedOptionDays) })
			local v = { type = "badge", text = text2 }
			table.insert(priceLineContent, v)
		end
		local v = {
			presentationSlot = React.createElement(ItemCardThumbnail, { url = item.image }),
			title = item.name,
			priceLineContent = priceLineContent,
		}
		table.insert(cardPropsWithIds, toCardPropsWithId(v, item.id)) -- inferred equivalent call
	end
	return cardPropsWithIds
end

function ItemPresentationMapper.mapOwnedItemsToRowPresentation(items, colorStyle, p)
	local cardPropsWithIds = {}
	for _, item in items do
		local v = {
			type = "text",
			text = p.itemOwned:gsub("{.*}", tostring(item.ownedCount)),
			colorStyle = colorStyle,
		}
		local v2 = {
			presentationSlot = React.createElement(ItemCardThumbnail, { url = item.image }),
			title = item.name,
			priceLineContent = { v },
		}
		table.insert(cardPropsWithIds, toCardPropsWithId(v2, item.id)) -- inferred equivalent call
	end
	return cardPropsWithIds
end

function ItemPresentationMapper.mapUnpurchasableItemsToRowPresentation(items, texts, p, p2)
	local cardPropsWithIds = {}
	for _, item in items do
		local key = ItemStatusToItemStatusKey[item.status]
		local text = texts[key]
		local colorStyle = if item.status == Enum.MarketplaceItemPurchaseStatus.Success then p else p2

		local v = {
			type = "text",
			text = text,
			colorStyle = colorStyle,
		}
		local v2 = {
			presentationSlot = React.createElement(ItemCardThumbnail, { url = item.image }),
			title = item.name,
			priceLineContent = { v },
		}
		table.insert(cardPropsWithIds, toCardPropsWithId(v2, item.id)) -- inferred equivalent call
	end
	return cardPropsWithIds
end

return ItemPresentationMapper