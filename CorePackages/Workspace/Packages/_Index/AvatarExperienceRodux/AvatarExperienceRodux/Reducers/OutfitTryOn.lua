local AvatarExperienceRodux = script:FindFirstAncestor("AvatarExperienceRodux")
local parent = AvatarExperienceRodux.Parent
local Rodux = require(parent.Rodux)
local Cryo = require(parent.Cryo)
local AvatarExperienceModel = require(parent.AvatarExperienceModel)
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local tutils = require(parent.tutils)

local RoduxTypes = require(AvatarExperienceRodux.Types.RoduxTypes)
local OutfitTryOn = require(AvatarExperienceRodux.Types.OutfitTryOn)

local TryOnLooksOutfit = require(AvatarExperienceRodux.Actions.TryOnLooksOutfit)
local ToggleTryOn = require(AvatarExperienceRodux.Actions.ToggleTryOn)
local TryOnColorUpdated = require(AvatarExperienceRodux.Actions.TryOnColorUpdated)
local SetEquippedInTryOnManager = require(AvatarExperienceRodux.Actions.SetEquippedInTryOnManager)
local SetSelectedTimedOption = require(AvatarExperienceRodux.Actions.SetSelectedTimedOption)
local RemoveUnselectedItemsFromTryOn = require(AvatarExperienceRodux.Actions.RemoveUnselectedItemsFromTryOn)
local RemoveFromTryOn = require(AvatarExperienceRodux.Actions.RemoveFromTryOn)
local RemoveLook = require(AvatarExperienceRodux.Actions.RemoveLook)
local RemoveLookFromTryOn = require(AvatarExperienceRodux.Actions.RemoveLookFromTryOn)
local RemoveLookItemsFromTryOn = require(AvatarExperienceRodux.Actions.RemoveLookItemsFromTryOn)
local ReceivedBundleInfoForTryOn = require(AvatarExperienceRodux.Actions.ReceivedBundleInfoForTryOn)
local ClearTryOns = require(AvatarExperienceRodux.Actions.ClearTryOns)
local SetBackgroundPreview = require(AvatarExperienceRodux.Actions.SetBackgroundPreview)
local SetOrderForTryOns = require(AvatarExperienceRodux.Actions.SetOrderForTryOns)
local AddSelectedBundleInfo = require(AvatarExperienceRodux.Actions.AddSelectedBundleInfo)
local SetOutfitTryOns = require(AvatarExperienceRodux.Actions.SetOutfitTryOns)
local SetAccessoryAdjustments = require(AvatarExperienceRodux.Actions.SetAccessoryAdjustments)
local ReducerUtils = require(AvatarExperienceRodux.Utils.ReducerUtils)
local TryOnClassicHeadShape = require(AvatarExperienceRodux.Actions.TryOnClassicHeadShape)
local NavigatedToNonTryOnPage = require(AvatarExperienceRodux.Actions.NavigatedToNonTryOnPage)
local NavigatedToTryOnPage = require(AvatarExperienceRodux.Actions.NavigatedToTryOnPage)
local DefaultTryOnBodyColorsToggled = require(AvatarExperienceRodux.Actions.DefaultTryOnBodyColorsToggled)
local findItemInTryOnItems = AvatarExperienceCommon.Utils.findItemInTryOnItems
local getTryOnItemReducerKey = AvatarExperienceCommon.Utils.getTryOnItemReducerKey
local getFilteredTryOnItems = AvatarExperienceCommon.Utils.getFilteredTryOnItems
local removeMakeupAssetsFromTryOnsIfOverLimit = AvatarExperienceCommon.Utils.removeMakeupAssetsFromTryOnsIfOverLimit
local SetLastToggledLookType = require(AvatarExperienceRodux.Actions.SetLastToggledLookType)
local ASSET_TYPE_ID_STRING_TO_MAKEUP_TYPE = AvatarExperienceCommon.Constants.ASSET_TYPE_ID_STRING_TO_MAKEUP_TYPE
local LAYERED_MAKEUP_ORDER = AvatarExperienceCommon.Constants.LAYERED_MAKEUP_ORDER
local MAKEUP_LOOK_ASSET_TYPES = AvatarExperienceCommon.Constants.MAKEUP_LOOK_ASSET_TYPES
local LOOK_TYPE = AvatarExperienceCommon.Constants.LOOK_TYPE
local Constants = AvatarExperienceCommon.Constants
local ItemTypeEnum = AvatarExperienceModel.Enums.ItemTypeEnum
local ASSET_TYPE_NAME_TO_ID_STRING = Constants.ASSET_TYPE_NAME_TO_ID_STRING
local BundleTypeIdStrings = AvatarExperienceModel.Constants.BundleTypeIdStrings
local BUNDLE_TYPE_ID_STRING_TO_NAME_FOR_BACKEND = Constants.BUNDLE_TYPE_ID_STRING_TO_NAME_FOR_BACKEND
local LAYERED_CLOTHING_ORDER = Constants.LAYERED_CLOTHING_ORDER
local LAYERED_ASSET_TYPES = Constants.LAYERED_ASSET_TYPES
local ASSET_TYPE_TO_ACCESSORY_TYPE = Constants.ASSET_TYPE_TO_ACCESSORY_TYPE

local CharacterHistoryStateChangeButtonActivated = AvatarExperienceCommon.State.Actions.CharacterHistoryStateChangeButtonActivated
local FFlagAXCatalogMakeupSupport = AvatarExperienceFlags.FFlagAXCatalogMakeupSupport
local FFlagAXMISEnableMultiShopping = AvatarExperienceFlags.FFlagAXMISEnableMultiShopping
local FFlagAXDurablesForMIS = AvatarExperienceFlags.FFlagAXDurablesForMIS
local FFlagHeadRefinementFacialAnimationToggle = AvatarExperienceFlags.FFlagHeadRefinementFacialAnimationToggle
local FFlagAXPhotoboothMomentsPage = AvatarExperienceFlags.FFlagAXPhotoboothMomentsPage
local FFlagAXTryOnWithoutEquippedBody = AvatarExperienceFlags.FFlagAXTryOnWithoutEquippedBody

local FFlagAXPhotoboothMomentsTryOnAccessoryAdjustments = AvatarExperienceFlags.FFlagAXPhotoboothMomentsTryOnAccessoryAdjustments
local FFlagAXLookTryOnConvertR6ToR15 = AvatarExperienceFlags.FFlagAXLookTryOnConvertR6ToR15

local itemRecency = 0

local function formatItem(data, isUnequipped: boolean)
	local receivedBundleInfo = if data.receivedBundleInfo then true else false

	local bundleInfo = data.bundleInfo
	if FFlagAXMISEnableMultiShopping and data.bundleItems and not receivedBundleInfo then
		local byId = {}
		local bundleItems = data.bundleItems
		for _, bundleItem in bundleItems do
			if bundleItem.type ~= ItemTypeEnum.Asset then
				continue
			end

			local assetType = bundleItem.assetType
			if not assetType and data.itemSubType == BundleTypeIdStrings.DynamicHead then
				assetType = ASSET_TYPE_NAME_TO_ID_STRING.DynamicHead
			end
			if assetType then
				local v = { assetType = assetType }
				if bundleItem.meta and bundleItem.meta.headShape ~= nil then
					v.headShape = bundleItem.meta.headShape
				end

				if
					FFlagHeadRefinementFacialAnimationToggle
					and bundleItem.meta
					and bundleItem.meta.staticFacialAnimation ~= nil
				then
					v.staticFacialAnimation = bundleItem.meta.staticFacialAnimation
				end
				byId[bundleItem.id] = v
			end
		end

		bundleInfo = byId
		receivedBundleInfo = true
	end

	local v = {
		version = "1",
		itemId = data.itemId,
		itemType = data.itemType,
		itemSubType = data.itemSubType,
		selectedInTryOnManager = data.selectedInTryOnManager,
		isUnequipped = isUnequipped,
		receivedBundleInfo = receivedBundleInfo,
		bundleInfo = if FFlagAXMISEnableMultiShopping then bundleInfo else data.bundleInfo,
		widgetInfo = data.widgetInfo,
		isRecolorable = data.isRecolorable,
		selectedTimedOptionIndex = if FFlagAXDurablesForMIS then data.selectedTimedOptionIndex else nil,
	}

	if ASSET_TYPE_TO_ACCESSORY_TYPE[data.itemSubType] then
		local v2 = {
			order = data.overrideOrder or LAYERED_CLOTHING_ORDER[data.itemSubType],
			isLayered = LAYERED_ASSET_TYPES[data.itemSubType] ~= nil,
		}

		v = Cryo.Dictionary.join(v, v2)
	elseif ASSET_TYPE_ID_STRING_TO_MAKEUP_TYPE[data.itemSubType] then
		local v2 = {
			order = data.overrideOrder or LAYERED_MAKEUP_ORDER[data.itemSubType],
			isLayered = true,
		}

		v = Cryo.Dictionary.join(v, v2)
	end

	if not isUnequipped then
		v.itemRecency = itemRecency
		itemRecency += 1
	end

	return v
end

local function formatItemFromLookOutfit(data, lookType, lookId: string?, outfitId: string?)
	local v = {
		version = "1",
		itemId = data.itemId,
		itemType = data.itemType,
		itemSubType = data.itemSubType,
		selectedInTryOnManager = data.isNotSelectable ~= true,
		isUnequipped = false,
		receivedBundleInfo = false,
		lookId = lookId,
		outfitId = if FFlagAXPhotoboothMomentsPage then outfitId else nil,
		headShape = if FFlagAXTryOnWithoutEquippedBody then data.headShape else nil,
		staticFacialAnimation = if FFlagAXTryOnWithoutEquippedBody then data.staticFacialAnimation else nil,
	}

	if ASSET_TYPE_TO_ACCESSORY_TYPE[data.itemSubType] then
		local v2 = {
			order = data.order or LAYERED_CLOTHING_ORDER[data.itemSubType],
			isLayered = LAYERED_ASSET_TYPES[data.itemSubType] ~= nil,
		}
		v = Cryo.Dictionary.join(v, v2)
		if FFlagAXPhotoboothMomentsTryOnAccessoryAdjustments and outfitId ~= nil then
			v.position = data.position
			v.rotation = data.rotation
			v.scale = data.scale
		end
	elseif ASSET_TYPE_ID_STRING_TO_MAKEUP_TYPE[data.itemSubType] then
		local v2 = {
			order = data.order or LAYERED_MAKEUP_ORDER[data.itemSubType],
			isLayered = true,
		}
		v = Cryo.Dictionary.join(v, v2)
	end

	if lookType == LOOK_TYPE.Avatar or FFlagAXCatalogMakeupSupport and lookType == LOOK_TYPE.Makeup then
		v.itemRecency = data.tryOnItemOrder
	else
		v.itemRecency = itemRecency
	end

	itemRecency += 1

	return v
end

local function formatBundleFromLookOutfit(data, lookId: string?)
	local state = {
		version = "1",
		selectedInTryOnManager = data.isNotSelectable ~= true,
		isUnequipped = false,
		receivedBundleInfo = false,
		itemType = data.itemType,
		itemId = data.itemId,
		itemSubType = if FFlagAXMISEnableMultiShopping then data.itemSubType else nil,
		lookId = lookId,
	}

	local bundleInfo = {}
	for _, item in data.items do
		bundleInfo[item.itemId] = {
			assetType = item.itemSubType,
			order = LAYERED_CLOTHING_ORDER[item.itemSubType] or LAYERED_MAKEUP_ORDER[item.itemSubType],
			headShape = item.headShape,
		}
	end

	state.bundleInfo = bundleInfo
	state.itemRecency = data.tryOnItemOrder or itemRecency
	itemRecency += 1

	return state
end

local function removeItem(p, tryOnItems, data)
	local tryOnItemReducerKey = getTryOnItemReducerKey(data.itemId, data.itemType)
	local lastToggledItem = tryOnItems[tryOnItemReducerKey]
	lastToggledItem.isUnequipped = true

	local flag = data.itemSubType == ASSET_TYPE_NAME_TO_ID_STRING.Face
	local isBody = data.itemType == ItemTypeEnum.Bundle
		and BUNDLE_TYPE_ID_STRING_TO_NAME_FOR_BACKEND[data.itemSubType] == "Body"

	return Cryo.Dictionary.join(p, {
		TryOnItems = Cryo.Dictionary.join(tryOnItems, { [tryOnItemReducerKey] = Cryo.None }),
		LastToggledItem = lastToggledItem,
		LastTryOnClassicHeadShape = if flag then Cryo.None else nil,
		BodyColor3s = if isBody then Cryo.None else nil,
		BodyPartColorRangeIds = if isBody then Cryo.None else nil,
	})
end

local function isAnimationOrEmoteItem(lastToggledItem): boolean -- 1 equivalent call inferred from this helper
	if
		lastToggledItem.itemType == ItemTypeEnum.Asset
		and lastToggledItem.itemSubType == ASSET_TYPE_NAME_TO_ID_STRING.EmoteAnimation
	then
		return true
	end

	if
		lastToggledItem.itemType == ItemTypeEnum.Bundle
		and lastToggledItem.itemSubType == tostring(BundleTypeIdStrings.Animations)
	then
		return true
	end

	return false
end

local function getTryOnItemsContainsRecolorableBody(items): boolean
	for _, item in items do
		if
			item.itemType == "Bundle"
			and BUNDLE_TYPE_ID_STRING_TO_NAME_FOR_BACKEND[item.itemSubType] == "Body"
			and item.isRecolorable
		then
			return true
		end
	end
	return false
end

local function getTryOnItemsMakeupAndAvatarLookIds(tryOnItems)
	local v = Cryo.None
	local v2 = Cryo.None
	for _, tryOnItem in tryOnItems do
		if tryOnItem.lookId and not MAKEUP_LOOK_ASSET_TYPES[tryOnItem.itemSubType] then
			v = tryOnItem.lookId
		end

		if tryOnItem.lookId and MAKEUP_LOOK_ASSET_TYPES[tryOnItem.itemSubType] then
			v2 = tryOnItem.lookId
		end
	end
	return v, v2
end

local function reconcileAllTryOnState(data)
	local tryOnItems = data.TryOnItems
	local tryOnItemsMakeupAndAvatarLookIds, v
	if FFlagAXMISEnableMultiShopping then
		tryOnItemsMakeupAndAvatarLookIds, v = getTryOnItemsMakeupAndAvatarLookIds(tryOnItems)
	end
	local tryOnItemsContainsRecolorableBody = getTryOnItemsContainsRecolorableBody(tryOnItems)

	if FFlagAXMISEnableMultiShopping then
		tryOnItemsContainsRecolorableBody = tryOnItemsContainsRecolorableBody or tryOnItemsMakeupAndAvatarLookIds ~= nil
	end

	if FFlagAXPhotoboothMomentsPage then
		tryOnItemsContainsRecolorableBody = tryOnItemsContainsRecolorableBody or data.OutfitId ~= nil
	end
	local bodyColor3s = if tryOnItemsContainsRecolorableBody then data.BodyColor3s else Cryo.None
	local bodyPartColorRangeIds = if tryOnItemsContainsRecolorableBody then data.BodyPartColorRangeIds else Cryo.None

	local defaultTryOnBodyColorsToggled
	if tryOnItemsContainsRecolorableBody then
		defaultTryOnBodyColorsToggled = data.DefaultTryOnBodyColorsToggled
	else
		defaultTryOnBodyColorsToggled = false
	end

	local v2 = if FFlagAXMISEnableMultiShopping then tutils.fieldCount(tryOnItems) == 0 else nil

	local v3 = if FFlagAXMISEnableMultiShopping then (if v2 then Cryo.None else data.LookType) else nil

	local v4 = if FFlagAXMISEnableMultiShopping then (if v2 or not v then Cryo.None else LOOK_TYPE.Makeup) else nil

	return Cryo.Dictionary.join(data, {
		BodyColor3s = bodyColor3s,
		BodyPartColorRangeIds = bodyPartColorRangeIds,
		DefaultTryOnBodyColorsToggled = defaultTryOnBodyColorsToggled,
		AvatarType = if FFlagAXLookTryOnConvertR6ToR15 and tryOnItemsMakeupAndAvatarLookIds == Cryo.None and data.OutfitId == nil
			then Cryo.None
			else nil,

		LookId = if FFlagAXMISEnableMultiShopping then tryOnItemsMakeupAndAvatarLookIds else nil,
		LookType = if FFlagAXMISEnableMultiShopping then v3 else nil,
		MakeupLookId = if FFlagAXMISEnableMultiShopping then v else nil,
		MakeupLookType = if FFlagAXMISEnableMultiShopping then v4 else nil,
		ShouldTryOnWithoutEquippedItems =
			if FFlagAXMISEnableMultiShopping then not v2 and data.ShouldTryOnWithoutEquippedItems else nil,

		ShouldTryOnWithoutEquippedBody =
			if FFlagAXTryOnWithoutEquippedBody then not v2 and data.ShouldTryOnWithoutEquippedBody else nil,
	})
end

local v = {
	TryOnItems = {},
	DefaultTryOnBodyColorsToggled = false,
	LookId = nil,
	LookType = nil,
	MakeupLookId = nil,
	MakeupLookType = nil,
	LastToggledLookType = nil,
	LastTryOnClassicHeadShape = nil,
	OutfitIdMap = {},
	ShouldTryOnWithoutEquippedItems = if FFlagAXMISEnableMultiShopping then false else nil,
	ShouldTryOnWithoutEquippedBody = if FFlagAXTryOnWithoutEquippedBody then false else nil,
	BackgroundPreview = nil,
	AvatarType = nil,
	OutfitId = nil,
}

return Rodux.createReducer(v, {
	[TryOnColorUpdated.name] = function(p, p2)
		local clone = table.clone(p or v)
		clone.BodyColor3s = p2.colors
		clone.BodyPartColorRangeIds = p2.bodyPartColorRangeIds
		return clone
	end,

	[ToggleTryOn.name] = function(p, data)
		local v2 = p or v
		local tryOnItems = v2.TryOnItems or {}
		local hasLookId = v2.LookId ~= nil
		local tryOnItemReducerKey = getTryOnItemReducerKey(data.itemId, data.itemType)

		local v3
		if FFlagAXMISEnableMultiShopping then
			v3 = tryOnItems[tryOnItemReducerKey] ~= nil
		else
			v3 = tryOnItems[tryOnItemReducerKey] ~= nil and not hasLookId
		end

		if v3 then
			if FFlagAXMISEnableMultiShopping then
				return reconcileAllTryOnState(removeItem(v2, tryOnItems, data))
			end
			return removeItem(v2, tryOnItems, data)
		end

		if FFlagAXMISEnableMultiShopping and data.resetTryOnsBeforeToggleOn then
			tryOnItems = {}
		end

		local v4 = ReducerUtils.filterTryOns(tryOnItems, data)
		local lastToggledItem = formatItem(data, false)
		if FFlagAXMISEnableMultiShopping then
			v4 = getFilteredTryOnItems(tryOnItems, lastToggledItem)
		end
		local lastAnimOrEmoteToggledItem
		if isAnimationOrEmoteItem(lastToggledItem) then -- inferred equivalent call
			lastAnimOrEmoteToggledItem = lastToggledItem
		end

		if not FFlagAXMISEnableMultiShopping and hasLookId then
			return Cryo.Dictionary.join(v2, {
				TryOnItems = { [data.itemId] = lastToggledItem },
				LastToggledItem = lastToggledItem,
				LastAnimOrEmoteToggledItem = lastAnimOrEmoteToggledItem,
				LookId = Cryo.None,
				AvatarType = if FFlagAXLookTryOnConvertR6ToR15 and v2.OutfitId == nil then Cryo.None else nil,

				BodyColor3s = {},
				BodyPartColorRangeIds = Cryo.None,
				DefaultTryOnBodyColorsToggled = false,
			})
		end

		local joined = Cryo.Dictionary.join(v4, { [tryOnItemReducerKey] = lastToggledItem })
		local tryOnItemsContainsRecolorableBody = getTryOnItemsContainsRecolorableBody(joined)

		if FFlagAXPhotoboothMomentsPage then
			tryOnItemsContainsRecolorableBody = tryOnItemsContainsRecolorableBody or v2.OutfitId ~= nil
		end
		local bodyColor3s = if tryOnItemsContainsRecolorableBody then v2.BodyColor3s else Cryo.None

		local bodyPartColorRangeIds
		if tryOnItemsContainsRecolorableBody then
			bodyPartColorRangeIds = v2.BodyPartColorRangeIds
		else
			bodyPartColorRangeIds = Cryo.None
		end

		local defaultTryOnBodyColorsToggled
		if tryOnItemsContainsRecolorableBody then
			defaultTryOnBodyColorsToggled = v2.DefaultTryOnBodyColorsToggled
		else
			defaultTryOnBodyColorsToggled = false
		end

		local joined2 = Cryo.Dictionary.join(v2, {
			TryOnItems = joined,
			LastToggledItem = lastToggledItem,
			LastAnimOrEmoteToggledItem = lastAnimOrEmoteToggledItem,
			BodyColor3s = bodyColor3s,
			BodyPartColorRangeIds = bodyPartColorRangeIds,
			DefaultTryOnBodyColorsToggled = defaultTryOnBodyColorsToggled,
		})
		if FFlagAXMISEnableMultiShopping then
			if FFlagAXCatalogMakeupSupport then
				joined = removeMakeupAssetsFromTryOnsIfOverLimit(joined)
			end

			joined2 = Cryo.Dictionary.join(joined2, {
				TryOnItems = joined,
				LastToggledItem = lastToggledItem,
				LastAnimOrEmoteToggledItem = lastAnimOrEmoteToggledItem,
			})
			return reconcileAllTryOnState(joined2)
		end
		return joined2
	end,

	[TryOnClassicHeadShape.name] = function(p, p2)
		return Cryo.Dictionary.join(p, {
			LastTryOnClassicHeadShape = if p2.headShape then p2.headShape else Cryo.None,
		})
	end,

	[TryOnLooksOutfit.name] = function(p, data)
		local v2 = p or v
		local clone = {}

		if FFlagAXMISEnableMultiShopping and FFlagAXCatalogMakeupSupport and data.lookType == LOOK_TYPE.Makeup then
			clone = table.clone(v2.TryOnItems)

			for k, v3 in clone do
				if MAKEUP_LOOK_ASSET_TYPES[v3.itemSubType] then
					clone[k] = nil
				end
			end
		end

		for _, data2 in data.assetItemIdTypeAndSubtype do
			local tryOnItemReducerKey = getTryOnItemReducerKey(data2.itemId, data2.itemType)
			clone[tryOnItemReducerKey] = formatItemFromLookOutfit(
				data2,
				data.lookType,
				if FFlagAXMISEnableMultiShopping then data.lookId else nil,
				if FFlagAXPhotoboothMomentsPage then data.outfitId else nil
			)
		end

		if data.bundleItemIdTypeAndSubtype ~= nil then
			for _, data2 in data.bundleItemIdTypeAndSubtype do
				local tryOnItemReducerKey = getTryOnItemReducerKey(data2.itemId, data2.itemType)
				clone[tryOnItemReducerKey] = formatBundleFromLookOutfit(
					data2,
					if FFlagAXMISEnableMultiShopping then data.lookId else nil
				)
			end
		end

		if FFlagAXMISEnableMultiShopping and FFlagAXCatalogMakeupSupport and data.lookType == LOOK_TYPE.Makeup then
			return Cryo.Dictionary.join(v2, {
				TryOnItems = clone,
				MakeupLookId = if data.lookId then data.lookId else Cryo.None,
				MakeupLookType = data.lookType,
				LastToggledLookType = data.lookType,
				MakeupLookAnalyticsInfo = if data.analyticsInfo then data.analyticsInfo else Cryo.None,
			})
		end

		return Cryo.Dictionary.join(v2, {
			TryOnItems = clone,
			LookId = if data.lookId then data.lookId else Cryo.None,
			LookAnalyticsInfo = if data.analyticsInfo then data.analyticsInfo else Cryo.None,
			LookType = data.lookType,
			MakeupLookId = Cryo.None,
			MakeupLookType = Cryo.None,
			MakeupLookAnalyticsInfo = Cryo.None,
			LastToggledLookType = if FFlagAXMISEnableMultiShopping then data.lookType else nil,
			BodyColor3s = if data.bodyColor3s then data.bodyColor3s else Cryo.None,
			BodyPartColorRangeIds = if data.bodyPartColorRangeIds then data.bodyPartColorRangeIds else Cryo.None,
			DefaultTryOnBodyColorsToggled = Cryo.None,
			Scale = if data.scale then data.scale else Cryo.None,
			ShouldTryOnWithoutEquippedItems = if FFlagAXMISEnableMultiShopping
				then data.lookId ~= nil or FFlagAXPhotoboothMomentsPage and data.outfitId ~= nil
				else nil,

			ShouldTryOnWithoutEquippedBody =
				if FFlagAXTryOnWithoutEquippedBody then data.shouldTryOnWithoutEquippedBody == true else nil,

			AvatarType = if FFlagAXPhotoboothMomentsPage or FFlagAXLookTryOnConvertR6ToR15
				then (if data.avatarType then data.avatarType else Cryo.None)
				else nil,

			OutfitId = if FFlagAXPhotoboothMomentsPage
				then (if data.outfitId ~= nil then data.outfitId else Cryo.None)
				else nil,
		})
	end,

	[SetEquippedInTryOnManager.name] = function(p, data)
		local v2 = p or v
		local tryOnItems = v2.TryOnItems or {}

		local tryOnItemReducerKey = getTryOnItemReducerKey(data.itemId, data.itemType)
		if tryOnItems[tryOnItemReducerKey] == nil then
			return v2
		end

		return Cryo.Dictionary.join(v2, {
			TryOnItems = Cryo.Dictionary.join(tryOnItems, {
				[tryOnItemReducerKey] = Cryo.Dictionary.join(tryOnItems[tryOnItemReducerKey], {
					selectedInTryOnManager = data.selectedInTryOnManager,
				}),
			}),
		})
	end,

	[SetSelectedTimedOption.name] = function(p, data)
		local v2 = p or v
		local tryOnItems = v2.TryOnItems or {}

		local tryOnItemReducerKey = getTryOnItemReducerKey(data.itemId, data.itemType)
		if tryOnItems[tryOnItemReducerKey] == nil then
			return v2
		end

		return Cryo.Dictionary.join(v2, {
			TryOnItems = Cryo.Dictionary.join(tryOnItems, {
				[tryOnItemReducerKey] = Cryo.Dictionary.join(tryOnItems[tryOnItemReducerKey], {
					selectedTimedOptionIndex = data.selectedTimedOptionIndex,
				}),
			}),
		})
	end,

	[RemoveUnselectedItemsFromTryOn.name] = function(p, _)
		local v2 = p or v
		local tryOnItems = v2.TryOnItems or {}

		local tryOnItems2 = {}
		for k, tryOnItem in tryOnItems do
			if tryOnItem.selectedInTryOnManager then
				tryOnItems2[k] = tryOnItem
			end
		end

		return Cryo.Dictionary.join(v2, { TryOnItems = tryOnItems2 })
	end,

	[RemoveLookFromTryOn.name] = if FFlagAXMISEnableMultiShopping
		then function(p, p2)
			local v2 = p or v
			local tryOnItems = v2.TryOnItems or {}
			local tryOnItems2 = {}
			for k, tryOnItem in tryOnItems do
				if tryOnItem.lookId ~= p2.lookId then
					tryOnItems2[k] = tryOnItem
				end
			end

			if FFlagAXCatalogMakeupSupport and v2.MakeupLookId == p2.lookId then
				return Cryo.Dictionary.join(v2, {
					TryOnItems = tryOnItems2,
					MakeupLookId = Cryo.None,
					MakeupLookType = Cryo.None,
					MakeupLookAnalyticsInfo = Cryo.None,
					LastToggledLookType = Cryo.None,
				})
			end

			return Cryo.Dictionary.join(v2, {
				TryOnItems = tryOnItems2,
				LookId = Cryo.None,
				AvatarType = if FFlagAXLookTryOnConvertR6ToR15 and v2.OutfitId == nil then Cryo.None else nil,

				LookType = Cryo.None,
				LookAnalyticsInfo = Cryo.None,
				BodyColor3s = Cryo.None,
				BodyPartColorRangeIds = Cryo.None,
				Scale = Cryo.None,
				LastToggledLookType = Cryo.None,
				ShouldTryOnWithoutEquippedItems = false,
				ShouldTryOnWithoutEquippedBody = if FFlagAXTryOnWithoutEquippedBody then false else nil,
			})
		end
		else nil,

	[RemoveFromTryOn.name] = function(p, p2)
		local v2 = p or v
		local tryOnItems = v2.TryOnItems or {}

		local itemInTryOnItems = findItemInTryOnItems(tryOnItems, p2.itemId, p2.itemType)

		if itemInTryOnItems ~= nil then
			return reconcileAllTryOnState(removeItem(v2, tryOnItems, itemInTryOnItems))
		end

		return v2
	end,

	[RemoveLookItemsFromTryOn.name] = function(p, data)
		local v2 = p or v
		if data.lookId == v2.LookId then
			local tryOnItems = v2.TryOnItems or {}

			for _, assetId in data.assetIds do
				local tryOnItemReducerKey = getTryOnItemReducerKey(assetId, ItemTypeEnum.Asset)
				if tryOnItems[tryOnItemReducerKey] ~= nil then
					tryOnItems = Cryo.Dictionary.join(tryOnItems, {
						[tryOnItemReducerKey] = Cryo.None,
					})
				end
			end

			if data.bundleIds ~= nil then
				for _, bundleId in data.bundleIds do
					local tryOnItemReducerKey = getTryOnItemReducerKey(bundleId, ItemTypeEnum.Bundle)
					if tryOnItems[tryOnItemReducerKey] ~= nil then
						tryOnItems = Cryo.Dictionary.join(tryOnItems, {
							[tryOnItemReducerKey] = Cryo.None,
						})
					end
				end
			end

			v2 = Cryo.Dictionary.join(v2, {
				TryOnItems = tryOnItems,
				LookId = Cryo.None,
				AvatarType = if FFlagAXLookTryOnConvertR6ToR15 and v2.OutfitId == nil then Cryo.None else nil,

				LookType = Cryo.None,
				BodyColor3s = Cryo.None,
				BodyPartColorRangeIds = Cryo.None,
				Scale = Cryo.None,
				ShouldTryOnWithoutEquippedItems = if FFlagAXMISEnableMultiShopping then false else nil,
				ShouldTryOnWithoutEquippedBody = if FFlagAXTryOnWithoutEquippedBody then false else nil,
			})
		end

		if FFlagAXMISEnableMultiShopping and FFlagAXCatalogMakeupSupport and data.lookId == v2.MakeupLookId then
			local tryOnItems = v2.TryOnItems or {}

			for _, assetId in data.assetIds do
				local tryOnItemReducerKey = getTryOnItemReducerKey(assetId, ItemTypeEnum.Asset)
				if tryOnItems[tryOnItemReducerKey] ~= nil then
					tryOnItems = Cryo.Dictionary.join(tryOnItems, {
						[tryOnItemReducerKey] = Cryo.None,
					})
				end
			end

			if data.bundleIds ~= nil then
				for _, bundleId in data.bundleIds do
					local tryOnItemReducerKey = getTryOnItemReducerKey(bundleId, ItemTypeEnum.Bundle)
					if tryOnItems[tryOnItemReducerKey] ~= nil then
						tryOnItems = Cryo.Dictionary.join(tryOnItems, {
							[tryOnItemReducerKey] = Cryo.None,
						})
					end
				end
			end

			v2 = Cryo.Dictionary.join(v2, {
				TryOnItems = tryOnItems,
				MakeupLookId = Cryo.None,
				MakeupLookType = Cryo.None,
			})
		end
		return v2
	end,

	[ReceivedBundleInfoForTryOn.name] = function(p, p2)
		local v2 = p or v
		local tryOnItems = v2.TryOnItems or {}

		local tryOnItemReducerKey = getTryOnItemReducerKey(p2.itemId, ItemTypeEnum.Bundle)
		local tryOnItem = tryOnItems[tryOnItemReducerKey]

		if tryOnItem then
			local clone = table.clone(v2.OutfitIdMap or {})
			clone[p2.itemId] = p2.outfitId

			return Cryo.Dictionary.join(v2, {
				TryOnItems = Cryo.Dictionary.join(tryOnItems, {
					[tryOnItemReducerKey] = Cryo.Dictionary.join(tryOnItems[tryOnItemReducerKey], {
						receivedBundleInfo = true,
					}),
				}),

				OutfitIdMap = clone,
			})
		end
		return v2
	end,

	[ClearTryOns.name] = function(data, p)
		if data then
			local hasLookId
			if FFlagAXPhotoboothMomentsPage then
				hasLookId = data.LookId ~= nil or data.OutfitId ~= nil
			else
				hasLookId = data.LookId ~= nil
			end
			local retainTryOnColor = not hasLookId and p.retainTryOnColor
			return Cryo.Dictionary.join(v, {
				LastTryOnClassicHeadShape = data.LastTryOnClassicHeadShape,
				DefaultTryOnBodyColorsToggled = if retainTryOnColor then data.DefaultTryOnBodyColorsToggled else nil,

				BodyColor3s = if retainTryOnColor then data.BodyColor3s else nil,
				BodyPartColorRangeIds = if retainTryOnColor then data.BodyPartColorRangeIds else nil,
				OutfitIdMap = if data then data.OutfitIdMap else {},
				ShouldTryOnWithoutEquippedItems = if FFlagAXMISEnableMultiShopping then false else nil,
				ShouldTryOnWithoutEquippedBody = if FFlagAXTryOnWithoutEquippedBody then false else nil,
				LastToggledLookType =
					if FFlagAXMISEnableMultiShopping and FFlagAXCatalogMakeupSupport then Cryo.None else nil,
			})
		end

		return v
	end,

	[NavigatedToNonTryOnPage.name] = function(p, _)
		local clone = table.clone(v)
		if p and p.OutfitIdMap then
			clone.OutfitIdMap = p.OutfitIdMap
		end
		return clone
	end,

	[NavigatedToTryOnPage.name] = function(p, _)
		local clone = table.clone(v)
		if p and p.OutfitIdMap then
			clone.OutfitIdMap = p.OutfitIdMap
		end
		return clone
	end,

	[SetBackgroundPreview.name] = function(p, p2)
		local clone = table.clone(p or v)
		clone.BackgroundPreview = p2.previewKey
		return clone
	end,

	[DefaultTryOnBodyColorsToggled.name] = function(p, p2)
		local clone = table.clone(p or v)

		clone.DefaultTryOnBodyColorsToggled = p2.state
		return clone
	end,

	[SetOrderForTryOns.name] = function(p, p2)
		local itemIdToOrderMap = p2.itemIdToOrderMap
		local v2 = p or v

		for k, order in itemIdToOrderMap do
			local tryOnItems = v2.TryOnItems or {}

			local tryOnItemReducerKey = getTryOnItemReducerKey(k, ItemTypeEnum.Asset)

			if tryOnItems[tryOnItemReducerKey] and tryOnItems[tryOnItemReducerKey].itemType ~= ItemTypeEnum.Bundle then
				v2 = Cryo.Dictionary.join(v2, {
					TryOnItems = Cryo.Dictionary.join(tryOnItems, {
						[tryOnItemReducerKey] = Cryo.Dictionary.join(tryOnItems[tryOnItemReducerKey], {
							order = order,
						}),
					}),
				})
			elseif not tryOnItems[tryOnItemReducerKey] then
				for k2, tryOnItem in tryOnItems do
					if
						tryOnItem.bundleInfo
						and tryOnItem.bundleInfo[k]
						and tryOnItem.itemId ~= Constants.AVATAR_BLOCKY_DEFAULT_BUNDLE_ID
					then
						local bundleInfo = tryOnItem.bundleInfo
						local joined = Cryo.Dictionary.join(bundleInfo, {
							[k] = Cryo.Dictionary.join(bundleInfo[k], { order = order }),
						})

						v2 = Cryo.Dictionary.join(p, {
							TryOnItems = Cryo.Dictionary.join(tryOnItems, {
								[k2] = Cryo.Dictionary.join(tryOnItems[k2], { bundleInfo = joined }),
							}),
						})
						break
					end
				end
			end
		end

		return v2
	end,

	[SetAccessoryAdjustments.name] = function(p, data)
		local v2 = p or v
		local tryOnItems = v2.TryOnItems or {}
		for k, tryOnItem in tryOnItems do
			if tryOnItem.itemType == "Asset" then
				if tryOnItem.itemId == data.itemId then
					return Cryo.Dictionary.join(v2, {
						TryOnItems = Cryo.Dictionary.join(tryOnItems, {
							[k] = Cryo.Dictionary.join(tryOnItem, {
								position = data.position,
								rotation = data.rotation,
								scale = data.scale,
							}),
						}),
					})
				end
			elseif tryOnItem.itemType == "Bundle" then
				for k2, tryOnItem2 in tryOnItems do
					if tryOnItem2.bundleInfo and tryOnItem2.bundleInfo[data.itemId] then
						local bundleInfo = tryOnItem2.bundleInfo
						local joined = Cryo.Dictionary.join(bundleInfo, {
							[data.itemId] = Cryo.Dictionary.join(bundleInfo[data.itemId], {
								position = data.position,
								rotation = data.rotation,
								scale = data.scale,
							}),
						})

						return Cryo.Dictionary.join(p, {
							TryOnItems = Cryo.Dictionary.join(tryOnItems, {
								[k2] = Cryo.Dictionary.join(tryOnItems[k2], { bundleInfo = joined }),
							}),
						})
					end
				end
			end
		end

		return v2
	end,

	[AddSelectedBundleInfo.name] = function(p, p2)
		local v2 = p or v
		local tryOnItems = v2.TryOnItems or {}

		local tryOnItemReducerKey = getTryOnItemReducerKey(p2.bundleId, ItemTypeEnum.Bundle)

		if tryOnItems[tryOnItemReducerKey] then
			return Cryo.Dictionary.join(v2, {
				TryOnItems = Cryo.Dictionary.join(tryOnItems, {
					[tryOnItemReducerKey] = Cryo.Dictionary.join(tryOnItems[tryOnItemReducerKey], {
						bundleInfo = p2.bundleInfo,
					}),
				}),
			})
		end

		return v2
	end,

	[SetOutfitTryOns.name] = function(_, p)
		return p.outfitTryOns
	end,

	[RemoveLook.name] = function(p, p2)
		local v2 = p or v
		if
			p2.lookId == v2.LookId
			or FFlagAXMISEnableMultiShopping and FFlagAXCatalogMakeupSupport and p2.lookId == v2.MakeupLookId
		then
			local tryOnItems = {}

			if FFlagAXMISEnableMultiShopping then
				for k, tryOnItem in v2.TryOnItems or {} do
					if tryOnItem.lookId ~= p2.lookId then
						tryOnItems[k] = tryOnItem
					end
				end
			end

			if FFlagAXMISEnableMultiShopping and FFlagAXCatalogMakeupSupport then
				if p2.lookId == v2.LookId then
					v2 = Cryo.Dictionary.join(v2, {
						TryOnItems = tryOnItems,
						LookId = Cryo.None,
						AvatarType = if FFlagAXLookTryOnConvertR6ToR15 and v2.OutfitId == nil then Cryo.None else nil,

						LookType = Cryo.None,
						BodyColor3s = Cryo.None,
						BodyPartColorRangeIds = Cryo.None,
						Scale = Cryo.None,
						ShouldTryOnWithoutEquippedItems = false,
						ShouldTryOnWithoutEquippedBody = if FFlagAXTryOnWithoutEquippedBody then false else nil,
						LastToggledLookType = Cryo.None,
					})
				end

				if p2.lookId == v2.MakeupLookId then
					v2 = Cryo.Dictionary.join(v2, {
						TryOnItems = tryOnItems,
						MakeupLookId = Cryo.None,
						MakeupLookType = Cryo.None,
						LastToggledLookType = Cryo.None,
					})
				end
			else
				v2 = Cryo.Dictionary.join(v2, {
					TryOnItems = tryOnItems,
					LookId = Cryo.None,
					AvatarType = if FFlagAXLookTryOnConvertR6ToR15 and v2.OutfitId == nil then Cryo.None else nil,

					LookType = Cryo.None,
					BodyColor3s = Cryo.None,
					BodyPartColorRangeIds = Cryo.None,
					Scale = Cryo.None,
					ShouldTryOnWithoutEquippedItems = if FFlagAXMISEnableMultiShopping then false else nil,
					ShouldTryOnWithoutEquippedBody = if FFlagAXTryOnWithoutEquippedBody then false else nil,
				})
			end
		end

		return v2
	end,

	[CharacterHistoryStateChangeButtonActivated.name] = function(p, p2)
		if p2.tryOn and p2.tryOn.OutfitTryOn then
			return table.clone(p2.tryOn.OutfitTryOn)
		end
		return p
	end,

	[SetLastToggledLookType.name] = if FFlagAXMISEnableMultiShopping
		then function(p, p2)
			local v2 = p or v
			return Cryo.Dictionary.join(v2, { LastToggledLookType = p2.lastToggledLookType })
		end
		else nil,
})