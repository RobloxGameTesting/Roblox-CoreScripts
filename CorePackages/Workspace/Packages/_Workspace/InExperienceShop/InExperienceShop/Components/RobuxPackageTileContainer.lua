local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local SessionService = game:GetService("SessionService")

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local SignalsReact = require(parent.SignalsReact)
local PurchasePrompt = require(parent.PurchasePrompt)
local Promise = require(parent.Promise)

local View = Foundation.View

local FIntShopOwnershipFetchMaxAttempts = require(InExperienceShop.Flags.FIntShopOwnershipFetchMaxAttempts)
local FFlagEnableCategoryLoggingInShop = require(InExperienceShop.Flags.FFlagEnableCategoryLoggingInShop)
local FFlagShopUseMockUserOwnsGamePass = require(InExperienceShop.Flags.FFlagShopUseMockUserOwnsGamePass)
local FFlagSkipPaymentSessionForPlainRobux = require(InExperienceShop.Flags.FFlagSkipPaymentSessionForPlainRobux)
local FFlagHideBonusInShopWhenNotClaimable = require(InExperienceShop.Flags.FFlagHideBonusInShopWhenNotClaimable)
local FFlagEnableBonusJwtInShop = require(parent.SharedFlags).FFlagEnableBonusJwtInShop
local FFlagShopRobuxPurchaseCompletionModal = require(InExperienceShop.Flags.FFlagShopRobuxPurchaseCompletionModal)
local FFlagRefetchRobuxWidgetAfterPurchase = require(InExperienceShop.Flags.FFlagRefetchRobuxWidgetAfterPurchase)
local FFlagEnableShopRobuxBuyTelemetry = require(InExperienceShop.Flags.FFlagEnableShopRobuxBuyTelemetry)
local GetBlockRobuxTileClickInShop = require(InExperienceShop.Flags.GetBlockRobuxTileClickInShop)
local userOwnsGamePassHttp = require(InExperienceShop.Api.userOwnsGamePassHttp)
local MockUserOwnsGamePass = require(InExperienceShop.Mocks.MockUserOwnsGamePass)
local RobuxPackageTile = require(InExperienceShop.Components.RobuxPackageTile)
local ShopDebugLogger = require(InExperienceShop.Internal.ShopDebugLogger)
local getInExperienceShopStore = require(InExperienceShop.Stores.getInExperienceShopStore)
local toUnifiedCategoryId = require(InExperienceShop.Analytics.toUnifiedCategoryId)
local getRobuxPackageBonusPresentation = require(InExperienceShop.Utils.getRobuxPackageBonusPresentation)
local promoteBonusRobuxPackageToTopPicks = require(InExperienceShop.Api.promoteBonusRobuxPackageToTopPicks)
local redeemBonusToken = require(InExperienceShop.Api.redeemBonusToken)

local Types = require(InExperienceShop.Types)

local function isPromise(p): boolean -- 2 equivalent calls inferred from this helper
	return typeof(p) == "table" and typeof(p.andThen) == "function"
end

local function RobuxPackageTileContainer(props)
	local pkg = props.pkg
	local ref = React.useRef(nil)
	local signalState = SignalsReact.useSignalState(getInExperienceShopStore)
	local bonusGamePassId = promoteBonusRobuxPackageToTopPicks.getBonusGamePassId(pkg)

	local state
	local setState
	local ref2
	local ref3
	local ref4

	if FFlagEnableBonusJwtInShop then
		state, setState = React.useState(false)
		ref2 = React.useRef(false)
		ref3 = React.useRef(true)
		ref4 = React.useRef(nil)

		React.useEffect(function()
			ref3.current = true
			return function()
				ref3.current = false
				local current = ref4.current
				ref4.current = nil
				if current ~= nil and typeof(current.cancel) == "function" then
					current:cancel()
				end
			end
		end, {})
	end

	local signalState2 = SignalsReact.useSignalState(function(p)
		local ownership = signalState.getOwnership(p)
		if bonusGamePassId == nil then
			return nil
		end
		return ownership[bonusGamePassId]
	end)

	local signalState3 = SignalsReact.useSignalState(function(p)
		local bonusPromotionEligibility = signalState.getBonusPromotionEligibility(p)
		if bonusGamePassId == nil then
			return nil
		end
		return bonusPromotionEligibility[bonusGamePassId]
	end)

	local robuxPackageBonusPresentation = getRobuxPackageBonusPresentation(
		pkg,
		signalState2,
		signalState3
	)

	local mobileProductId = pkg.mobileProductId
	local productId = pkg.productId
	local paymentSessionId = props.paymentSessionId
	local bonusJwt = if FFlagEnableBonusJwtInShop then props.bonusJwt else nil
	local hasBonusItem = robuxPackageBonusPresentation.hasBonusItem
	local flag = paymentSessionId ~= nil and paymentSessionId ~= "" or bonusJwt ~= nil and bonusJwt ~= ""
	local hasBonusItem2 = hasBonusItem and (not FFlagHideBonusInShopWhenNotClaimable or flag)

	React.useEffect(
		function()
			task.defer(function()
				local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
				local addUnifiedEventLogging = AvatarExperienceAnalytics.addUnifiedEventLogging
				local unifiedEventLogEnums = AvatarExperienceAnalytics.UnifiedEventLogEnums

				local marketplaceUnifiedItemType = unifiedEventLogEnums.MarketplaceUnifiedItemType

				local fFlagAXUnifiedEventStrictPayloads = AvatarExperienceAnalytics.Flags.FFlagAXUnifiedEventStrictPayloads
				local hasBonusItem = pkg.bonusItem ~= nil
				local v = {
					universeId = game.GameId,
					itemId = if fFlagAXUnifiedEventStrictPayloads
						then tostring(if productId ~= nil then productId else pkg.id)
						elseif productId ~= nil then productId
						else pkg.id,
					itemType = if hasBonusItem
						then marketplaceUnifiedItemType.ROBUX_WITH_BONUS
						else marketplaceUnifiedItemType.ROBUX,
					categoryId = if fFlagAXUnifiedEventStrictPayloads
						then toUnifiedCategoryId(props.categoryId)
						else props.categoryId,
					categoryType = props.categoryType,
					gridPositionRow = props.gridPositionRow,
					gridPositionColumn = props.gridPositionColumn,
					stableCategoryId = if FFlagEnableCategoryLoggingInShop then props.stableCategoryId else nil,
					categoryGroup = if FFlagEnableCategoryLoggingInShop then props.categoryGroup else nil,
					categoryName = if FFlagEnableCategoryLoggingInShop then props.categoryName else nil,
				}

				addUnifiedEventLogging(ref, v, {
					sessionTagName = SessionService:GetSessionTag("level2a"),
				})
			end)
		end,
		{
			pkg.id,
			productId,
			pkg.bonusItem,
			props.categoryId,
			props.categoryType,
			props.gridPositionRow,
			props.gridPositionColumn,
			if FFlagEnableCategoryLoggingInShop then props.stableCategoryId else nil,
			if FFlagEnableCategoryLoggingInShop then props.categoryGroup else nil,
			if FFlagEnableCategoryLoggingInShop then props.categoryName else nil,
		}
	)

	local onWebViewClosed = React.useCallback(function()
		if bonusGamePassId ~= nil then
			ShopDebugLogger.logLazy(function()
				return "refreshBonusOwnership: polling bonusGamePassId=" .. bonusGamePassId
			end)

			local v
			if FFlagShopUseMockUserOwnsGamePass then
				v = MockUserOwnsGamePass
			else
				v = userOwnsGamePassHttp
			end

			signalState.pollGamePassOwnership(bonusGamePassId, FIntShopOwnershipFetchMaxAttempts, v, true)
		else
			ShopDebugLogger.log("refreshBonusOwnership: skip poll, no bonus game pass")
		end

		if
			FFlagRefetchRobuxWidgetAfterPurchase
			and (bonusGamePassId ~= nil or not FFlagSkipPaymentSessionForPlainRobux)
		then
			signalState.refreshRobuxWidgetsAfterPurchase()
		end
	end, { bonusGamePassId, signalState })

	local onNativePurchaseLaunched = React.useCallback(function()
		if mobileProductId == nil or mobileProductId == "" then
			ShopDebugLogger.log("onNativePurchaseLaunched: skip, no store SKU")
			return
		end

		if
			not FFlagRefetchRobuxWidgetAfterPurchase
			and not FFlagShopRobuxPurchaseCompletionModal
			and bonusGamePassId == nil
		then
			ShopDebugLogger.log("onNativePurchaseLaunched: skip, no bonus game pass")
			return
		end
		ShopDebugLogger.logLazy(function()
			return "onNativePurchaseLaunched: recording bonusGamePassId=" .. tostring(bonusGamePassId)
				.. " storeSku=" .. mobileProductId
		end)
		if FFlagShopRobuxPurchaseCompletionModal then
			signalState.bonusGamePassIdForNativePurchase(bonusGamePassId, mobileProductId, pkg.robuxAmount)
		else
			signalState.bonusGamePassIdForNativePurchase(bonusGamePassId, mobileProductId)
		end
	end, { bonusGamePassId, mobileProductId, pkg.robuxAmount, signalState })

	local onBuyActivated = React.useCallback(
		function()
			local launchRobuxPackagePurchase = PurchasePrompt.launchRobuxPackagePurchase
			if launchRobuxPackagePurchase == nil then
				ShopDebugLogger.log("onBuyActivated: skip, launchRobuxPackagePurchase missing")
				return
			end
			if FFlagEnableBonusJwtInShop and ref2.current then
				return
			end

			if FFlagEnableShopRobuxBuyTelemetry and ref.current ~= nil then
				local sendRobuxBuyClickUnifiedEvent = require(InExperienceShop.Analytics.sendRobuxBuyClickUnifiedEvent)
				sendRobuxBuyClickUnifiedEvent(ref.current, props.shopPageType)
			end

			local paymentSessionId2 = paymentSessionId
			if FFlagSkipPaymentSessionForPlainRobux and not hasBonusItem then
				paymentSessionId2 = ""
			end

			ShopDebugLogger.logLazy(function()
				return "onBuyActivated: launch mobileProductId=" .. tostring(mobileProductId) .. " productId="
					.. tostring(productId) .. " bonusGamePassId=" .. tostring(bonusGamePassId)
			end)

			local v = {
				mobileProductId = mobileProductId or "",
				productId = productId,
				paymentSessionId = paymentSessionId2,
				onWebViewClosed = onWebViewClosed,
			}
			v.onNativePurchaseLaunched = onNativePurchaseLaunched

			if not FFlagEnableBonusJwtInShop then
				launchRobuxPackagePurchase(v)
				return
			end

			local bonusJwt2 = FFlagSkipPaymentSessionForPlainRobux and not hasBonusItem and "" or bonusJwt
			v.bonusJwt = bonusJwt2
			if FFlagRefetchRobuxWidgetAfterPurchase then
				function v.redeemBonusToken(token: string, p: number)
					return redeemBonusToken(token, p):catch(function(err)
						if typeof(err) ~= "table" or err.kind ~= "BadRequest" then
							return Promise.reject(err)
						end
						ShopDebugLogger.log("redeemBonusToken: HTTP 400, refreshing Robux widgets")
						local result = signalState.refreshRobuxWidgetsAfterPurchase()
						local v = if isPromise(result) then result else Promise.resolve() -- inferred equivalent call

						return v:andThen(function()
							return Promise.reject(err)
						end)
					end)
				end
			else
				v.redeemBonusToken = redeemBonusToken
			end
			local current = launchRobuxPackagePurchase(v)
			if not isPromise(current) then -- inferred equivalent call
				return
			end

			ref2.current = true
			ref4.current = current
			setState(true)

			local function settle()
				ref2.current = false
				ref4.current = nil
				if ref3.current then
					setState(false)
				end
			end

			current:catch(function(err)
				ShopDebugLogger.logLazy(function(): string
					local v = if typeof(err) == "table" then tostring(err.message) else tostring(err)
					return "RobuxPackageTile: purchase launch failed err=" .. v
				end)
			end)
				:finally(settle)
		end,
		{
			mobileProductId,
			productId,
			paymentSessionId,
			bonusJwt,
			onWebViewClosed,
			onNativePurchaseLaunched,
			hasBonusItem,
			bonusGamePassId,
			signalState,
			props.shopPageType,
		}
	)

	local bonusItemDetails = pkg.bonusItemDetails
	local onBonusItemActivated = props.onBonusItemActivated
	local onTileActivated = React.useCallback(function()
		if GetBlockRobuxTileClickInShop() then
			return
		end
		if not hasBonusItem2 or bonusItemDetails == nil or onBonusItemActivated == nil then
			return
		end
		local itemType = bonusItemDetails.itemType
		if itemType == nil then
			return
		end
		onBonusItemActivated(bonusItemDetails.id, itemType)
	end, { hasBonusItem2, bonusItemDetails, onBonusItemActivated })

	return React.createElement(View, {
		tag = "fill size-full-0",
		LayoutOrder = props.LayoutOrder,
		ref = ref,
	}, {
		Tile = React.createElement(RobuxPackageTile, {
			robuxAmount = pkg.robuxAmount,
			currencyAmountStr = pkg.currencyAmountStr,
			robuxImage = pkg.robuxImage,
			hasBonusItem = hasBonusItem2,
			bonusItemThumbnail = robuxPackageBonusPresentation.bonusItemThumbnail,
			onTileActivated = onTileActivated,
			onBuyActivated = onBuyActivated,
			isBuyLoading = if FFlagEnableBonusJwtInShop then state else nil,
			isPrimaryRobuxPackage = pkg.isPrimaryRobuxPackage == true,
			mediaHeightScale = props.mediaHeightScale,
		}),
	})
end

return React.memo(RobuxPackageTileContainer)