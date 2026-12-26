local script2 = script
local parent = script2.Parent
local PurchasePromptDeps = require(parent.PurchasePromptDeps)
local PurchasePromptLite = require(parent.PurchasePromptLite)
local RunService = game:GetService("RunService")
local SharedFlags = require(parent.SharedFlags)

local Roact = PurchasePromptDeps.Roact
local Rodux = PurchasePromptDeps.Rodux

local CoreGui = game:GetService("CoreGui")
local PurchasePromptApp = require(script.Components.PurchasePromptApp)
local Reducer = require(script2.Reducers.Reducer)
local ABTest = require(script2.Services.ABTest)
local Network = require(script2.Services.Network)
local Analytics = require(script2.Services.Analytics)
local PlatformInterface = require(script2.Services.PlatformInterface)
local ExternalSettings = require(script2.Services.ExternalSettings)
local PublicBindables = require(script2.Services.PublicBindables)
local Thunk = require(script2.Thunk)
local initiateAvatarCreationFeePurchase2 = require(script2.Thunks.initiateAvatarCreationFeePurchase)
local UnifiedPurchasePrompt = require(script2.Components.UnifiedPurchasePrompt)
local dispatchPurchaseForProductPayload = require(script2.Utils.dispatchPurchaseForProductPayload)
local SetProductPayload = require(script2.Actions.SetProductPayload)
local SetPurchaseAnalyticsMetadata = require(script2.Actions.SetPurchaseAnalyticsMetadata)

local FFlagAXSupportRentalPurchaseInUnifiedProductPurchaseFlow = require(script2.Parent.SharedFlags).FFlagAXSupportRentalPurchaseInUnifiedProductPurchaseFlow
local EngineFeatureEnablePurchasePayload = SharedFlags.EngineFeatureEnablePurchasePayload
local FFlagSkipBuyDelayForExperienceShop = require(script2.Flags.FFlagSkipBuyDelayForExperienceShop)
local types = require(script2.types)

local FFlagPurchasePromptSubtitleForTimedOptions = require(script2.Parent.SharedFlags).FFlagPurchasePromptSubtitleForTimedOptions
local FFlagAXMISWithBlackbird = SharedFlags.FFlagAXMISWithBlackbird
local FFlagKeepSideSheetOpenBesideMenu = SharedFlags.FFlagKeepSideSheetOpenBesideMenu

local WindowState = require(script2.Enums.WindowState)
local PromptState = require(script2.Enums.PromptState)
local PublishAssetAnalytics = require(script2.Utils.PublishAssetAnalytics)

local result
local store

local network

local bindableEvent = Instance.new("BindableEvent")
local bindableEvent2 = Instance.new("BindableEvent")

local function createStore()
	local abTest = ABTest.new()
	network = Network.new()

	local analytics = Analytics.new()
	local platformInterface = PlatformInterface.new()
	local externalSettings = ExternalSettings.new()

	local publicBindables = PublicBindables.new({ windowStateChangedBindable = bindableEvent })

	store = Rodux.Store.new(Reducer, {}, {
		Thunk.middleware({
			[ABTest] = abTest,
			[Network] = network,
			[Analytics] = analytics,
			[PlatformInterface] = platformInterface,
			[ExternalSettings] = externalSettings,
			[PublicBindables] = publicBindables,
		}),
	})

	store.changed:connect(function(data, data2)
		if data2.windowState ~= data.windowState then
			bindableEvent:Fire({
				isShown = data.windowState == WindowState.Shown,
				hasCompletedPurchase = data.hasCompletedPurchase,
			})
		end

		if data2.promptState ~= data.promptState and data.promptState == PromptState.None then
			bindableEvent2:Fire()
		end

		if not data2.hasCompletedPurchase and data.hasCompletedPurchase then
			PurchasePromptLite.Events.firePurchaseCompleted()
		end
	end)
end

local function mountPurchasePrompt()
	if RunService:IsStudio() and RunService:IsEdit() or result then
		return nil
	end

	createStore()

	local props = {
		AutoLocalize = false,
		IgnoreGuiInset = true,
	}

	props.DisplayOrder = 10
	if FFlagKeepSideSheetOpenBesideMenu then
		props.DisplayOrder = require(parent.InExperienceSideSheetStore.Constants).PurchasePromptDisplayOrder
	end

	local element = Roact.createElement("ScreenGui", props, {
		Roact.createElement(PurchasePromptApp, {
			store = store,
			network = network,
		}),
	})

	result = Roact.mount(element, CoreGui, "PurchasePromptApp")

	return result
end

local function initiateAvatarCreationFeePurchase(player, p, p2, p3)
	if not store then
		error("initiateAvatarCreationFeePurchase cannot be called when the PurchasePrompt has not been mounted")
	end

	store:dispatch(initiateAvatarCreationFeePurchase2(player, p, p2, p3))
end

local function initiatePurchaseForProductPayload(player, p)
	if not store then
		warn("initiatePurchaseForProductPayload called before mountPurchasePrompt; ignoring.")
		return
	end

	if EngineFeatureEnablePurchasePayload or FFlagSkipBuyDelayForExperienceShop then
		store:dispatch(SetProductPayload(player))
	end

	if p then
		store:dispatch(SetPurchaseAnalyticsMetadata({
			surface = p.surface,
			productUniverseId = p.productUniverseId,
		}))
	end

	dispatchPurchaseForProductPayload(function(p)
		store:dispatch(p)
	end, player, nil, false)
end

local function UnifiedPurchasePromptContainer(props)
	createStore()

	return Roact.createElement(UnifiedPurchasePrompt, {
		store = store,
		network = network,
		productPayload = props.productPayload,
		purchaseCallbacks = props.purchaseCallbacks,
		postPurchaseActions = props.postPurchaseActions,
		purchaseAnalyticsMetadata = props.purchaseAnalyticsMetadata,
		purchaseOptions =
			if FFlagAXSupportRentalPurchaseInUnifiedProductPurchaseFlow then props.purchaseOptions else nil,

		subtitleView = if FFlagPurchasePromptSubtitleForTimedOptions then props.subtitleView else nil,
	})
end

return {
	mountPurchasePrompt = mountPurchasePrompt,
	initiateAvatarCreationFeePurchase = initiateAvatarCreationFeePurchase,
	initiatePurchaseForProductPayload = initiatePurchaseForProductPayload,
	windowStateChangedEvent = bindableEvent.Event,

	promptStateSetToNoneEvent = bindableEvent2.Event,
	Utils = if FFlagAXMISWithBlackbird
		then {
			getBlackbirdUpsellBannerProductInfo = require(script2.Utils.getBlackbirdUpsellBannerProductInfo),
		}
		else {},
	PublishAssetAnalytics = PublishAssetAnalytics,
	UnifiedPurchasePromptContainer = UnifiedPurchasePromptContainer,
	launchRobuxPackagePurchase = require(script2.launchRobuxPackagePurchase),

	["jest.config"] = script["jest.config"],
	["jest.main.config"] = script["jest.main.config"],
	["jest.mockDataModel.config"] = script["jest.mockDataModel.config"],
}