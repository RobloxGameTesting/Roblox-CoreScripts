local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local RobloxAppHooks = require(parent.RobloxAppHooks)

local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useLocalization = require(parent.Localization).Hooks.useLocalization

local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local getIsInsufficientRobuxError = AvatarExperienceCommon.Utils.getIsInsufficientRobuxError
local setCurrentToastMessage = require(parent.ToastRodux).Actions.SetCurrentToastMessage

local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
local MarketplaceUnifiedAction = AvatarExperienceAnalytics.UnifiedEventLogEnums.MarketplaceUnifiedAction

local Types = require(ProfilePlatform.Common.Types)
local PurchaseBulkItems = require(ProfilePlatform.Networking.PurchaseBulkItems)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local HandlePurchaseItemsSuccess = require(ProfilePlatform.Components.InspectAvatar.HandlePurchaseItemsSuccess)
local sendProfilePurchaseEvents = require(ProfilePlatform.Analytics.sendProfilePurchaseEvents)

local FFlagProfileUnifiedPurchaseLogging = require(ProfilePlatform.Flags.FFlagProfileUnifiedPurchaseLogging)

local useRecentActivityPurchaseSelection = require(script.Parent.useRecentActivityPurchaseSelection)

local function useRecentActivityPurchase(data)
	local dispatch = useDispatch()
	local robuxBalance = RobloxAppHooks.useLocalRobuxBalance()

	local profileWrapperContext = useProfileWrapperContext()

	local localUserId = data.localUserId
	local recentActivityPurchaseSelection = useRecentActivityPurchaseSelection(data.displayItems)
	local purchaseData = recentActivityPurchaseSelection.purchaseData

	local isPurchasing, setIsPurchasing = React.useState(false)
	local isConfirmingPurchase, setIsConfirmingPurchase = React.useState(false)
	local isShowingInsufficientRobux, setIsShowingInsufficientRobux = React.useState(false)

	local localization = useLocalization({
		purchaseSuccessSingular = { "Feature.Avatar.Message.LooksPurchaseSuccessSingular", numItems = 1 },
		purchaseSuccessPlural = {
			"Feature.Avatar.Message.LooksPurchaseSuccessPlural",
			numItems = purchaseData.count,
		},
		purchasePartialFailure = "Feature.Avatar.Heading.LooksPurchasePartialSuccess",
		purchaseFailed = "CoreScripts.PurchasePrompt.PurchaseFailed.UnknownFailureNoItemName",
	})

	local localized = React.useMemo(function()
		return {
			purchaseSuccessSingular = localization.purchaseSuccessSingular,
			purchaseSuccessPlural = localization.purchaseSuccessPlural,
			purchasePartialFailure = localization.purchasePartialFailure,
		}
	end, {
		localization.purchaseSuccessSingular,
		localization.purchaseSuccessPlural,
		localization.purchasePartialFailure,
	})

	local onBuyAll = React.useCallback(function()
		if #purchaseData.lineItems == 0 or not localUserId then
			return
		end
		if robuxBalance ~= nil and purchaseData.totalPrice > robuxBalance then
			setIsShowingInsufficientRobux(true)
			return
		end
		setIsConfirmingPurchase(true)
	end, { purchaseData, localUserId, robuxBalance })

	local onCancelPurchase = React.useCallback(function()
		setIsConfirmingPurchase(false)
	end, {})

	local onDismissInsufficientRobux = React.useCallback(function()
		setIsShowingInsufficientRobux(false)
	end, {})

	local onConfirmPurchase = React.useCallback(
		function()
			if isPurchasing or #purchaseData.lineItems == 0 or not localUserId then
				return
			end

			setIsPurchasing(true)

			if FFlagProfileUnifiedPurchaseLogging then
				sendProfilePurchaseEvents(
					MarketplaceUnifiedAction.PURCHASE_ATTEMPT,
					purchaseData.purchasedItems or {},
					profileWrapperContext.profileType
				)
			end

			PurchaseBulkItems({
				userId = localUserId,
				lineItems = purchaseData.lineItems,
			}):andThen(function(result)
				HandlePurchaseItemsSuccess({
					result = result,
					purchasedItems = if FFlagProfileUnifiedPurchaseLogging then purchaseData.purchasedItems else nil,

					profileWrapperContext = profileWrapperContext,
					dispatch = dispatch,
					localized = localized,
				})
				setIsConfirmingPurchase(false)
				data.onClose()
			end)
				:catch(function(err)
					setIsConfirmingPurchase(false)
					if getIsInsufficientRobuxError(err) then
						setIsShowingInsufficientRobux(true)
						return
					end
					dispatch(setCurrentToastMessage({
						toastMessage = localization.purchaseFailed,
						isLocalized = true,
						toastType = "PurchaseMessage",
					}))
					data.onClose()
				end)
				:finally(function()
					setIsPurchasing(false)
				end)
		end,
		{
			isPurchasing,
			purchaseData,
			localUserId,
			profileWrapperContext,
			dispatch,
			localized,
			localization.purchaseFailed,
			data.onClose,
		}
	)

	return {
		selectedItems = recentActivityPurchaseSelection.selectedItems,
		purchaseSummary = {
			totalPrice = purchaseData.totalPrice,
			count = purchaseData.count,
		},
		isPurchasing = isPurchasing,
		isConfirmingPurchase = isConfirmingPurchase,
		isShowingInsufficientRobux = isShowingInsufficientRobux,
		robuxBalance = if robuxBalance ~= nil then robuxBalance else 0,
		onToggleItem = recentActivityPurchaseSelection.onToggleItem,
		onBuyAll = onBuyAll,
		onConfirmPurchase = onConfirmPurchase,
		onCancelPurchase = onCancelPurchase,
		onDismissInsufficientRobux = onDismissInsufficientRobux,
	}
end

return useRecentActivityPurchase