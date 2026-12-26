local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local LocalizationService = game:GetService("LocalizationService")

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Navigation = require(parent.Navigation)
local RoactUtils = require(parent.RoactUtils)

local useNavigation = Navigation.useNavigation
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useLocalization = require(parent.Localization).Hooks.useLocalization
local NumberLocalization = require(parent.Localization).NumberLocalization

local avatarSaveContext = require(parent.AvatarExperienceSave).Context.AvatarSaveContext

local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local getIsInsufficientRobuxError = AvatarExperienceCommon.Utils.getIsInsufficientRobuxError
local setCurrentToastMessage = require(parent.ToastRodux).Actions.SetCurrentToastMessage
local RobloxAppHooks = require(parent.RobloxAppHooks)

local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
local MarketplaceUnifiedAction = AvatarExperienceAnalytics.UnifiedEventLogEnums.MarketplaceUnifiedAction

local Enums = require(ProfilePlatform.Common.Enums)
local PurchaseBulkItems = require(ProfilePlatform.Networking.PurchaseBulkItems)
local EventNames = require(ProfilePlatform.Analytics.EventNames)
local useProfileAnalyticsContext = require(ProfilePlatform.Contexts.useProfileAnalyticsContext)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local HandlePurchaseItemsSuccess = require(script.Parent.HandlePurchaseItemsSuccess)
local sendProfilePurchaseEvents = require(ProfilePlatform.Analytics.sendProfilePurchaseEvents)

local FFlagProfileUnifiedPurchaseLogging = require(ProfilePlatform.Flags.FFlagProfileUnifiedPurchaseLogging)

local FFlagSocialEnableProfileInspectAndBuyAnalytics = require(parent.SharedFlags).FFlagSocialEnableProfileInspectAndBuyAnalytics

local FFlagSocialEnableProfileInspectAndBuyConsoleFocusNav = require(parent.SharedFlags).FFlagSocialEnableProfileInspectAndBuyConsoleFocusNav
local FFlagProfileInspectAndBuyAutoFocus = require(ProfilePlatform.Flags.FFlagProfileInspectAndBuyAutoFocus)
local FFlagProfileInspectAvatarSpin = require(parent.SharedFlags).FFlagProfileInspectAvatarSpin

local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local AppFocusRoot = FocusNavigationUtils.AppFocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local InputHandlers = require(parent.InputHandlers)

local View = Foundation.View
local Text = Foundation.Text
local Checkbox = Foundation.Checkbox
local Dialog = Foundation.Dialog
local InputSize = Foundation.Enums.InputSize
local DialogSize = Foundation.Enums.DialogSize
local ButtonVariant = Foundation.Enums.ButtonVariant
local Orientation = Foundation.Enums.Orientation
local IconName = Foundation.Enums.IconName
local getIconRichText = Foundation.Utility.getIconRichText

local function PurchaseConfirmationModal(props)
	local navigation = useNavigation()
	local profileAnalyticsContext = useProfileAnalyticsContext()
	local dispatch = useDispatch()
	local profileWrapperContext = useProfileWrapperContext()
	local avatarSave = React.useContext(avatarSaveContext)

	local params = props.navigation.state.params or {}
	local totalPrice = params.totalPrice or 0
	local purchasableLineItems = params.purchasableLineItems or {}
	local purchasedItems = if FFlagProfileUnifiedPurchaseLogging then params.purchasedItems else nil
	local userId = params.userId or ""
	local purchasedWearIds = params.purchasedWearIds or {}
	local ownedAssetIds = params.ownedAssetIds or {}
	local wearTypeMap = params.wearTypeMap or {}
	local source = if FFlagProfileInspectAvatarSpin then params.source else nil
	local localRobuxBalance = RobloxAppHooks.useLocalRobuxBalance()
	local robuxBalance = if localRobuxBalance ~= nil then localRobuxBalance else params.robuxBalance or 0

	local callback = React.useCallback(function()
		navigation.navigate(Enums.Screens.InsufficientRobuxDialog, {
			totalPrice = totalPrice,
			robuxBalance = robuxBalance,
		})
	end, { navigation, totalPrice, robuxBalance })

	local localization = useLocalization({
		buyTitle = "IAPExperience.PurchasePrompt.Header.BuyAvatar",
		buyAction = "IAPExperience.PurchasePrompt.Action.Buy",
		totalPrice = "IAPExperience.PurchasePrompt.Label.TotalPriceV2",
		wearAfterPurchase = "Feature.Catalog.Label.WearAvatarAfterPurchase",
		purchaseSuccessSingular = { "Feature.Avatar.Message.LooksPurchaseSuccessSingular", numItems = 1 },
		purchaseSuccessPlural = {
			"Feature.Avatar.Message.LooksPurchaseSuccessPlural",
			numItems = #purchasableLineItems,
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

	local isDisabled, setIsDisabled = React.useState(false)
	local state, setState = React.useState(true)

	local onClose = React.useCallback(function()
		if isDisabled then
			return
		end
		navigation.goBack()
	end, { isDisabled, navigation })

	local onActivated = React.useCallback(
		function()
			if isDisabled or #purchasableLineItems == 0 then
				return
			end

			setIsDisabled(true)

			if FFlagSocialEnableProfileInspectAndBuyAnalytics then
				profileAnalyticsContext.fireAnalyticsEvent(EventNames.InspectAvatarPurchaseConfirmed, {
					profileSessionId = profileWrapperContext.profileSessionId,
					source = source,
				})
			else
				profileAnalyticsContext.fireAnalyticsEvent(EventNames.CatalogItemOpened, {
					btnContext = "InspectAvatarBuyAll",
				})
			end

			if FFlagProfileUnifiedPurchaseLogging then
				sendProfilePurchaseEvents(
					MarketplaceUnifiedAction.PURCHASE_ATTEMPT,
					purchasedItems or {},
					profileWrapperContext.profileType
				)
			end

			PurchaseBulkItems({
				userId = userId,
				lineItems = purchasableLineItems,
			}):andThen(function(result)
				HandlePurchaseItemsSuccess({
					result = result,
					isWearAfterPurchaseChecked = state,
					purchasedWearIds = purchasedWearIds,
					ownedAssetIds = ownedAssetIds,
					wearTypeMap = wearTypeMap,
					purchasedItems = if FFlagProfileUnifiedPurchaseLogging then purchasedItems else nil,
					profileWrapperContext = profileWrapperContext,
					avatarSaveContext = avatarSave,
					dispatch = dispatch,
					localized = localized,
				})
				navigation.goBack()
			end)
				:catch(function(err)
					if getIsInsufficientRobuxError(err) then
						callback()
						return
					end
					dispatch(setCurrentToastMessage({
						toastMessage = localization.purchaseFailed,
						isLocalized = true,
						toastType = "PurchaseMessage",
					}))
					navigation.goBack()
				end)
				:finally(function()
					setIsDisabled(false)
				end)
		end,
		{
			isDisabled,
			purchasableLineItems,
			userId,
			purchasedWearIds,
			ownedAssetIds,
			wearTypeMap,
			state,
			profileAnalyticsContext,
			navigation,
			dispatch,
			localized,
			profileWrapperContext,
			avatarSave,
			callback,
			localization.purchaseFailed,
			FFlagProfileInspectAvatarSpin and source or false,

			if FFlagProfileUnifiedPurchaseLogging then purchasedItems else nil,
		}
	)

	local text = React.useMemo(function(): string
		local localize = NumberLocalization.localize(totalPrice, LocalizationService.RobloxLocaleId)
		return `{getIconRichText(IconName.Robux)} {localize}`
	end, { totalPrice, LocalizationService.RobloxLocaleId })

	local priceTotal = React.createElement(
		View,
		{
			LayoutOrder = 1,
			tag = "size-full-1300 padding-left-xxsmall padding-right-xxsmall padding-top-small padding-bottom-large",
		},
		{
			BorderContainer = React.createElement(
				View,
				{
					tag = "auto-xy align-y-center align-x-center radius-medium padding-x-large row stroke-default padding-y-xsmall",
				},
				{
					LeftSide = React.createElement(View, {
						LayoutOrder = 1,
						tag = "row align-y-center gap-small padding-y-xsmall",
						Size = UDim2.new(0.5, 0, 1, 0),
					}, {
						Label = React.createElement(Text, {
							LayoutOrder = 1,
							Text = localization.totalPrice,
							tag = "auto-xy text-title-medium content-default text-align-x-left padding-y-xsmall",
						}),
					}),
					RightSide = React.createElement(View, {
						LayoutOrder = 2,
						tag = "row align-y-center align-x-right gap-large padding-y-xsmall",
						Size = UDim2.new(0.5, 0, 1, 0),
					}, {
						Price = React.createElement(Text, {
							LayoutOrder = 1,
							Text = text,
							tag = "auto-xy text-title-medium content-emphasis text-align-x-right padding-y-xsmall",
							RichText = true,
						}),
					}),
				}
			),
		}
	)

	local handler = if FFlagSocialEnableProfileInspectAndBuyConsoleFocusNav
		then React.useMemo(function()
			return InputHandlers.onRelease(function(object)
				object:cancel()
				onClose()
			end)
		end, { onClose })
		else nil

	local defaultFocusBehavior, v
	if FFlagProfileInspectAndBuyAutoFocus then
		defaultFocusBehavior, v = ReactFocusNavigation.useDefaultFocusBehavior()
	end

	local dialog = React.createElement(Dialog.Root, {
		size = DialogSize.Small,
		onClose = onClose,
		ref = if FFlagProfileInspectAndBuyAutoFocus then v else nil,

		hasBackdrop = if FFlagSocialEnableProfileInspectAndBuyConsoleFocusNav then true else nil,
	}, {
		DialogTitle = React.createElement(Dialog.Title, {
			LayoutOrder = 1,
			text = localization.buyTitle,
		}),
		DialogContent = React.createElement(Dialog.Content, { LayoutOrder = 2 }, {
			Body = React.createElement(
				View,
				{ tag = "col gap-medium auto-y size-full-0 align-x-left" },
				{
					PriceTotal = priceTotal,
					WearCheckbox = React.createElement(Checkbox, {
						LayoutOrder = 2,
						label = localization.wearAfterPurchase,
						size = InputSize.XSmall,
						isChecked = state,
						onActivated = function()
							setState(not state)
						end,
						isDisabled = isDisabled,
					}),
				}
			),
		}),
		DialogActions = React.createElement(Dialog.Actions, {
			LayoutOrder = 3,
			orientation = Orientation.Horizontal,
			actions = {
				{
					text = localization.buyAction,
					variant = ButtonVariant.Emphasis,
					onActivated = onActivated,
					ref = if FFlagProfileInspectAndBuyAutoFocus then defaultFocusBehavior else nil,
				},
			},
		}),
	})

	if FFlagSocialEnableProfileInspectAndBuyConsoleFocusNav then
		return React.createElement(AppFocusRoot, {
			surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.CentralOverlay,
			isAutoFocusRoot = true,
			isIsolated = true,
			customEventHandlers = {
				[FocusNavigationEventNameEnum.NavigateBack] = { handler = handler },
			},
		}, { Dialog = dialog })
	end

	return dialog
end

return PurchaseConfirmationModal