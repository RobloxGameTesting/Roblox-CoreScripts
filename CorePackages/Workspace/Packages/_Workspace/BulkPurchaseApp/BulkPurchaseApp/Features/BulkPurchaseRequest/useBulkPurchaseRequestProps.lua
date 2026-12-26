local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local SharedFlags = require(parent.SharedFlags)
local function isInExperienceBuyRobuxRoutingEnabled() -- 1 equivalent call inferred from this helper
	return SharedFlags.FFlagEnableBuyRobuxNewRouting and SharedFlags.FFlagEnableBuyRobuxNewRoutingInExperience
end

local IAPExperience = require(parent.IAPExperience)
local isErrorReasonContainsEconomicRestrictions = IAPExperience.Utility.isErrorReasonContainsEconomicRestrictions

local mutedError = require(parent.Loggers).mutedError
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local RobloxSubscriptionPurchaseApp = require(parent.RobloxSubscriptionPurchaseApp)
local getRobloxSubscriptionProducts = RobloxSubscriptionPurchaseApp.Network.getRobloxSubscriptionProducts
local RobloxSubscriptionSignals = RobloxSubscriptionPurchaseApp.RobloxSubscriptionSignals
local RobloxSubscriptionFlowCompleteReason = RobloxSubscriptionPurchaseApp.RobloxSubscriptionFlowCompleteReason
local SurfaceName = RobloxSubscriptionPurchaseApp.SurfaceName
local SurfaceContext = RobloxSubscriptionPurchaseApp.SurfaceContext
local PurchasePrompt = require(parent.PurchasePrompt)
local WebViewUtils = require(parent.WebViewUtils)

local selectPurchaseResults = require(BulkPurchaseApp.Store.Selectors.selectPurchaseResults)
local selectOrderRequest = require(BulkPurchaseApp.Store.Selectors.selectOrderRequest)
local selectItemData = require(BulkPurchaseApp.Store.Selectors.selectItemData)
local BulkPurchaseEnded = require(BulkPurchaseApp.Store.Actions.BulkPurchaseEnded)
local BulkPurchaseFailed = require(BulkPurchaseApp.Store.Actions.BulkPurchaseFailed)
local BulkPurchaseDisablePurchase = require(BulkPurchaseApp.Store.Actions.BulkPurchaseDisablePurchase)
local BulkPurchaseSucceeded = require(BulkPurchaseApp.Store.Actions.BulkPurchaseSucceeded)
local BulkPurchaseCountersEnum = require(BulkPurchaseApp.Enums.BulkPurchaseCountersEnum)
local BulkPurchasePromptStateEnum = require(BulkPurchaseApp.Enums.BulkPurchasePromptStateEnum)
local ErrorCodeEnum = require(BulkPurchaseApp.Enums.ErrorCodeEnum)
local ItemStatusToErrorCodeMap = require(BulkPurchaseApp.Enums.ItemStatusToErrorCodeMap)
local PaymentPlatformEnum = require(BulkPurchaseApp.Enums.PaymentPlatformEnum)
local getPaymentPlatform = require(BulkPurchaseApp.Utils.getPaymentPlatform)
local getRobuxStoreUrl = require(BulkPurchaseApp.Utils.getRobuxStoreUrl)
local getGuiObjectIsObscured = require(BulkPurchaseApp.Utils.getGuiObjectIsObscured)
local reportBulkPurchaseRequestCounters = require(BulkPurchaseApp.Utils.reportBulkPurchaseRequestCounters)
local FFlagFixVP8143 = require(BulkPurchaseApp.Flags.FFlagFixVP8143)
local getItemResultsFromResponse = require(script.Parent.Utils.getItemResultsFromResponse)
local getCommonItemStatus = require(script.Parent.Utils.getCommonItemStatus)
local handleEconomicRestrictionError = require(script.Parent.Utils.handleEconomicRestrictionError)
local selectBulkPurchaseRequestState = require(script.Parent.Utils.selectBulkPurchaseRequestState)
local selectOptions = require(script.Parent.Utils.selectOptions)

local FFlagAXAddPlusUpsellToBulkPurchase = require(BulkPurchaseApp.Flags.FFlagAXAddPlusUpsellToBulkPurchase)
local FFlagAXAddOffersToBulkPurchase = require(BulkPurchaseApp.Flags.FFlagAXAddOffersToBulkPurchase)
local FFlagAXMoreBulkPurchaseCounters = require(BulkPurchaseApp.Flags.FFlagAXMoreBulkPurchaseCounters)
local FFlagBulkPurchaseTestPurchaseHint = require(BulkPurchaseApp.Flags.FFlagBulkPurchaseTestPurchaseHint)
local FIntBlackbirdUpsellMinPriceForDiscountInclusive = SharedFlags.FIntBlackbirdUpsellMinPriceForDiscountInclusive
local FIntBlackbirdUpsellMaxPriceForDiscountInclusive = SharedFlags.FIntBlackbirdUpsellMaxPriceForDiscountInclusive

local BulkPurchaseRequest = require(script.Parent.BulkPurchaseRequest)

local function useBulkPurchaseRequestProps()
	local dispatch = useDispatch()
	local result = useSelector(selectBulkPurchaseRequestState)
	local result2 = useSelector(selectPurchaseResults)
	local result3 = useSelector(selectOrderRequest)
	local result4 = useSelector(selectOptions)
	local result5 = useSelector(selectItemData)
	local totalCost = result.totalCost
	local balance = result.balance
	local batchPurchaseAuthToken
	if FFlagAXAddPlusUpsellToBulkPurchase then
		batchPurchaseAuthToken = result3 and result3.batchPurchaseAuthToken
	end

	local state, setState
	if FFlagAXAddPlusUpsellToBulkPurchase then
		state, setState = React.useState({})
	end
	local signalState
	if FFlagAXAddPlusUpsellToBulkPurchase then
		local robloxSubscriptionSignals = RobloxSubscriptionSignals.get()
		signalState = SignalsReact.useSignalState(robloxSubscriptionSignals.getHasRobloxSubscription)
	end

	local function onClose()
		MarketplaceService:signalPromptBulkPurchaseFinished(2, result2)
		dispatch(BulkPurchaseEnded())
	end

	local function fn()
		if FFlagAXAddPlusUpsellToBulkPurchase then
			dispatch(BulkPurchaseDisablePurchase())
		end
		local success, result = pcall(function()
			return MarketplaceService:PerformBulkPurchase(result3, result4)
		end)
		if success and result then
			if result.message and isErrorReasonContainsEconomicRestrictions(result.message) then
				handleEconomicRestrictionError(result.message, dispatch)
				return
			end

			local itemResults = getItemResultsFromResponse(result, result5)
			local commonItemStatus = getCommonItemStatus(itemResults)
			if not commonItemStatus then
				if FFlagAXMoreBulkPurchaseCounters then
					reportBulkPurchaseRequestCounters(BulkPurchaseCountersEnum.BulkPurchasePartialSuccessCounter)
				end
				dispatch(BulkPurchaseSucceeded(BulkPurchasePromptStateEnum.PartialSuccess, itemResults))
			elseif commonItemStatus == Enum.MarketplaceItemPurchaseStatus.Success then
				reportBulkPurchaseRequestCounters(BulkPurchaseCountersEnum.BulkPurchaseSucceededCounter)
				dispatch(BulkPurchaseSucceeded(BulkPurchasePromptStateEnum.Success, itemResults))
			else
				if FFlagAXMoreBulkPurchaseCounters then
					reportBulkPurchaseRequestCounters(BulkPurchaseCountersEnum.BulkPurchaseFailedCounter, {
						errorCode = tostring(ItemStatusToErrorCodeMap[commonItemStatus]),
					})
				else
					reportBulkPurchaseRequestCounters(BulkPurchaseCountersEnum.BulkPurchaseFailedCounter)
				end
				dispatch(BulkPurchaseFailed(ItemStatusToErrorCodeMap[commonItemStatus]))
			end
		elseif string.find(result, "403") then
			dispatch(BulkPurchaseFailed(ErrorCodeEnum.TwoStepVerificationRequired))
		else
			dispatch(BulkPurchaseFailed(ErrorCodeEnum.Generic))
		end
	end

	local function fn2()
		local paymentPlatform = getPaymentPlatform()
		if paymentPlatform == PaymentPlatformEnum.Desktop or paymentPlatform == PaymentPlatformEnum.Mobile then
			if isInExperienceBuyRobuxRoutingEnabled() then -- inferred equivalent call
				local BuyRobuxInExperience = require(parent.BuyRobuxInExperience)
				BuyRobuxInExperience.openBuyRobux({}, function(p: string)
					WebViewUtils.openWebViewSession(p, "")
				end, "BulkPurchase.onRobuxUpsell")
			else
				WebViewUtils.openWebViewSession(getRobuxStoreUrl(), "")
			end

			dispatch(BulkPurchaseEnded())
		else
			dispatch(BulkPurchaseFailed(ErrorCodeEnum.InsufficientRobux))
		end
	end

	local result6, blackbirdUpsellBannerProductInfo, callback
	if FFlagAXAddPlusUpsellToBulkPurchase then
		local appPolicy = useAppPolicy(function(p)
			return p.getDisableBlackbirdEntrypoints()
		end)

		React.useEffect(function()
			getRobloxSubscriptionProducts()
				:andThen(function(p)
					setState(p)
				end)
				:catch(function(err)
					mutedError("BulkPurchasePrompt", "Failed to fetch Roblox subscription products: " .. tostring(err))
				end)
		end, {})

		result6 = React.useMemo(
			function(): boolean
				if signalState then
					return false
				end

				if appPolicy then
					return false
				end

				for _, item in result.items do
					if
						item.cost >= FIntBlackbirdUpsellMinPriceForDiscountInclusive
						and item.cost <= FIntBlackbirdUpsellMaxPriceForDiscountInclusive
					then
						return true
					end
				end

				return false
			end,
			{
				appPolicy,
				signalState,
				result.items,
			}
		)

		callback = React.useCallback(function()
			reportBulkPurchaseRequestCounters(BulkPurchaseCountersEnum.BulkPurchasePlusUpsellInitatedCounter)
			RobloxSubscriptionPurchaseApp.initiateRobloxSubscriptionPurchase(
				{ showBackButton = false },
				{
					onFlowComplete = function(p)
						if
							p == RobloxSubscriptionFlowCompleteReason.UpsellPurchaseSucceeded
							and batchPurchaseAuthToken
						then
							dispatch(BulkPurchaseDisablePurchase())
							reportBulkPurchaseRequestCounters(
								BulkPurchaseCountersEnum.BulkPurchasePlusUpsellSucceededCounter
							)

							local success = pcall(function()
								MarketplaceService:RefreshBulkPurchase(batchPurchaseAuthToken)
							end)

							if not success then
								dispatch(BulkPurchaseFailed(ErrorCodeEnum.Generic))
							end
						end

						if p == RobloxSubscriptionFlowCompleteReason.UpsellPurchaseFailed then
							reportBulkPurchaseRequestCounters(BulkPurchaseCountersEnum.BulkPurchasePlusUpsellFailedCounter)
						end
					end,
				},
				nil,
				SurfaceName.BulkPurchasePrompt,
				SurfaceContext.InGame,
				nil,
				nil
			)
		end, { dispatch, batchPurchaseAuthToken })

		blackbirdUpsellBannerProductInfo = PurchasePrompt.Utils.getBlackbirdUpsellBannerProductInfo(state)
	end

	local callback2
	if FFlagAXAddOffersToBulkPurchase then
		callback2 = React.useCallback(function(p: string)
			local unselectedOffers = {}
			if result.offerData and result.offerData.offersAvailable then
				local offersAvailable = result.offerData.offersAvailable

				for unselectedOffer, _ in offersAvailable do
					if unselectedOffer ~= p and not offersAvailable[unselectedOffer].selected then
						table.insert(unselectedOffers, unselectedOffer)
					end

					if unselectedOffer == p and offersAvailable[unselectedOffer].selected then
						table.insert(unselectedOffers, unselectedOffer)
					end
				end
			end

			pcall(function()
				MarketplaceService:RefreshBulkPurchase(batchPurchaseAuthToken, {
					unselectedOffers = unselectedOffers,
				})
			end)
		end, { result.offerData, batchPurchaseAuthToken })
	end

	local ref
	local state2
	if FFlagFixVP8143 then
		ref = React.useRef(nil)
		local setState2
		state2, setState2 = React.useState(true)
		React.useEffect(function()
			local heartbeatConnection = RunService.Heartbeat:Connect(function()
				if ref.current and typeof(ref.current) == "Instance" and ref.current:IsA("GuiObject") then
					local guiObjectIsObscured = getGuiObjectIsObscured(ref.current)
					local devConsoleVisible = StarterGui:GetCore("DevConsoleVisible")
					setState2(guiObjectIsObscured or devConsoleVisible)
				end
			end)
			return function()
				heartbeatConnection:Disconnect()
			end
		end, {})
	end

	return {
		currentBalance = result.balance,
		items = result.items,
		ownedItems = result.ownedItems,
		unpurchasableItems = result.unpurchasableItems,
		onClose = onClose,
		onAccept = if totalCost > balance then fn2 else fn,
		totalCost = result.totalCost,
		isDisabled = FFlagFixVP8143 and state2
			or #result.items == 0
			or FFlagAXAddPlusUpsellToBulkPurchase and result.disablePurchase == true,
		purchaseButtonRef = if FFlagFixVP8143 then ref else nil,
		discountInformation = result.discountInformation,
		shouldShowBlackbirdUpsellBanner = if FFlagAXAddPlusUpsellToBulkPurchase then result6 else nil,

		blackbirdUpsellBannerProductInfo =
			if FFlagAXAddPlusUpsellToBulkPurchase then blackbirdUpsellBannerProductInfo else nil,

		onBlackbirdUpsellActivated = if FFlagAXAddPlusUpsellToBulkPurchase then callback else nil,
		offerData = if FFlagAXAddOffersToBulkPurchase then result.offerData else nil,
		toggleOfferSelected = if FFlagAXAddOffersToBulkPurchase then callback2 else nil,
		isTestPurchase = if FFlagBulkPurchaseTestPurchaseHint then RunService:IsStudio() else nil,
	}
end

return useBulkPurchaseRequestProps