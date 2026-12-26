local GuiService = game:GetService("GuiService")

local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local PurchasePromptDeps = require(parent.PurchasePromptDeps)
local IAPExperience = require(parent.IAPExperience)
local Roact = PurchasePromptDeps.Roact
local React = require(parent.React)

local CoreScriptsRootProvider = require(parent.CoreScriptsRoactCommon).CoreScriptsRootProvider
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusRoot = FocusNavigationUtils.FocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local Navigation = require(parent.Navigation)
local Cryo = require(parent.Cryo)
local selectPrice = require(PurchasePrompt.Selectors.selectPrice)

local PromptNativeUpsellSuggestions = require(PurchasePrompt.Actions.PromptNativeUpsellSuggestions)
local SetPostPurchaseActions = require(PurchasePrompt.Actions.SetPostPurchaseActions)
local SetPromptState = require(PurchasePrompt.Actions.SetPromptState)
local SetWindowState = require(PurchasePrompt.Actions.SetWindowState)

local PurchaseFlow = require(PurchasePrompt.Enums.PurchaseFlow)
local PromptState = require(PurchasePrompt.Enums.PromptState)

local RobuxUpsell = require(PurchasePrompt.Models.RobuxUpsell)

local GetUpsellSuggestionsTypes = IAPExperience.Api.PaymentsGateway.GetUpsellSuggestionsTypes

local completeRequest = require(PurchasePrompt.Thunks.completeRequest)
local purchaseItem = require(PurchasePrompt.Thunks.purchaseItem)
local launchRobuxUpsell = require(PurchasePrompt.Thunks.launchRobuxUpsell)
local openRobuxStore = require(PurchasePrompt.Thunks.openRobuxStore)
local openSecuritySettings = require(PurchasePrompt.Thunks.openSecuritySettings)
local openTermsOfUse = require(PurchasePrompt.Thunks.openTermsOfUse)
local initiateUserPurchaseSettingsPrecheck = require(PurchasePrompt.Thunks.initiateUserPurchaseSettingsPrecheck)
local retryPurchaseAfterUpsell = require(PurchasePrompt.Thunks.retryPurchaseAfterUpsell)
local fetchCartPricing = require(PurchasePrompt.Thunks.fetchCartPricing)
local fetchInGameItemCartPricing = require(PurchasePrompt.Thunks.fetchInGameItemCartPricing)
local RequestType = require(PurchasePrompt.Enums.RequestType)
local selectCartPricingResponse = require(PurchasePrompt.Selectors.selectCartPricingResponse)
local selectIsCartPricingFetching = require(PurchasePrompt.Selectors.selectIsCartPricingFetching)
local sendEvent = require(PurchasePrompt.Thunks.sendEvent)
local isMockingPurchases = require(PurchasePrompt.Utils.isMockingPurchases)
local getPlayerPrice = require(PurchasePrompt.Utils.getPlayerPrice)
local isLinksAllowed = require(PurchasePrompt.Utils.isLinksAllowed)
local SelectedRobuxPackage = require(PurchasePrompt.Utils.SelectedRobuxPackage)
local connectToStore = require(PurchasePrompt.connectToStore)

local ExternalEventConnection = require(PurchasePrompt.Components.Connection.ExternalEventConnection)

local GetFFLagUseCoreScriptsRootProviderForUpsellModal = require(PurchasePrompt.Flags.GetFFLagUseCoreScriptsRootProviderForUpsellModal)
local FFlagSetMenuOnPurchasePrompt = require(PurchasePrompt.Flags.FFlagSetMenuOnPurchasePrompt)
local UpsellSuggestionsAPIMaxPackages = require(parent.SharedFlags).UpsellSuggestionsAPIMaxPackages
local RobuxUpsellOverlay = require(script.Parent.RobuxUpsellOverlay)
local AppPage = require(parent.RobloxAppEnums).AppPage

local SharedFlags = require(parent.SharedFlags)
local FFlagLuaAppsEnablePromptVIPServerPurchase = SharedFlags.FFlagLuaAppsEnablePromptVIPServerPurchase
local FFlagEnableRobuxUpsellPlusButtonExperiment = IAPExperience.Flags.FFlagEnableRobuxUpsellPlusButtonExperiment

local FFlagAddOnRobloxSubscriptionUpsellSuccessCallbackToUnifiedPurchaseModal = SharedFlags.FFlagAddOnRobloxSubscriptionUpsellSuccessCallbackToUnifiedPurchaseModal
local FFlagSkipBuyDelayForExperienceShop = require(PurchasePrompt.Flags.FFlagSkipBuyDelayForExperienceShop)
local getBlackbirdUpsellBannerProductInfo = require(PurchasePrompt.Utils.getBlackbirdUpsellBannerProductInfo)
local startRobuxUpsellPlusPurchase = require(PurchasePrompt.Utils.startRobuxUpsellPlusPurchase)
local extended = Roact.Component:extend(script.Name)

function extended:init()
	self.state = { screenSize = Vector2.new(0, 0) }
	self.isRobloxPlusUpsellStarting = false

	function self.changeScreenSize(guiObject)
		if self.state.screenSize ~= guiObject.AbsoluteSize then
			self:setState({ screenSize = guiObject.AbsoluteSize })
		end
	end
	function self.fetchCartPricingForPurchasePrompt(_: boolean, p)
		if p == nil then
			return nil
		end

		local requestType = self.props.requestType
		if requestType == RequestType.GamePass or requestType == RequestType.Product then
			return self.props.fetchInGameItemCartPricing(p)
		end
		return self.props.fetchCartPricing(p)
	end

	function self.navigateToBuyRobux()
		self.props.navigation.navigate(AppPage.PurchaseRobux)
	end

	function self.navigateToTermsOfUse()
		self.props.openTermsOfUse(self.props.navigation)
	end

	function self.openRobloxPlusUpsell()
		if self.isRobloxPlusUpsellStarting then
			return
		end
		self.isRobloxPlusUpsellStarting = true

		startRobuxUpsellPlusPurchase({
			purchaseFlowUUID = self.props.purchaseFlowUUID,
			setPromptState = self.props.setPromptState,
			setWindowState = self.props.setWindowState,
			onRobloxSubscriptionUpsellSuccess = self.props.onRobloxSubscriptionUpsellSuccess,
			retryPurchaseAfterUpsell = self.props.retryPurchaseAfterUpsell,
			completeRequest = self.props.completeRequest,
			onFlowEnded = function()
				self.isRobloxPlusUpsellStarting = false
			end,
		})
	end
end

function extended:getRobloxPlusPromptKey()
	local purchaseFlowUUID = self.props.purchaseFlowUUID
	if type(purchaseFlowUUID) == "string" and purchaseFlowUUID ~= "" then
		return purchaseFlowUUID
	end
	local productPayload = self.props.productPayload
	local id = if type(productPayload) == "table" then productPayload.id else nil
	if id ~= nil then
		return tostring(id)
	end
	return nil
end

function extended:isRobuxUpsellModalVisible(): boolean
	local purchaseFlow = self.props.purchaseFlow
	return (purchaseFlow == PurchaseFlow.RobuxUpsellV2 or purchaseFlow == PurchaseFlow.LargeRobuxUpsell)
		and self.props.promptState == PromptState.RobuxUpsell
end

function extended:createElement()
	local props = self.props
	local state = self.state
	local robuxUpsellModalVisible = self:isRobuxUpsellModalVisible()
	local robloxPlusPromptKey = if robuxUpsellModalVisible then self:getRobloxPlusPromptKey() else nil
	local isPlusPromotion = robloxPlusPromptKey ~= nil
		and props.isUserEligibleForUnifiedPurchaseFlow
		and props.experimentVariant == GetUpsellSuggestionsTypes.ExperimentVariant.PlusPromotion

	local blackbirdUpsellBannerProductInfo = getBlackbirdUpsellBannerProductInfo(props.robloxSubscriptionProducts)
	local initialDiscountPercentage
	if blackbirdUpsellBannerProductInfo then
		initialDiscountPercentage = blackbirdUpsellBannerProductInfo.initialDiscountPercentage
	end
	local robloxPlusDiscountPercentage
	if type(initialDiscountPercentage) == "number" then
		robloxPlusDiscountPercentage = initialDiscountPercentage
	end

	if props.purchaseFlow ~= PurchaseFlow.RobuxUpsellV2 and props.purchaseFlow ~= PurchaseFlow.LargeRobuxUpsell then
		return nil
	end
	if FFlagEnableRobuxUpsellPlusButtonExperiment and props.promptState == PromptState.BlackbirdUpsellInProgress then
		return nil
	end

	local linksAllowed = isLinksAllowed()

	local imageUrl = props.productInfo.imageUrl
	if string.find(props.productInfo.imageUrl, "assetid=0") then
		imageUrl = nil
	end

	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		[Roact.Change.AbsoluteSize] = self.changeScreenSize,
		BackgroundTransparency = 1,
	}, {
		Prompt = Roact.createElement(RobuxUpsellOverlay, {
			screenSize = state.screenSize,
			virtualItemPrice = props.virtualItemPrice,

			requestType = props.requestType,

			promptState = props.promptState,
			purchaseFlow = props.purchaseFlow,
			purchaseError = props.purchaseError,
			economicRestrictionError = props.economicRestrictionError,

			useUpsellSuggestions = UpsellSuggestionsAPIMaxPackages > 1,
			upsellSuggestions = props.robuxSuggestions,
			selectedUpsellIndex = props.robuxPackageSelection,
			virtualItemBadgeType = props.virtualItemBadgeType,
			onUpsellSuggestionsSelected = function(p: number)
				props.onUpsellSuggestionsSelected(
					props.robuxSuggestions,
					p,
					props.virtualItemBadgeType,
					props.experimentVariant
				)
			end,

			useUnifiedProductPurchaseModal = self.props.isUserEligibleForUnifiedPurchaseFlow,
			purchaseAnalyticsMetadata = self.props.purchaseAnalyticsMetadata,
			cartPricingResponse = props.cartPricingResponse,
			collectibleItemId = props.collectibleItemId,
			isCartPricingLoading = props.isCartPricingLoading,
			onCartOfferAppliedChanged = self.fetchCartPricingForPurchasePrompt,
			postPurchaseActions = props.postPurchaseActions,
			setPostPurchaseActions = props.setPostPurchaseActions,
			onRobloxPlusButtonActivated = if isPlusPromotion then self.openRobloxPlusUpsell else nil,
			robloxPlusDiscountPercentage = robloxPlusDiscountPercentage,
			isMonthlyPrice = if FFlagLuaAppsEnablePromptVIPServerPurchase then props.productInfo.isMonthlyPrice else nil,

			robuxProviderId = props.robuxProductId,
			robuxProductId = props.productId,

			itemIcon = imageUrl,
			itemProductId = props.productInfo.productId,
			itemName = props.productInfo.name,
			itemRobuxCost = getPlayerPrice(
				props.productInfo,
				props.accountInfo.membershipType == 4,
				props.expectedPrice
			),
			iapRobuxAmount = props.robuxPurchaseAmount or 0,
			iapCostStr = props.price,
			beforeRobuxBalance = props.accountInfo.balance,

			isTestPurchase = props.isTestPurchase,
			isGamepadEnabled = props.isGamepadEnabled,
			isFromInExperienceShop = if FFlagSkipBuyDelayForExperienceShop then props.isFromInExperienceShop else nil,

			purchaseItem = props.purchaseItem,
			promptRobuxPurchase = props.promptRobuxPurchase,
			openRobuxStore = if self.props.isUserEligibleForUnifiedPurchaseFlow
				then self.navigateToBuyRobux
				else props.openRobuxStore,
			openTermsOfUse = linksAllowed and self.navigateToTermsOfUse or nil,
			openSecuritySettings = linksAllowed and props.openSecuritySettings or nil,
			dispatchFetchPurchaseWarning = props.dispatchFetchPurchaseWarning,
			endPurchase = props.completeRequest,

			onAnalyticEvent = props.onAnalyticEvent,

			humanoidModel = props.humanoidModel,
		}),

		ModalFix = Roact.createElement("ImageButton", {
			BackgroundTransparency = 0,
			Modal = true,
			Size = UDim2.new(0, 0, 0, 0),
		}),
		OnCoreGuiMenuOpened = Roact.createElement(ExternalEventConnection, {
			event = GuiService.MenuOpened,
			callback = function()
				if FFlagSetMenuOnPurchasePrompt and self.menuOpenedBySelf then
					self.menuOpenedBySelf = false
					return
				end
				props.completeRequest()
			end,
		}),
	})
end

function extended:render()
	local element = self:createElement()
	if FFlagSetMenuOnPurchasePrompt then
		if element ~= nil then
			self.menuOpenedBySelf = true
		end
		GuiService:SetMenuIsOpen(element ~= nil, "RobuxUpsellContainer")
	end

	if GetFFLagUseCoreScriptsRootProviderForUpsellModal() then
		return Roact.createElement(CoreScriptsRootProvider, {}, {
			FocusNavigationCoreScriptsWrapper = React.createElement(FocusRoot, {
				surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.CentralOverlay,
				isIsolated = true,
				isAutoFocusRoot = true,
			}, { RobuxUpsellContainer = element }),
		})
	end
	return element
end

local function fn(p)
	local navigation = Navigation.useNavigation()

	return Roact.createElement(
		extended,
		Cryo.Dictionary.join(p, { navigation = navigation })
	)
end

fn = connectToStore(function(data)
	local mockingPurchases = isMockingPurchases(data.promptRequest.requestType)

	local collectibleItemId = data.productInfo.collectibleItemId
	if type(collectibleItemId) ~= "string" or collectibleItemId == "" then
		local collectibleItemId2 = data.promptRequest.collectibleItemId
		if type(collectibleItemId2) == "string" and collectibleItemId2 ~= "" then
			collectibleItemId = collectibleItemId2
		else
			collectibleItemId = nil
		end
	end

	return {
		purchaseFlow = data.purchaseFlow,
		requestType = data.promptRequest.requestType,
		expectedPrice = data.promptRequest.expectedPrice,

		promptState = data.promptState,
		purchaseError = data.purchaseError,
		economicRestrictionError = data.economicRestrictionError,

		productInfo = data.productInfo,
		accountInfo = data.accountInfo,

		robuxSuggestions = data.robuxUpsellSuggestions.products,
		robuxPackageSelection = data.robuxUpsellSuggestions.selection,
		virtualItemBadgeType = data.robuxUpsellSuggestions.virtualItemBadgeType,
		experimentVariant = data.robuxUpsellSuggestions.experimentVariant,

		robuxProductId = SelectedRobuxPackage.getRobuxProductId(data),
		productId = SelectedRobuxPackage.getProductId(data),
		robuxPurchaseAmount = SelectedRobuxPackage.getRobuxPurchaseAmount(data),
		robuxAmountBeforeBonus = SelectedRobuxPackage.getRobuxAmountBeforeBonus(data),
		price = SelectedRobuxPackage.getPrice(data),

		isTestPurchase = mockingPurchases,
		isGamepadEnabled = data.gamepadEnabled,
		isFromInExperienceShop = if FFlagSkipBuyDelayForExperienceShop
			then data.productPayload and data.productPayload.isFromInExperienceShop
			else nil,

		humanoidModel = data.promptRequest.humanoidModel,
		isUserEligibleForUnifiedPurchaseFlow = data.isUserEligibleForUnifiedPurchaseFlow,
		purchaseAnalyticsMetadata = data.purchaseAnalyticsMetadata,
		purchaseFlowUUID = data.purchaseFlowUUID,
		virtualItemPrice = selectPrice(data),
		collectibleItemId = collectibleItemId,
		cartPricingResponse = selectCartPricingResponse(data),
		isCartPricingLoading = selectIsCartPricingFetching(data),
		postPurchaseActions = data.postPurchaseActions,
		productPayload = data.productPayload,
		robloxSubscriptionProducts = data.robloxSubscriptionProducts,
		onRobloxSubscriptionUpsellSuccess = if FFlagAddOnRobloxSubscriptionUpsellSuccessCallbackToUnifiedPurchaseModal and data.purchaseCallbacks
			then data.purchaseCallbacks.onRobloxSubscriptionUpsellSuccess
			else nil,
	}
end, function(callback)
	return {
		purchaseItem = function()
			return callback(purchaseItem())
		end,
		fetchCartPricing = function(p)
			return callback(fetchCartPricing(p))
		end,
		fetchInGameItemCartPricing = function(p)
			return callback(fetchInGameItemCartPricing(p))
		end,
		promptRobuxPurchase = function()
			return callback(launchRobuxUpsell())
		end,
		openRobuxStore = function()
			return callback(openRobuxStore())
		end,
		openSecuritySettings = function()
			return callback(openSecuritySettings())
		end,
		openTermsOfUse = function(navigation)
			return callback(openTermsOfUse(navigation))
		end,
		dispatchFetchPurchaseWarning = function()
			return callback(initiateUserPurchaseSettingsPrecheck())
		end,
		completeRequest = function()
			GuiService.SelectedCoreObject = nil
			return callback(completeRequest())
		end,
		retryPurchaseAfterUpsell = function()
			return callback(retryPurchaseAfterUpsell())
		end,
		setPromptState = function(promptState)
			return callback(SetPromptState(promptState))
		end,
		setWindowState = function(windowState)
			return callback(SetWindowState(windowState))
		end,
		onUpsellSuggestionsSelected = function(p, p2: number, p3: string, p4: string?)
			return callback(PromptNativeUpsellSuggestions(p, p2, p3, p4))
		end,
		onAnalyticEvent = function(a, b)
			return callback(sendEvent(a, b))
		end,
		setPostPurchaseActions = function(postPurchaseActions)
			callback(SetPostPurchaseActions(postPurchaseActions))
		end,
	}
end)(fn)

return fn