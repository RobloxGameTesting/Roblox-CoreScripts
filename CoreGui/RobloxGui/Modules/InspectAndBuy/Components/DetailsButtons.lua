local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local Package = script.Parent.Parent
local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local Constants = require(Package.Constants)
local UtilityFunctions = require(Package.UtilityFunctions)
local FavoritesButton = require(Package.Components.FavoritesButton)
local TryOnButton = require(Package.Components.TryOnButton)
local BuyButton = require(Package.Components.BuyButton)
local InspectAndBuyControllerBar = require(Package.Components.InspectAndBuyControllerBar)
local GetIsFavorite = require(Package.Selectors.GetIsFavorite)
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)
local tutils = require(CorePackages.Packages.tutils)

local GetFFlagIBGateUGC4ACollectibleAssetsBundles = require(Package.Flags.GetFFlagIBGateUGC4ACollectibleAssetsBundles)

local GetFFlagIBEnableCollectiblesSystemSupport = require(Package.Flags.GetFFlagIBEnableCollectiblesSystemSupport)

local DetailsButtons = Roact.PureComponent:extend("DetailsButtons")

local function isAnimationAsset(assetTypeId): boolean -- 1 equivalent call inferred from this helper
	return Constants.AnimationAssetTypes[assetTypeId] ~= nil
end

local function getBuyText(assetInfo, locale, collectibleQuantityLimitReached, price)
	local buyText

	local isLimited = assetInfo.isLimited or GetFFlagIBEnableCollectiblesSystemSupport() and assetInfo.isLimitedUnique

	if price then
		buyText = RobloxTranslator:FormatByKeyForLocale("InGame.InspectMenu.Action.FromResale", locale, {
			PRICE = tostring(price),
		})
	elseif collectibleQuantityLimitReached and assetInfo.isForSale then
		buyText = RobloxTranslator:FormatByKeyForLocale("InGame.InspectMenu.Action.LimitReached", locale)
	elseif
		assetInfo.price ~= nil
		and assetInfo.productType == Constants.ProductType.CollectibleItem
		and assetInfo.isForSale
	then
		buyText = assetInfo.price
	elseif assetInfo.owned then
		buyText = RobloxTranslator:FormatByKeyForLocale("InGame.InspectMenu.Label.Owned", locale)
	elseif isLimited then
		buyText = RobloxTranslator:FormatByKeyForLocale("InGame.InspectMenu.Label.Limited", locale)
	elseif not assetInfo.isForSale and not isLimited then
		buyText = RobloxTranslator:FormatByKeyForLocale("InGame.InspectMenu.Label.Offsale", locale)
	elseif assetInfo.isForSale then
		if assetInfo.premiumPricing ~= nil then
			if Players.LocalPlayer.MembershipType == Enum.MembershipType.Premium then
				buyText = assetInfo.premiumPricing.premiumPriceInRobux
			elseif assetInfo.price == nil then
				buyText = RobloxTranslator:FormatByKeyForLocale("InGame.InspectMenu.Label.PremiumOnly", locale)
			else
				buyText = assetInfo.price
			end
		else
			buyText = assetInfo.price
		end
	end
	return buyText
end

function DetailsButtons:init()
	self.tryOnButtonRef = Roact.createRef()
	self.buyButtonRef = Roact.createRef()
	self.favoriteButtonRef = Roact.createRef()
end

function DetailsButtons:didUpdate(p)
	local detailsInformation = self.props.detailsInformation
	local gamepadEnabled = self.props.gamepadEnabled

	local viewingDetails = detailsInformation.viewingDetails

	if viewingDetails then
		local visible = self.props.visible

		if gamepadEnabled and visible then
			GuiService.SelectedCoreObject = self.favoriteButtonRef.current
		end
	elseif self.props.assetInfo.bundlesAssetIsIn == nil and detailsInformation.viewingDetails and gamepadEnabled then
		GuiService.SelectedCoreObject = nil
	end

	local overlay = self.props.overlay
	local overlay2 = p.overlay
	if gamepadEnabled and overlay and overlay.overlay == nil and overlay2 and overlay2.overlay ~= nil then
		GuiService.SelectedCoreObject = self.tryOnButtonRef.current
	end
end

function DetailsButtons:calculateBuyStatusForLimitedItem(assetInfo, locale, forSale)
	local limited2Point0_Or_LimitedCollectible = UtilityFunctions.isLimited2Point0_Or_LimitedCollectible(assetInfo)
	local limited1Point0 = UtilityFunctions.isLimited1Point0(assetInfo)
		or UtilityFunctions.isLimited1Point0_LimitedUnique(assetInfo)
	local collectibleQuantityLimitReached
	local collectibleLowestResalePrice
	local collectibleLowestAvailableResaleItemInstanceId
	local collectibleLowestAvailableResaleProductId
	local collectibleItemId

	if limited2Point0_Or_LimitedCollectible then
		forSale = assetInfo.isForSale

		local resellableInstances = self.props.resellableInstances

		local fieldCount = resellableInstances
			and resellableInstances[assetInfo.collectibleItemId]
			and tutils.fieldCount(resellableInstances[assetInfo.collectibleItemId])

		collectibleQuantityLimitReached = fieldCount
			and assetInfo.collectibleQuantityLimitPerUser ~= nil
			and assetInfo.collectibleQuantityLimitPerUser > 0
			and fieldCount >= assetInfo.collectibleQuantityLimitPerUser
		local v = assetInfo.collectibleLowestAvailableResaleProductId
			and assetInfo.collectibleLowestAvailableResaleProductId ~= ""

		local v2
		if assetInfo.remaining > 0 then
			v2 = v and (assetInfo.price or 0) > assetInfo.collectibleLowestResalePrice
		else
			v2 = v and assetInfo.collectibleLowestResalePrice
		end

		if v then
			if not forSale or collectibleQuantityLimitReached or v2 then
				collectibleLowestResalePrice = assetInfo.collectibleLowestResalePrice
				collectibleLowestAvailableResaleItemInstanceId = assetInfo.collectibleLowestAvailableResaleItemInstanceId
				collectibleLowestAvailableResaleProductId = assetInfo.collectibleLowestAvailableResaleProductId
				collectibleItemId = assetInfo.collectibleItemId
				forSale = true
			end
		elseif collectibleQuantityLimitReached then
			forSale = false
		end
	else
		forSale = assetInfo.isForSale and not assetInfo.owned and not limited1Point0
	end

	if forSale and assetInfo.price == nil and assetInfo.premiumPricing ~= nil then
		forSale = Players.LocalPlayer.MembershipType == Enum.MembershipType.Premium
	end
	local buyText = getBuyText(assetInfo, locale, collectibleQuantityLimitReached, collectibleLowestResalePrice)

	local forSale2 = assetInfo.price ~= nil and not assetInfo.owned and forSale
		or collectibleLowestResalePrice ~= nil
		or assetInfo.price ~= nil and assetInfo.productType == Constants.ProductType.CollectibleItem and forSale

	return {
		buyText = buyText,
		showRobuxIcon = forSale2,
		forSale = forSale,
		collectibleQuantityLimitReached = collectibleQuantityLimitReached,
		collectibleLowestResalePrice = collectibleLowestResalePrice,
		collectibleLowestAvailableResaleItemInstanceId = collectibleLowestAvailableResaleItemInstanceId,
		collectibleLowestAvailableResaleProductId = collectibleLowestAvailableResaleProductId,
		collectibleItemId = collectibleItemId,
	}
end

function DetailsButtons:render()
	local locale = self.props.locale
	local assetInfo = self.props.assetInfo
	local showRobuxIcon = false
	local showTryOn = false
	local buyText, forSale, hasParentBundleId, bundleId, itemType, itemId
	local partOfBundleAndOffsale
	local collectibleItemId
	local collectibleLowestResalePrice
	local collectibleLowestAvailableResaleProductId
	local collectibleLowestAvailableResaleItemInstanceId
	if assetInfo then
		hasParentBundleId = assetInfo.parentBundleId ~= nil

		partOfBundleAndOffsale = hasParentBundleId and not assetInfo.isForSale

		if hasParentBundleId then
			bundleId = UtilityFunctions.getBundleId(assetInfo)
			itemType = Constants.ItemType.Bundle
			itemId = bundleId
		else
			itemType = Constants.ItemType.Asset
			itemId = assetInfo.assetId
		end

		local buyStatusForLimitedItem = self:calculateBuyStatusForLimitedItem(assetInfo, locale, forSale)

		buyText = buyStatusForLimitedItem.buyText
		showRobuxIcon = buyStatusForLimitedItem.showRobuxIcon
		forSale = buyStatusForLimitedItem.forSale
		local _collectibleQuantityLimitReached = buyStatusForLimitedItem.collectibleQuantityLimitReached
		collectibleLowestResalePrice = buyStatusForLimitedItem.collectibleLowestResalePrice
		collectibleLowestAvailableResaleProductId = buyStatusForLimitedItem.collectibleLowestAvailableResaleProductId
		collectibleLowestAvailableResaleItemInstanceId = buyStatusForLimitedItem.collectibleLowestAvailableResaleItemInstanceId
		collectibleItemId = buyStatusForLimitedItem.collectibleItemId

		showTryOn = not isAnimationAsset(assetInfo.assetTypeId) -- inferred equivalent call

		if
			Constants.AssetTypeIdStringToHumanoidDescriptionProp[assetInfo.assetTypeId] == nil
			and Constants.AssetTypeIdToAccessoryTypeEnum[assetInfo.assetTypeId] == nil
		then
			showTryOn = false
		end
	end

	local v
	if GetFFlagIBGateUGC4ACollectibleAssetsBundles() then
		v = UtilityFunctions.isUnlimitedCollectibleAsset(itemType, assetInfo)
			or UtilityFunctions.isLimitedBundle(itemType, assetInfo)
			or UtilityFunctions.isUnlimitedCollectibleBundle(itemType, assetInfo)
	end

	if assetInfo then
		collectibleItemId = assetInfo.collectibleItemId

		local assetBundle = self.props.assetBundles[assetInfo.assetId]
		v = hasParentBundleId and #assetBundle > 1
	end

	local gamepadEnabled = self.props.detailsInformation.viewingDetails and self.props.gamepadEnabled

	return Roact.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 51),
		Position = UDim2.new(0, 0, 1, -51),
	}, {
		UIListLayout = Roact.createElement("UIListLayout", {
			Padding = UDim.new(0, 10),
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		ControllerBar = gamepadEnabled and Roact.createElement(InspectAndBuyControllerBar, {
			showTryOn = showTryOn,
			tryingOn = self.props.tryingOn,
			showFavorite = true,
			isFavorited = self.props.isFavorited,
		}),
		FavoriteButton = Roact.createElement(FavoritesButton, {
			favoriteButtonRef = self.favoriteButtonRef,
		}),
		TryOnButton = Roact.createElement(TryOnButton, {
			showTryOn = showTryOn,
			assetInfo = assetInfo,
			partOfBundleAndOffsale = partOfBundleAndOffsale,
			bundleId = bundleId,
			tryOnButtonRef = self.tryOnButtonRef,
			localPlayerModel = self.props.localPlayerModel,
		}),
		TryOnFiller = Roact.createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			Size = UDim2.new(0.5, -32, 0, 44),
			Visible = not showTryOn,
			LayoutOrder = 2,
			Image = "",
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(5, 5, 120, 20),
		}),
		BuyButton = if GetFFlagIBGateUGC4ACollectibleAssetsBundles() and v
			then nil
			else Roact.createElement(BuyButton, {
				itemType = itemType,
				itemId = itemId,
				showRobuxIcon = showRobuxIcon,
				forSale = forSale,
				buyText = buyText,
				buyButtonRef = self.buyButtonRef,
				collectibleItemId = collectibleItemId,
				collectibleLowestAvailableResaleProductId = collectibleLowestAvailableResaleProductId,
				collectibleLowestAvailableResaleItemInstanceId = collectibleLowestAvailableResaleItemInstanceId,
				collectibleLowestResalePrice = collectibleLowestResalePrice,
			}),
	})
end

return RoactRodux.UNSTABLE_connect2(function(data, _)
	local assetId = data.detailsInformation.assetId

	local isFavorite = GetIsFavorite(data)

	return {
		visible = data.visible,
		assetInfo = data.assets[assetId] or {},
		assetBundles = data.assetBundles,
		detailsInformation = data.detailsInformation,
		bundleInfo = data.bundles,
		locale = data.locale,
		gamepadEnabled = data.gamepadEnabled,
		isFavorited = isFavorite,
		tryingOn = data.tryingOnInfo.tryingOn,
		resellableInstances = data.collectibleResellableInstances,
		overlay = data.overlay,
	}
end)(DetailsButtons)