local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")

local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local Promise = require(parent.Promise)
local SharedFlags = require(parent.SharedFlags)
local Signals = require(parent.Signals)
local PioneerInfo = require(parent.PioneerUtils).PioneerInfo
local createSignal = Signals.createSignal
local InExperienceOffers = require(parent.InExperienceOffers)
local FFlagEnableOffersPrefetch = SharedFlags.FFlagEnableOffersPrefetch
local FFlagOfferNineDotActivityIndicator = SharedFlags.FFlagOfferNineDotActivityIndicator
local FFlagOfferNotifyOnGlobalIcon = SharedFlags.FFlagOfferNotifyOnGlobalIcon
local FFlagHideOfferNotificationsWhenShopEmpty = SharedFlags.FFlagHideOfferNotificationsWhenShopEmpty

local Constants = require(InExperienceShop.Constants)
local Types = require(InExperienceShop.Types)
local hasOfferEligibleCategory = require(InExperienceShop.Utils.hasOfferEligibleCategory)
local Errors = require(InExperienceShop.Api.Errors)
local apiFetchAllShopData = require(InExperienceShop.Api.fetchAllShopData)
local fetchShopWidgetsOnly = require(InExperienceShop.Api.fetchShopWidgetsOnly)
local fetchRobuxWidgetsAfterPurchase = require(InExperienceShop.Api.fetchRobuxWidgetsAfterPurchase)
local mergeRobuxShopData = require(InExperienceShop.Api.mergeRobuxShopData)
local multiGetProductInfo = require(InExperienceShop.Api.multiGetProductInfo)
local streamMultiGetProductInfo = require(InExperienceShop.Api.streamMultiGetProductInfo)
local logCounter = require(InExperienceShop.Internal.logCounter)
local ShopDebugLogger = require(InExperienceShop.Internal.ShopDebugLogger)
local ProductInfoFailedItemsCounter = require(InExperienceShop.Events.ProductInfoFailedItemsCounter)
local userOwnsGamePass = require(InExperienceShop.Api.userOwnsGamePass)
local userOwnsGamePassHttp = require(InExperienceShop.Api.userOwnsGamePassHttp)
local fetchGamePassTrialAvailabilities = require(InExperienceShop.Api.fetchGamePassTrialAvailabilities)
local apiRedeemGamePassTrial = require(InExperienceShop.Api.redeemGamePassTrial)
local getPassOwnership = require(InExperienceShop.Api.getPassOwnership)
local FFlagShopUseMockData = require(InExperienceShop.Flags.FFlagShopUseMockData)
local FFlagShopUseMockUserOwnsGamePass = require(InExperienceShop.Flags.FFlagShopUseMockUserOwnsGamePass)
local FFlagShopUseMockGamePassTrialAvailabilities = require(InExperienceShop.Flags.FFlagShopUseMockGamePassTrialAvailabilities)
local FFlagShopUseMockGamePassTrialRedemption = require(InExperienceShop.Flags.FFlagShopUseMockGamePassTrialRedemption)
local FFlagMockGetGamePassOwnership = require(InExperienceShop.Flags.FFlagMockGetGamePassOwnership)
local FFlagUseGetGamePassOwnershipApi = SharedFlags.FFlagUseGetGamePassOwnershipApi
local FFlagLuaAppEnableGamePassFreeTrials = require(InExperienceShop.Flags.FFlagLuaAppEnableGamePassFreeTrials)
local FFlagEnableFreeTrialTopBarChip = require(InExperienceShop.Flags.FFlagEnableFreeTrialTopBarChip)
local FFlagEnableGamePassTrialUnifiedLogging = require(InExperienceShop.Flags.FFlagEnableGamePassTrialUnifiedLogging)
local FFlagCloseShopOnTrialRedemption = require(InExperienceShop.Flags.FFlagCloseShopOnTrialRedemption)
local FFlagShopUseMockMultiGetProductInfo = require(InExperienceShop.Flags.FFlagShopUseMockMultiGetProductInfo)
local FFlagEnableShopExposureLogging = require(InExperienceShop.Flags.FFlagEnableShopExposureLogging)
local FFlagEnableShopFlagLinkedExposureLogging = require(InExperienceShop.Flags.FFlagEnableShopFlagLinkedExposureLogging)
local FStringExperienceShopFlagLinkedLayer = require(InExperienceShop.Flags.FStringExperienceShopFlagLinkedLayer)
local FStringExperienceShopLayer1 = require(InExperienceShop.Flags.FStringExperienceShopLayer1)
local FStringExperienceShopLayer2 = require(InExperienceShop.Flags.FStringExperienceShopLayer2)
local FFlagRefetchRobuxWidgetAfterPurchase = require(InExperienceShop.Flags.FFlagRefetchRobuxWidgetAfterPurchase)
local FFlagRefetchShopWidgetsAfterPassPurchase = require(InExperienceShop.Flags.FFlagRefetchShopWidgetsAfterPassPurchase)
local FFlagRefetchTrialsAfterGamePassPurchase = require(InExperienceShop.Flags.FFlagRefetchTrialsAfterGamePassPurchase)
local FFlagSkipPaymentSessionForPlainRobux = require(InExperienceShop.Flags.FFlagSkipPaymentSessionForPlainRobux)
local FFlagEnablePartialDisplayInExperienceShop = require(InExperienceShop.Flags.FFlagEnablePartialDisplayInExperienceShop)
local FFlagPromoteRobuxInTopPicks = require(InExperienceShop.Flags.FFlagPromoteRobuxInTopPicks)
local FFlagEnableInExperienceShop = SharedFlags.FFlagEnableInExperienceShop
local FFlagLuaAppEnableNativePurchaseFinishedV2Signals = SharedFlags.FFlagLuaAppEnableNativePurchaseFinishedV2Signals
local FFlagShopRobuxPurchaseCompletionModal = require(InExperienceShop.Flags.FFlagShopRobuxPurchaseCompletionModal)
local FIntShopOwnershipFetchMaxAttempts = require(InExperienceShop.Flags.FIntShopOwnershipFetchMaxAttempts)
local MockFetchAllShopData = require(InExperienceShop.Mocks.MockFetchAllShopData)
local MockMultiGetProductInfo = require(InExperienceShop.Mocks.MockMultiGetProductInfo)
local MockUserOwnsGamePass = require(InExperienceShop.Mocks.MockUserOwnsGamePass)
local MockGamePassTrialAvailabilities = require(InExperienceShop.Mocks.MockGamePassTrialAvailabilities)
local MockGetPassOwnership = require(InExperienceShop.Mocks.MockGetPassOwnership)
local promoteBonusRobuxPackageToTopPicks = require(InExperienceShop.Api.promoteBonusRobuxPackageToTopPicks)
local BonusPromotionEligibility = require(InExperienceShop.Api.BonusPromotionEligibility)
local sortRobuxPackagesByAmountDescending = require(InExperienceShop.Utils.sortRobuxPackagesByAmountDescending)
local findTopPicksSectionIndex = require(InExperienceShop.Utils.findTopPicksSectionIndex)
local moveItemToPositionInShop = require(InExperienceShop.Utils.moveItemToPositionInShop)
local parseGamePassTrialRedeemErrorCode = require(InExperienceShop.Utils.parseGamePassTrialRedeemErrorCode)

local FFlagEnableExperienceShopGlobalIcon = require(InExperienceShop.Flags.FFlagEnableExperienceShopGlobalIcon)

local list = { InExperienceOffers.FeatureKeys.RobloxShop }

local function isValidShopData(p): boolean -- 3 equivalent calls inferred from this helper
	return type(p) == "table" and type(p.categories) == "table" and type(p.sections) == "table"
end

local function isPartialDisplayEnabled() -- 2 equivalent calls inferred from this helper
	if typeof(FFlagEnablePartialDisplayInExperienceShop) == "function" then
		return (FFlagEnablePartialDisplayInExperienceShop())
	end
	return FFlagEnablePartialDisplayInExperienceShop
end

local function createInExperienceShopStore()
	local signal, fn = createSignal({})
	local signal2, fn2 = createSignal({})
	local signal3, fn3 = createSignal(false)
	local signal4, fn4 = createSignal(nil)
	local signal5, fn5 = createSignal(nil)
	local signal6, fn6 = createSignal(false)
	local signal7, fn7 = createSignal(false)
	local signal8, fn8 = createSignal(false)

	local signal9, fn9 = createSignal({})

	local signal10, fn10 = createSignal({ available = {}, active = {}, redeemed = {} })

	local signal11, fn11 = createSignal({})

	local signal12, fn12 = createSignal(Constants.MIN_COLUMNS)

	local signal13, fn13 = createSignal(nil)

	local set = {}

	local debounce = false

	local flag = false
	local text = FFlagEnableGamePassTrialUnifiedLogging and FFlagLuaAppEnableGamePassFreeTrials and "pending"
		or "settled"
	local signal14, fn14 = createSignal(text)

	local flag2 = false

	local v
	local v2
	local v3

	local set2 = {}
	local debounce2 = false

	local function bonusGamePassIdForNativePurchase(kind: string?, kind2: string, p: number?)
		if kind2 == "" then
			ShopDebugLogger.log("bonusGamePassIdForNativePurchase: skip, empty store SKU")
			return
		end
		if FFlagRefetchRobuxWidgetAfterPurchase then
			v = if kind ~= nil and kind ~= "" then kind else nil
		else
			v = kind
		end
		v2 = kind2
		if FFlagShopRobuxPurchaseCompletionModal then
			v3 = if PioneerInfo.isDaveyBazooka() and p ~= nil and p > 0 then p else nil

			fn13(nil)
		end
		ShopDebugLogger.logLazy(function()
			return "bonusGamePassIdForNativePurchase: recorded bonusGamePassId=" .. tostring(v) .. " storeSku=" .. kind2
		end)
	end

	local debounce3 = false
	local flag3 = false
	local debounce4 = false
	local flag4 = false
	local count = 0
	local count2 = 0

	local flag5 = false

	local v4 = {}

	local withoutFeaturedPromotion = {}

	local dict = {}
	local set3 = {}

	local signal15, setShouldOpenToRobuxTab = createSignal(false)

	local signal16, setOpenedFromBuyRobux = createSignal(false)

	local function commitBonusPromotionEligibility(key: string, p) -- 5 equivalent calls inferred from this helper
		dict[key] = p
		fn11(table.clone(dict))
	end

	local function sortRobuxPackagesInSections(list)
		local found = false
		for _, item in list do
			local robuxPackages = item.robuxPackages
			if robuxPackages ~= nil and #robuxPackages > 1 then
				found = true
				break
			end
		end
		if not found then
			return list
		end

		local clone = table.clone(list)
		for i, item in ipairs(list) do
			local robuxPackages = item.robuxPackages
			if robuxPackages == nil or #robuxPackages <= 1 then
				continue
			end
			clone[i] = {
				id = item.id,
				name = item.name,
				items = item.items,
				categoryType = item.categoryType,
				stableCategoryId = item.stableCategoryId,
				categoryGroup = item.categoryGroup,
				paymentSessionId = item.paymentSessionId,
				bonusJwt = item.bonusJwt,
				robuxPackages = sortRobuxPackagesByAmountDescending(robuxPackages),
				featuredRobuxPackage = item.featuredRobuxPackage,
			}
		end
		return clone
	end

	local function reapplyFeaturedPromotion() -- 7 equivalent calls inferred from this helper
		local promoteBonusRobuxPackageToTopPicks2 = promoteBonusRobuxPackageToTopPicks.promoteBonusRobuxPackageToTopPicks(
			withoutFeaturedPromotion,
			dict
		)
		fn2(sortRobuxPackagesInSections(promoteBonusRobuxPackageToTopPicks2))
	end

	local function bumpRedeemedTrialToTopPicks(gamePassId: string) -- 2 equivalent calls inferred from this helper
		local topPicksSectionIndex = findTopPicksSectionIndex(withoutFeaturedPromotion)
		if topPicksSectionIndex ~= nil then
			withoutFeaturedPromotion = moveItemToPositionInShop(
				withoutFeaturedPromotion,
				topPicksSectionIndex,
				gamePassId,
				"GamePass",
				1
			)
		end
		reapplyFeaturedPromotion() -- inferred equivalent call
	end

	local function writeOwnership(key: string, flag: boolean)
		local clone = table.clone(signal9(false))
		clone[key] = flag
		fn9(clone)

		if not flag or not FFlagEnableInExperienceShop then
			return
		end
		local firstBonusRobuxPackage = promoteBonusRobuxPackageToTopPicks.findFirstBonusRobuxPackage(withoutFeaturedPromotion)
		local bonusGamePassId
		if firstBonusRobuxPackage ~= nil then
			bonusGamePassId = promoteBonusRobuxPackageToTopPicks.getBonusGamePassId(firstBonusRobuxPackage)
		end

		if bonusGamePassId == nil or bonusGamePassId ~= key then
			return
		end
		commitBonusPromotionEligibility(key, BonusPromotionEligibility.Ineligible) -- inferred equivalent call
		reapplyFeaturedPromotion() -- inferred equivalent call
	end

	local function fetchOwnedGamePass(p: number)
		if FFlagUseGetGamePassOwnershipApi then
			local localPlayer = Players.LocalPlayer
			if localPlayer == nil then
				return Promise.reject("fetchOwnedGamePass: no LocalPlayer")
			end
			if FFlagMockGetGamePassOwnership then
				return MockGetPassOwnership.getPassOwnership(localPlayer, p)
			end
			return getPassOwnership.getPassOwnership(localPlayer, p):andThen(function(p): boolean
				if p == nil then
					return false
				end
				return p.Owned == true
			end)
		end

		local userOwnsGamePass2
		if FFlagShopUseMockUserOwnsGamePass then
			userOwnsGamePass2 = MockUserOwnsGamePass
		else
			userOwnsGamePass2 = userOwnsGamePass
		end

		return userOwnsGamePass2(p)
	end

	local function currentlyOwnsGamePass(p: string)
		local number = tonumber(p)
		if number == nil then
			return Promise.resolve(false)
		end
		return fetchOwnedGamePass(number)
	end

	local function fetchGamePassOwnership(key: string)
		if set[key] then
			return
		end
		if signal9(false)[key] ~= nil then
			return
		end
		local number = tonumber(key)
		if number == nil then
			return
		end
		set[key] = true
		fetchOwnedGamePass(number)
			:andThen(function(flag: boolean)
				if signal9(false)[key] ~= nil then
					return
				end
				writeOwnership(key, flag)
			end)
			:catch(function(err)
				warn("[Shop] fetchGamePassOwnership failed", key, tostring(err))
			end)
			:finally(function()
				set[key] = nil
			end)
	end

	local hydrateGamePassTrialAvailabilities

	local function retryTrialsIfRequested() -- 1 equivalent call inferred from this helper
		if flag2 and flag3 and not flag and not debounce then
			hydrateGamePassTrialAvailabilities()
		end
	end

	local function reconcileTrials(data)
		local result = signal9(false)
		local clone = table.clone(data.available)
		local clone2 = table.clone(data.active)
		local result2 = signal10(false)
		for k in result2.active do
			if clone[k] then
				clone[k] = nil
				clone2[k] = true
			end
		end
		for k in clone2 do
			if result[k] then
				clone2[k] = nil
			end
		end
		return { available = clone, active = clone2, redeemed = data.redeemed }
	end

	function hydrateGamePassTrialAvailabilities()
		if not FFlagLuaAppEnableGamePassFreeTrials then
			return
		end
		if flag or debounce then
			return
		end
		flag2 = false
		debounce = true

		local fetchGamePassTrialAvailabilities2
		if FFlagShopUseMockGamePassTrialAvailabilities then
			fetchGamePassTrialAvailabilities2 = MockGamePassTrialAvailabilities.fetchGamePassTrialAvailabilities
		else
			fetchGamePassTrialAvailabilities2 = fetchGamePassTrialAvailabilities.fetchGamePassTrialAvailabilities
		end
		fetchGamePassTrialAvailabilities2(game.GameId)
			:andThen(function(p)
				if FFlagRefetchTrialsAfterGamePassPurchase then
					p = reconcileTrials(p)
				end
				fn10(p)
				flag = true
				if FFlagEnableGamePassTrialUnifiedLogging then
					fn14("settled")
				end
			end)
			:catch(function(err)
				local v = if typeof(err) == "table" and err.errorMessage ~= nil then err.errorMessage else err
				warn("[Shop] hydrateGamePassTrialAvailabilities failed", v)
				if FFlagEnableGamePassTrialUnifiedLogging then
					fn14("settled")
				end
			end)
			:finally(function()
				debounce = false
				retryTrialsIfRequested() -- inferred equivalent call
			end)
	end

	local function applyWidgetTrialAvailabilities(data): boolean -- 2 equivalent calls inferred from this helper
		if not FFlagLuaAppEnableGamePassFreeTrials or FFlagShopUseMockGamePassTrialAvailabilities then
			return false
		end
		local gamePassTrialAvailabilities = data.gamePassTrialAvailabilities
		if gamePassTrialAvailabilities == nil or flag or debounce then
			return false
		end
		fn10(gamePassTrialAvailabilities)
		flag = true
		if FFlagEnableGamePassTrialUnifiedLogging then
			fn14("settled")
		end
		return true
	end

	local signal17, fn15 = createSignal({})
	local signal18, fn16 = createSignal(nil)
	local signal19, fn17 = createSignal(nil)
	local signal20, fn18 = createSignal(0)
	local function recordRedeemedTrialThumbnail(gamePassId: string, image: string?) -- 2 equivalent calls inferred from this helper
		fn16({
			image = if image ~= nil then image else "",
			gamePassId = gamePassId,
		})
	end
	local function noteTrialRedeemSucceeded() -- 2 equivalent calls inferred from this helper
		fn18(signal20(false) + 1)
	end

	local signal21, fn19 = createSignal(nil)

	local function sendTrialEvent(action: number, elementName: string, itemId: string, purchaseContext, metadata)
		local sendGamePassTrialUnifiedEvent = require(InExperienceShop.Analytics.sendGamePassTrialUnifiedEvent)
		sendGamePassTrialUnifiedEvent.send({
			action = action,
			elementName = elementName,
			itemId = itemId,
			shopPageType = purchaseContext.shopPageType,
			universeId = purchaseContext.universeId,
			trialStatus = purchaseContext.trialStatus,
			metadata = metadata,
		})
	end

	local function setGamePassTrialRedemptionInFlight(gamePassId: string, gamePassTrialRedemptionInFlight: boolean) -- 2 equivalent calls inferred from this helper
		local clone = table.clone(signal17(false))
		if gamePassTrialRedemptionInFlight then
			clone[gamePassId] = true
		else
			clone[gamePassId] = nil
		end
		fn15(clone)
	end

	local function signalGamePassFreeTrialRedeemed(p: number) -- 2 equivalent calls inferred from this helper
		local localPlayer = Players.LocalPlayer
		if localPlayer == nil then
			return
		end
		local MarketplaceService2 = MarketplaceService
		local success, result = pcall(function()
			MarketplaceService2:SignalGamePassFreeTrialRedeemed(localPlayer, p)
		end)
		if not success then
			warn("[Shop] SignalGamePassFreeTrialRedeemed failed", p, result)
		end
	end

	local function markGamePassTrialActive(gamePassId: string)
		local result = signal10(false)
		local clone = table.clone(result.available)
		local clone2 = table.clone(result.active)
		local clone3 = table.clone(result.redeemed or {})
		clone[gamePassId] = nil
		clone3[gamePassId] = nil
		clone2[gamePassId] = true
		fn10({
			available = clone,
			active = clone2,
			redeemed = clone3,
		})
	end

	local function getTrialRedemptionFailureReason(p) -- 1 equivalent call inferred from this helper
		local gamePassTrialRedeemErrorCode = parseGamePassTrialRedeemErrorCode(p)
		if gamePassTrialRedeemErrorCode ~= nil then
			return gamePassTrialRedeemErrorCode
		end
		if typeof(p) == "table" then
			local errorMessage = p.errorMessage
			if type(errorMessage) == "string" then
				return errorMessage
			end
			local responseCode = p.responseCode
			if responseCode ~= nil then
				return tostring(responseCode)
			end
		end
		return tostring(p)
	end

	local function redeemGamePassTrial(gamePassId: string, purchaseContext, image: string?)
		if signal17(false)[gamePassId] then
			return
		end

		local purchaseContext2 = if typeof(purchaseContext) == "table" then purchaseContext else {}
		if FFlagShopUseMockGamePassTrialRedemption then
			if FFlagEnableGamePassTrialUnifiedLogging then
				local sendGamePassTrialUnifiedEvent = require(InExperienceShop.Analytics.sendGamePassTrialUnifiedEvent)
				sendTrialEvent(
					sendGamePassTrialUnifiedEvent.clickAction,
					sendGamePassTrialUnifiedEvent.trialElement,
					gamePassId,
					purchaseContext2
				)
				sendTrialEvent(
					sendGamePassTrialUnifiedEvent.successAction,
					sendGamePassTrialUnifiedEvent.trialElement,
					gamePassId,
					purchaseContext2,
					{ latencyMs = 0 }
				)
			end

			markGamePassTrialActive(gamePassId)
			if FFlagEnableFreeTrialTopBarChip then
				recordRedeemedTrialThumbnail(gamePassId, image) -- inferred equivalent call
			end
			if FFlagCloseShopOnTrialRedemption then
				noteTrialRedeemSucceeded() -- inferred equivalent call
			end
			bumpRedeemedTrialToTopPicks(gamePassId) -- inferred equivalent call
			local number = tonumber(gamePassId)
			if number ~= nil then
				signalGamePassFreeTrialRedeemed(number) -- inferred equivalent call
			end
			return
		end

		local number = tonumber(gamePassId)
		if number == nil then
			warn("[Shop] redeemGamePassTrial skipped, gamePassId is not numeric", gamePassId)
			return
		end

		local flag6 = false
		local lastTime = 0
		if FFlagEnableGamePassTrialUnifiedLogging then
			local sendGamePassTrialUnifiedEvent = require(InExperienceShop.Analytics.sendGamePassTrialUnifiedEvent)
			flag6 = true
			lastTime = os.clock()
			sendTrialEvent(
				sendGamePassTrialUnifiedEvent.clickAction,
				sendGamePassTrialUnifiedEvent.trialElement,
				gamePassId,
				purchaseContext2
			)
		end
		setGamePassTrialRedemptionInFlight(gamePassId, true) -- inferred equivalent call

		local flag7 = false

		apiRedeemGamePassTrial.redeemGamePassTrial(number)
			:andThen(function()
				flag7 = true
				if flag6 then
					local sendGamePassTrialUnifiedEvent = require(InExperienceShop.Analytics.sendGamePassTrialUnifiedEvent)
					local latencyMs = math.floor((os.clock() - lastTime) * 1000)
					sendTrialEvent(
						sendGamePassTrialUnifiedEvent.successAction,
						sendGamePassTrialUnifiedEvent.trialElement,
						gamePassId,
						purchaseContext2,
						{ latencyMs = latencyMs }
					)
				end
				if FFlagEnableFreeTrialTopBarChip then
					recordRedeemedTrialThumbnail(gamePassId, image) -- inferred equivalent call
				end
				if FFlagCloseShopOnTrialRedemption then
					noteTrialRedeemSucceeded() -- inferred equivalent call
				end
				bumpRedeemedTrialToTopPicks(gamePassId) -- inferred equivalent call
				signalGamePassFreeTrialRedeemed(number) -- inferred equivalent call

				return fetchGamePassTrialAvailabilities.fetchGamePassTrialAvailabilities(game.GameId)
			end)
			:andThen(function(p)
				fn10(p)
				flag = true

				if p.available[gamePassId] then
					markGamePassTrialActive(gamePassId)
				end
			end)
			:catch(function(err)
				warn("[Shop] redeemGamePassTrial failed", gamePassId, tostring(err))
				if flag7 then
					markGamePassTrialActive(gamePassId)
				elseif flag6 then
					local sendGamePassTrialUnifiedEvent = require(InExperienceShop.Analytics.sendGamePassTrialUnifiedEvent)
					local latencyMs = math.floor((os.clock() - lastTime) * 1000)
					sendTrialEvent(
						sendGamePassTrialUnifiedEvent.failureAction,
						sendGamePassTrialUnifiedEvent.trialElement,
						gamePassId,
						purchaseContext2,
						{
							latencyMs = latencyMs,
							failureReason = getTrialRedemptionFailureReason(err), -- inferred equivalent call
						}
					)
				end
				if FFlagLuaAppEnableGamePassFreeTrials and not flag7 then
					fn19({
						gamePassId = gamePassId,
						errorCode = parseGamePassTrialRedeemErrorCode(err),
						purchaseContext = purchaseContext,
					})
				end
				if FFlagRefetchTrialsAfterGamePassPurchase and not flag7 then
					flag = false
					hydrateGamePassTrialAvailabilities()
				end
			end)
			:finally(function()
				setGamePassTrialRedemptionInFlight(gamePassId, false) -- inferred equivalent call
			end)
	end

	local function fetchBonusGamePassOwnershipForPromotionId(key: string)
		if FFlagRefetchRobuxWidgetAfterPurchase and set2[key] then
			ShopDebugLogger.logLazy(function()
				return "fetchBonusGamePassOwnershipForPromotion: skip, poll in flight itemId=" .. key
			end)
			return
		end
		if set3[key] then
			return
		end

		commitBonusPromotionEligibility(key, BonusPromotionEligibility.Unknown) -- inferred equivalent call
		reapplyFeaturedPromotion() -- inferred equivalent call

		local number = tonumber(key)
		if number == nil then
			commitBonusPromotionEligibility(key, BonusPromotionEligibility.Ineligible) -- inferred equivalent call
			reapplyFeaturedPromotion() -- inferred equivalent call
			return
		end

		set3[key] = true
		fetchOwnedGamePass(number)
			:andThen(function(flag: boolean)
				commitBonusPromotionEligibility( -- inferred equivalent call
					key,
					if flag then BonusPromotionEligibility.Ineligible else BonusPromotionEligibility.Eligible
				)

				if signal9(false)[key] == nil then
					writeOwnership(key, flag)
				end
				reapplyFeaturedPromotion() -- inferred equivalent call
			end)
			:catch(function(err)
				warn("[Shop] fetchBonusGamePassOwnershipForPromotion failed", key, tostring(err))
				commitBonusPromotionEligibility(key, BonusPromotionEligibility.Ineligible) -- inferred equivalent call
				reapplyFeaturedPromotion() -- inferred equivalent call
			end)
			:finally(function()
				set3[key] = nil
			end)
	end

	local function fetchBonusGamePassOwnershipForPromotion(withoutFeaturedPromotion)
		if not FFlagEnableInExperienceShop then
			return
		end
		local firstBonusRobuxPackage = promoteBonusRobuxPackageToTopPicks.findFirstBonusRobuxPackage(withoutFeaturedPromotion)
		local bonusGamePassId
		if firstBonusRobuxPackage ~= nil then
			bonusGamePassId = promoteBonusRobuxPackageToTopPicks.getBonusGamePassId(firstBonusRobuxPackage)
		end

		local v = if bonusGamePassId ~= nil then { bonusGamePassId } else {}
		for _, v5 in v do
			fetchBonusGamePassOwnershipForPromotionId(v5)
		end
	end

	local function applySections(p) -- 6 equivalent calls inferred from this helper
		withoutFeaturedPromotion = promoteBonusRobuxPackageToTopPicks.withoutFeaturedPromotion(p)
		reapplyFeaturedPromotion() -- inferred equivalent call
		fetchBonusGamePassOwnershipForPromotion(withoutFeaturedPromotion)
	end

	local function commitShopMetadata(data) -- 2 equivalent calls inferred from this helper
		fn8(data.notificationFreeTrialTopBarChip == true)
		if FFlagEnableExperienceShopGlobalIcon then
			local metadata = data.metadata
			fn5(metadata)
			local inExperienceGlobalIconEnabled
			if metadata ~= nil then
				inExperienceGlobalIconEnabled = metadata.inExperienceGlobalIconEnabled
			end

			local isTrue = inExperienceGlobalIconEnabled == "true"
			fn6(isTrue)
			fn7(metadata ~= nil and metadata.newOffers == true)
		end
	end

	local function publishShopHasItems(data) -- 2 equivalent calls inferred from this helper
		if FFlagHideOfferNotificationsWhenShopEmpty then
			InExperienceOffers.getOffersStore(false).setShopHasItems(hasOfferEligibleCategory(data.categories))
		end
	end

	local function buildProductInfoRequestsForHydration(currentWithoutFeaturedPromotion, p)
		local refreshShopItems = require(InExperienceShop.Api.refreshShopItems)
		local hydrateRobuxBonusItems = require(InExperienceShop.Api.hydrateRobuxBonusItems)
		local requestsFromSections = refreshShopItems.buildRequestsFromSections(currentWithoutFeaturedPromotion)
		if FFlagEnableInExperienceShop then
			hydrateRobuxBonusItems.appendBonusItemRequests(requestsFromSections, currentWithoutFeaturedPromotion)
		end
		refreshShopItems.appendFailedItemRequests(requestsFromSections, p)
		return requestsFromSections
	end

	local function applyStreamingProductInfoResult(player, p, items)
		local refreshShopItems = require(InExperienceShop.Api.refreshShopItems)
		local hydrateRobuxBonusItems = require(InExperienceShop.Api.hydrateRobuxBonusItems)
		local shopItemMapping = require(InExperienceShop.Api.shopItemMapping)
		local makeRequestKey = shopItemMapping.makeRequestKey

		local requestKey = makeRequestKey(p.request.id, p.request.infoType)
		local list = {}
		local result = {}
		for _, item in items do
			if makeRequestKey(item.id, item.infoType) == requestKey then
				table.insert(list, item)
			else
				table.insert(result, item)
			end
		end

		local mergedProductInfo = refreshShopItems.mergeProductInfoIntoSections(player, { p })

		local v
		if FFlagEnableInExperienceShop then
			v = hydrateRobuxBonusItems.mergeBonusItemDetailsIntoSections(mergedProductInfo, { p })
		else
			v = mergedProductInfo
		end

		local v5, v6 = refreshShopItems.insertRecoveredItemsIntoSections(v, { p }, list)

		for _, v7 in v6 do
			table.insert(result, v7)
		end

		return v5, result
	end

	local function routeStreamMultiGetProductInfo(list, onResult)
		if FFlagShopUseMockData and FFlagShopUseMockMultiGetProductInfo then
			return MockMultiGetProductInfo.streamMultiGetProductInfo(list, { onResult = onResult }, 0)
		end
		return streamMultiGetProductInfo(list, { onResult = onResult })
	end

	local function streamProductInfoIntoSections(player, list, direction, callback)
		if #list == 0 then
			if callback then
				callback(direction)
			end
			return
		end

		flag5 = true
		local currentPlayer = player
		local currentDirection = direction
		local v
		local flag = false
		local thisCount = count2

		local function flushPendingSections() -- 2 equivalent calls inferred from this helper
			flag = false
			if v ~= nil and thisCount == count2 then
				applySections(v) -- inferred equivalent call
			end
			v = nil
		end

		local function scheduleFlush(p) -- 1 equivalent call inferred from this helper
			v = p
			if flag then
				return
			end
			flag = true
			task.delay(0.05, flushPendingSections)
		end

		routeStreamMultiGetProductInfo(list, function(p)
			currentPlayer, currentDirection = applyStreamingProductInfoResult(currentPlayer, p, currentDirection)
			scheduleFlush(currentPlayer) -- inferred equivalent call
		end)
			:andThen(function(_)
				flushPendingSections() -- inferred equivalent call
				if thisCount ~= count2 then
					flag5 = false
					if callback then
						callback(v4)
					end
					return
				end
				applySections(currentPlayer) -- inferred equivalent call
				v4 = currentDirection
				if #currentDirection > 0 then
					logCounter(ProductInfoFailedItemsCounter, #currentDirection)
				end
				flag5 = false
				if callback then
					callback(currentDirection)
				end
			end)
			:catch(function(err)
				warn("[Shop] streamProductInfoIntoSections failed", tostring(err))
				flushPendingSections() -- inferred equivalent call
				flag5 = false
				if callback then
					callback(currentDirection)
				end
			end)
	end

	local function finishWidgetFetch(p: number) -- 2 equivalent calls inferred from this helper
		flag3 = p == count
		flag4 = not flag3
	end

	local function isFailedItemOnScreen(failedItems): boolean
		if failedItems == nil or #failedItems == 0 then
			return false
		end
		local set = {}
		for _, v in withoutFeaturedPromotion do
			for _, item in v.items do
				set[`{item.itemType}:{item.id}`] = true
			end
		end
		for _, failedItem in failedItems do
			if set[`{failedItem.itemType}:{failedItem.id}`] then
				return true
			end
		end
		return false
	end

	local function runShopFetch(callback, callback2, p: string)
		if flag3 or debounce3 then
			return
		end
		debounce3 = true
		local v = flag4
		local v5 = count
		if not v then
			fn3(true)
			fn4(nil)
		end

		local v6 = if FFlagShopUseMockData then callback2() else callback()

		v6:andThen(function(data)
			if not isValidShopData(data) then -- inferred equivalent call
				return Errors.rejectSchema(
					string.format("createInExperienceShopStore: %s payload missing categories/sections", p),
					data
				)
			end

			if v and isFailedItemOnScreen(data.failedItems) then
				warn("[Shop] stale widget refetch missing on-screen items", #data.failedItems)
				debounce3 = false
				return
			end
			count2 += 1
			fn(data.categories)
			applySections(data.sections) -- inferred equivalent call
			commitShopMetadata(data) -- inferred equivalent call
			publishShopHasItems(data) -- inferred equivalent call
			v4 = data.failedItems or {}
			fn3(false)
			debounce3 = false
			finishWidgetFetch(v5) -- inferred equivalent call
			if not applyWidgetTrialAvailabilities(data) then -- inferred equivalent call
				hydrateGamePassTrialAvailabilities()
			end

			if not FFlagEnableOffersPrefetch then
				InExperienceOffers.getOffersStore(false).fetchOffers(list)
			end
		end)
			:catch(function(err)
				if v then
					warn("[Shop] stale widget refetch failed", tostring(err))
					debounce3 = false
					return
				end
				fn4(err)
				fn({})
				fn2({})

				v4 = {}
				fn3(false)
				debounce3 = false
			end)
	end

	local function runPartialDisplayShopFetch(fetchShopWidgetsOnly, fetchShopWidgetsOnly2, p: string)
		if flag3 or debounce3 then
			return
		end
		debounce3 = true
		local v = count
		fn3(true)
		fn4(nil)

		local shopWidgetsOnly = if FFlagShopUseMockData then fetchShopWidgetsOnly2() else fetchShopWidgetsOnly()

		shopWidgetsOnly:andThen(function(data)
			if not isValidShopData(data) then -- inferred equivalent call
				return Errors.rejectSchema(
					string.format("createInExperienceShopStore: %s payload missing categories/sections", p),
					data
				)
			end

			fn(data.categories)
			applySections(data.sections) -- inferred equivalent call
			commitShopMetadata(data) -- inferred equivalent call
			publishShopHasItems(data) -- inferred equivalent call
			v4 = data.failedItems or {}
			fn3(false)
			debounce3 = false
			finishWidgetFetch(v) -- inferred equivalent call
			if not applyWidgetTrialAvailabilities(data) then -- inferred equivalent call
				hydrateGamePassTrialAvailabilities()
			end

			if not FFlagEnableOffersPrefetch then
				InExperienceOffers.getOffersStore(false).fetchOffers(list)
			end

			local currentWithoutFeaturedPromotion = withoutFeaturedPromotion
			local productInfoRequestsForHydration = buildProductInfoRequestsForHydration(
				currentWithoutFeaturedPromotion,
				v4
			)
			streamProductInfoIntoSections(currentWithoutFeaturedPromotion, productInfoRequestsForHydration, v4, nil)
		end)
			:catch(function(err)
				fn4(err)
				fn({})
				fn2({})
				v4 = {}
				fn3(false)
				debounce3 = false
			end)
	end

	local function fetchAllShopData() -- 1 equivalent call inferred from this helper
		if flag4 then
			return
		elseif isPartialDisplayEnabled() then -- inferred equivalent call
			runPartialDisplayShopFetch(
				fetchShopWidgetsOnly,
				MockFetchAllShopData.fetchShopWidgetsOnly,
				"fetchAllShopData"
			)
		else
			runShopFetch(apiFetchAllShopData, MockFetchAllShopData.fetchAllShopData, "fetchAllShopData")
		end
	end

	local function prefetchWidgetsOnly()
		if flag4 then
			return
		end
		runShopFetch(fetchShopWidgetsOnly, MockFetchAllShopData.fetchShopWidgetsOnly, "prefetchWidgetsOnly")
	end

	local function refreshShopItemInfo()
		if not flag3 or debounce4 or flag5 then
			return
		end

		local refreshShopItems = require(InExperienceShop.Api.refreshShopItems)
		local hydrateRobuxBonusItems = require(InExperienceShop.Api.hydrateRobuxBonusItems)

		local v = if #withoutFeaturedPromotion > 0 then withoutFeaturedPromotion else signal2(false)
		local requestsFromSections = refreshShopItems.buildRequestsFromSections(v)
		if FFlagEnableInExperienceShop then
			hydrateRobuxBonusItems.appendBonusItemRequests(requestsFromSections, v)
		end
		local v5 = v4
		refreshShopItems.appendFailedItemRequests(requestsFromSections, v5)
		if #requestsFromSections == 0 then
			return
		end
		debounce4 = true

		if isPartialDisplayEnabled() then -- inferred equivalent call
			streamProductInfoIntoSections(v, requestsFromSections, v5, function()
				debounce4 = false
			end)
			return
		end

		local v6
		if FFlagShopUseMockData and FFlagShopUseMockMultiGetProductInfo then
			v6 = MockMultiGetProductInfo.multiGetProductInfo(requestsFromSections, 0)
		else
			v6 = multiGetProductInfo(requestsFromSections)
		end

		local thisCount = count2

		v6:andThen(function(p)
			if thisCount ~= count2 then
				debounce4 = false
				return
			end
			local mergedProductInfo = refreshShopItems.mergeProductInfoIntoSections(v, p)

			local v7
			if FFlagEnableInExperienceShop then
				v7 = hydrateRobuxBonusItems.mergeBonusItemDetailsIntoSections(mergedProductInfo, p)
			else
				v7 = mergedProductInfo
			end

			local v8, v9 = refreshShopItems.insertRecoveredItemsIntoSections(v7, p, v5)
			v4 = v9
			applySections(v8) -- inferred equivalent call
			debounce4 = false
		end)
			:catch(function(err)
				warn("[Shop] refreshShopItemInfo failed", tostring(err))
				debounce4 = false
			end)
	end

	local function onShopOpened()
		if FFlagOfferNineDotActivityIndicator or FFlagOfferNotifyOnGlobalIcon then
			InExperienceOffers.getOffersStore(false).markInExperienceShopOpened()
		end

		if FFlagEnableShopExposureLogging then
			local ixpServiceWrapper = require(parent.IxpServiceWrapper).IXPServiceWrapper
			for _, v in { FStringExperienceShopLayer1, FStringExperienceShopLayer2 } do
				if v ~= "" then
					ixpServiceWrapper:LogUserLayerExposure(v)
				end
			end
		end
		if FFlagEnableShopFlagLinkedExposureLogging and FStringExperienceShopFlagLinkedLayer ~= "" then
			local ixpServiceWrapper = require(parent.IxpServiceWrapper).IXPServiceWrapper
			ixpServiceWrapper:LogFlagLinkedUserLayerExposure(FStringExperienceShopFlagLinkedLayer)
		end

		if FFlagLuaAppEnableGamePassFreeTrials and not flag then
			if flag3 and not debounce then
				hydrateGamePassTrialAvailabilities()
			else
				flag2 = true
			end
		end
		if flag4 then
			runShopFetch(apiFetchAllShopData, MockFetchAllShopData.fetchAllShopData, "fetchAllShopData")
		else
			fetchAllShopData() -- inferred equivalent call
		end

		refreshShopItemInfo()
	end

	local function refreshRobuxWidgetsAfterPurchase()
		if not FFlagRefetchRobuxWidgetAfterPurchase then
			return Promise.resolve()
		end
		if not flag3 and not flag4 then
			return Promise.resolve()
		end
		if debounce2 then
			return Promise.resolve()
		end
		debounce2 = true
		ShopDebugLogger.log("refreshRobuxWidgetsAfterPurchase: start")

		local robuxWidgetsAfterPurchase
		if FFlagShopUseMockData then
			robuxWidgetsAfterPurchase = MockFetchAllShopData.fetchRobuxWidgetsAfterPurchase(0)
		else
			robuxWidgetsAfterPurchase = fetchRobuxWidgetsAfterPurchase.fetchRobuxWidgetsAfterPurchase()
		end

		return robuxWidgetsAfterPurchase:andThen(function(p)
			if not isValidShopData(p) then -- inferred equivalent call
				ShopDebugLogger.log("refreshRobuxWidgetsAfterPurchase: skip, invalid payload")
				return
			end

			local v, v5 = mergeRobuxShopData(signal(false), withoutFeaturedPromotion, p)
			fn(v)
			applySections(v5) -- inferred equivalent call
		end)
			:catch(function(err)
				ShopDebugLogger.logLazy(function()
					return "refreshRobuxWidgetsAfterPurchase: failed err=" .. tostring(err)
				end)
			end)
			:finally(function()
				debounce2 = false
			end)
	end

	local function markWidgetDataStale() -- 1 equivalent call inferred from this helper
		count += 1
		if flag3 then
			flag3 = false
			flag4 = true
		end
	end

	local function pollOwnershipUntilTrue(
		predicate,
		p: number,
		FIntShopOwnershipFetchMaxAttempts: number,
		pollInitialDelaySeconds: number
	)
		return predicate(p)
			:andThen(function(flag: boolean)
				if flag then
					return true
				end
				if FIntShopOwnershipFetchMaxAttempts <= 1 then
					return false
				end
				return Promise.delay(pollInitialDelaySeconds):andThen(function()
					return pollOwnershipUntilTrue(
						predicate,
						p,
						FIntShopOwnershipFetchMaxAttempts - 1,
						pollInitialDelaySeconds * Constants.POLL_BACKOFF_MULTIPLIER
					)
				end)
			end)
			:catch(function(err)
				if FIntShopOwnershipFetchMaxAttempts <= 1 then
					warn("[Shop] pollOwnershipUntilTrue exhausted with engine error", p, tostring(err))
					return nil
				end
				return Promise.delay(pollInitialDelaySeconds):andThen(function()
					return pollOwnershipUntilTrue(
						predicate,
						p,
						FIntShopOwnershipFetchMaxAttempts - 1,
						pollInitialDelaySeconds * Constants.POLL_BACKOFF_MULTIPLIER
					)
				end)
			end)
	end

	local function pollGamePassOwnershipAfterPurchase(
		key: string,
		FIntShopOwnershipFetchMaxAttempts: number,
		callback,
		flag6: boolean?,
		callback2
	)
		if set2[key] then
			ShopDebugLogger.logLazy(function()
				return "pollGamePassOwnership: already in flight itemId=" .. key
			end)
			return
		end
		local number = tonumber(key)
		if number == nil then
			ShopDebugLogger.logLazy(function()
				return "pollGamePassOwnership: skip invalid itemId=" .. key
			end)
			return
		end

		set2[key] = true
		ShopDebugLogger.logLazy(function()
			return "pollGamePassOwnership: start itemId=" .. key .. " maxAttempts="
				.. tostring(FIntShopOwnershipFetchMaxAttempts) .. " signalOnSuccess=" .. tostring(flag6 == true)
		end)

		local function startPoll()
			pollOwnershipUntilTrue(
				callback,
				number,
				FIntShopOwnershipFetchMaxAttempts,
				Constants.POLL_INITIAL_DELAY_SECONDS
			)
				:andThen(function(flag7: boolean?)
					ShopDebugLogger.logLazy(function()
						return "pollGamePassOwnership: result itemId=" .. key .. " owned=" .. tostring(flag7)
					end)
					if flag7 ~= true then
						return
					end
					writeOwnership(key, flag7)
					if FFlagRefetchTrialsAfterGamePassPurchase then
						fn10(reconcileTrials(signal10(false)))
						flag = false
						hydrateGamePassTrialAvailabilities()
					end
					if FFlagRefetchShopWidgetsAfterPassPurchase then
						markWidgetDataStale() -- inferred equivalent call
					end
					if callback2 ~= nil then
						callback2(key)
					end

					if flag6 then
						local localPlayer = Players.LocalPlayer
						if localPlayer ~= nil then
							ShopDebugLogger.logLazy(function()
								return "pollGamePassOwnership: SignalPromptGamePassPurchaseFinished itemId=" .. key
							end)
							MarketplaceService:SignalPromptGamePassPurchaseFinished(localPlayer, number, true)
						end
					end
				end)
				:finally(function()
					set2[key] = nil
				end)
		end

		Promise.delay(Constants.POLL_INITIAL_DELAY_SECONDS):andThen(startPoll)
	end

	MarketplaceService.PromptGamePassPurchaseFinished:Connect(
		function(player, gamePassId: number, wasPurchased: boolean)
			if not wasPurchased then
				return
			end
			local localPlayer = Players.LocalPlayer
			if localPlayer == nil or player.UserId ~= localPlayer.UserId then
				return
			end
			local fn

			if FFlagEnableFreeTrialTopBarChip then
				fn = function(gamePassId: string)
					fn17({ gamePassId = gamePassId })
				end
			end
			pollGamePassOwnershipAfterPurchase(
				tostring(gamePassId),
				FIntShopOwnershipFetchMaxAttempts,
				fetchOwnedGamePass,
				nil,
				fn
			)
		end
	)

	if FFlagEnableInExperienceShop then
		local function pollBonusOwnershipAfterNativeRobuxPurchase(flag: boolean, p, player)
			if player ~= nil then
				local localPlayer = Players.LocalPlayer
				if localPlayer == nil or player.UserId ~= localPlayer.UserId then
					ShopDebugLogger.log("NativePurchaseFinished: ignored, not local player")
					return
				end
			end
			local v5 = v
			local v6 = v2
			local v7 = v3
			if
				v6 == nil
				or not FFlagRefetchRobuxWidgetAfterPurchase
					and v5 == nil
					and (not FFlagShopRobuxPurchaseCompletionModal or v7 == nil)
			then
				ShopDebugLogger.log("NativePurchaseFinished: skip, no pending shop Robux purchase")
				return
			end
			if tostring(p) ~= v6 then
				ShopDebugLogger.logLazy(function()
					return "NativePurchaseFinished: skip, sku mismatch productId=" .. tostring(p)
						.. " pendingStoreSku=" .. v6
				end)
				return
			end
			v = nil
			v2 = nil
			v3 = nil
			if not flag then
				ShopDebugLogger.logLazy(function()
					return "NativePurchaseFinished: skip, not purchased bonusGamePassId=" .. tostring(v5)
				end)
				return
			end
			if FFlagShopRobuxPurchaseCompletionModal and v7 ~= nil then
				fn13(v7)
			end
			if v5 ~= nil then
				ShopDebugLogger.logLazy(function()
					return "NativePurchaseFinished: polling bonusGamePassId=" .. v5
				end)

				local v8
				if FFlagShopUseMockUserOwnsGamePass then
					v8 = MockUserOwnsGamePass
				else
					v8 = userOwnsGamePassHttp
				end

				pollGamePassOwnershipAfterPurchase(
					v5,
					FIntShopOwnershipFetchMaxAttempts,
					v8,
					true
				)
			end

			if FFlagRefetchRobuxWidgetAfterPurchase and (v5 ~= nil or not FFlagSkipPaymentSessionForPlainRobux) then
				refreshRobuxWidgetsAfterPurchase()
			end
		end

		local function onNativePurchaseFinished(player, p, flag: boolean, p2: string?)
			ShopDebugLogger.logLazy(function()
				return "NativePurchaseFinished: productId=" .. tostring(p) .. " wasPurchased=" .. tostring(flag)
					.. " checkoutSessionId=" .. tostring(p2)
			end)
			pollBonusOwnershipAfterNativeRobuxPurchase(flag, p, player)
		end

		local function onNativePurchaseFinishedWithLocalPlayer(player, flag: boolean, p: string?)
			ShopDebugLogger.logLazy(function()
				return "NativePurchaseFinishedWithLocalPlayer: productId=" .. tostring(player) .. " wasPurchased="
					.. tostring(flag) .. " checkoutSessionId=" .. tostring(p)
			end)
			pollBonusOwnershipAfterNativeRobuxPurchase(flag, player, nil)
		end

		local function connectIfAvailable(value, callback) -- 4 equivalent calls inferred from this helper
			if typeof(value) == "RBXScriptSignal" or type(value) == "table" and value.Connect ~= nil then
				value:Connect(callback)
			end
		end

		local nativePurchaseWithLocalPlayer = game:GetEngineFeature("NativePurchaseWithLocalPlayer")
		ShopDebugLogger.logLazy(function()
			return "NativePurchaseFinished: connecting v2="
				.. tostring(FFlagLuaAppEnableNativePurchaseFinishedV2Signals) .. " localPlayerFeature="
				.. tostring(nativePurchaseWithLocalPlayer)
		end)
		connectIfAvailable(MarketplaceService.NativePurchaseFinished, onNativePurchaseFinished) -- inferred equivalent call
		if FFlagLuaAppEnableNativePurchaseFinishedV2Signals then
			connectIfAvailable(MarketplaceService.NativePurchaseFinishedV2, onNativePurchaseFinished) -- inferred equivalent call
		end
		if nativePurchaseWithLocalPlayer then
			connectIfAvailable( -- inferred equivalent call
				MarketplaceService.NativePurchaseFinishedWithLocalPlayer,
				onNativePurchaseFinishedWithLocalPlayer
			)

			if FFlagLuaAppEnableNativePurchaseFinishedV2Signals then
				connectIfAvailable( -- inferred equivalent call
					MarketplaceService.NativePurchaseFinishedWithLocalPlayerV2,
					onNativePurchaseFinishedWithLocalPlayer
				)
			end
		end
	end

	local function setItemsPerRow(itemsPerRow: number)
		fn12(itemsPerRow)
	end

	local function dismissRobuxPurchaseSuccess()
		fn13(nil)
	end

	local function dismissTrialRedemptionError()
		fn19(nil)
	end

	return {
		getCategories = signal,
		getSections = signal2,
		getLoading = signal3,
		getError = signal4,
		getOwnership = signal9,
		getTrialAvailabilities = signal10,
		getTrialAvailabilityPhase = signal14,
		getTrialRedemptionInFlight = signal17,
		getTrialRedeemSuccessCount = signal20,
		getTrialRedemptionError = signal21,
		getTrialRedeemThumbnail = signal18,
		dismissTrialRedemptionError = dismissTrialRedemptionError,
		getBonusPromotionEligibility = signal11,
		getItemsPerRow = signal12,
		getMetadata = signal5,
		getGlobalIconBackendEnabled = signal6,
		getGlobalIconHasNewOffers = signal7,
		getNotificationFreeTrialTopBarChip = signal8,
		getPurchasedOwnedGamePass = signal19,
		getShouldOpenToRobuxTab = signal15,
		getOpenedFromBuyRobux = signal16,
		getPurchasedRobuxAmount = signal13,
		dismissRobuxPurchaseSuccess = dismissRobuxPurchaseSuccess,
		onShopOpened = onShopOpened,
		fetchAllShopData = fetchAllShopData,
		prefetchWidgetsOnly = prefetchWidgetsOnly,
		refreshShopItemInfo = refreshShopItemInfo,
		refreshRobuxWidgetsAfterPurchase = refreshRobuxWidgetsAfterPurchase,
		fetchGamePassOwnership = fetchGamePassOwnership,
		currentlyOwnsGamePass = currentlyOwnsGamePass,
		redeemGamePassTrial = redeemGamePassTrial,
		pollGamePassOwnership = pollGamePassOwnershipAfterPurchase,
		bonusGamePassIdForNativePurchase = bonusGamePassIdForNativePurchase,
		setItemsPerRow = setItemsPerRow,
		setShouldOpenToRobuxTab = setShouldOpenToRobuxTab,
		setOpenedFromBuyRobux = setOpenedFromBuyRobux,
	}
end

return createInExperienceShopStore