local CoreGui = game:GetService("CoreGui")
local LocalizationService = game:GetService("LocalizationService")

local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent

local PurchasePromptDeps = require(parent.PurchasePromptDeps)
local LoggingProtocol = require(parent.LoggingProtocol)
local Roact = PurchasePromptDeps.Roact
local Rodux = PurchasePromptDeps.Rodux
local RoactRodux = PurchasePromptDeps.RoactRodux
local UIBlox = PurchasePromptDeps.UIBlox
local Provider = UIBlox.Style.Provider
local IAPExperience = require(parent.IAPExperience)
local LocaleProvider = IAPExperience.Locale.LocaleProvider
local ToastLite = require(parent.ToastLite)
local Toast = ToastLite.Components.Toast

local Reducer = require(PurchasePrompt.Reducers.Reducer)
local ABTest = require(PurchasePrompt.Services.ABTest)
local Network = require(PurchasePrompt.Services.Network)
local Analytics = require(PurchasePrompt.Services.Analytics)
local PlatformInterface = require(PurchasePrompt.Services.PlatformInterface)
local ExternalSettings = require(PurchasePrompt.Services.ExternalSettings)
local Thunk = require(PurchasePrompt.Thunk)

local EventConnections = require(script.Parent.Connection.EventConnections)
local LayoutValuesProvider = require(script.Parent.Connection.LayoutValuesProvider)
local provideRobloxLocale = require(script.Parent.Connection.provideRobloxLocale)
local PurchasePromptPolicy = require(PurchasePrompt.Components.Connection.PurchasePromptPolicy)

local ProductPurchaseContainer = require(script.Parent.ProductPurchase.ProductPurchaseContainer)
local RobuxUpsellContainer = require(script.Parent.RobuxUpsell.RobuxUpsellContainer)
local SubscriptionPurchaseContainer = require(script.Parent.SubscriptionPurchase.SubscriptionPurchaseContainer)
local renderWithCoreScriptsStyleProvider = require(script.Parent.Connection.renderWithCoreScriptsStyleProvider)
local FocusNavigationOptimizationTelemetry = require(PurchasePrompt.Events.FocusNavigationOptimizationTelemetry)
local selectionCursorProvider = require(parent.UIBlox).App.SelectionImage.SelectionCursorProvider
local ReactFocusNavigation = require(parent.ReactFocusNavigation)

local focusNavigationService = ReactFocusNavigation.FocusNavigationService.new(ReactFocusNavigation.EngineInterface.CoreGui)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigableSurfaceRegistry = FocusNavigationUtils.FocusNavigableSurfaceRegistry
local provider = FocusNavigableSurfaceRegistry.Provider
local FocusRoot = FocusNavigationUtils.FocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum

local GetFFlagEnableToastLiteRender = require(PurchasePrompt.Flags.GetFFlagEnableToastLiteRender)
local SharedFlags = require(parent.SharedFlags)
local FFlagAddCursorProviderToPurchasePromptApp = SharedFlags.FFlagAddCursorProviderToPurchasePromptApp
local FFlagPurchasePromptSubtitleForTimedOptions = SharedFlags.FFlagPurchasePromptSubtitleForTimedOptions

local RequestType = require(PurchasePrompt.Enums.RequestType)
local PromptState = require(PurchasePrompt.Enums.PromptState)

local optimizationEnabled = game:DefineFastFlag("PurchasePromptAppConditionalFocusNavigation", false)

local defineFastFlag = game:DefineFastFlag("PurchasePromptAppTrackRenderPerformance", false)

local PurchasePromptApp = Roact.Component:extend("PurchasePromptApp")

function PurchasePromptApp:init()
	local externalSettings = ExternalSettings.new()

	self.state = {
		isTenFootInterface = externalSettings.isTenFootInterface(),
	}

	self.renderCount = 0
	self.lastRenderTime = 0
end

function PurchasePromptApp:hasAnyActivePrompt(): boolean
	if not optimizationEnabled then
		return true
	end

	if not self.props.store then
		return false
	end

	local state = self.props.store:getState()
	local promptState = state.promptState
	local requestType = state.promptRequest.requestType

	return not (promptState == PromptState.None and requestType == RequestType.None)
end

function PurchasePromptApp:trackRenderPerformance()
	if not defineFastFlag then
		return
	end

	self.renderCount += 1
	local now = tick()
	local elapsed = now - self.lastRenderTime

	if self.renderCount > 1 then
		local scaledElapsed = elapsed * 1000
		LoggingProtocol.default:logRobloxTelemetryStat(
			FocusNavigationOptimizationTelemetry.RerenderTimingStat,
			scaledElapsed,
			{ optimizationEnabled = tostring(optimizationEnabled) }
		)
	end
	self.lastRenderTime = now
end

function PurchasePromptApp:renderWithStyle(p)
	return renderWithCoreScriptsStyleProvider(p)
end

function PurchasePromptApp:render()
	return provideRobloxLocale(function()
		local children = {
			LocaleProvider = Roact.createElement(LocaleProvider, {
				locale = LocalizationService.RobloxLocaleId,
			}, {
				ProductPurchaseContainer = Roact.createElement(ProductPurchaseContainer, {
					subtitleView = if FFlagPurchasePromptSubtitleForTimedOptions then self.props.subtitleView else nil,
					network = self.props.network,
				}),
				RobuxUpsellContainer = Roact.createElement(RobuxUpsellContainer, {
					network = self.props.network,
				}),
				SubscriptionPurchaseContainer = Roact.createElement(SubscriptionPurchaseContainer),
			}),
			EventConnections = Roact.createElement(EventConnections),
			Toast = if GetFFlagEnableToastLiteRender() then Roact.createElement(Toast) else nil,
		}

		local anyActivePrompt = FFlagAddCursorProviderToPurchasePromptApp and self:hasAnyActivePrompt()
		local children2 = Roact.createElement("Folder", nil, children)

		if anyActivePrompt then
			self:trackRenderPerformance()

			children2 = {
				CursorProvider = Roact.createElement(selectionCursorProvider, {}, {
					FocusNavigationProvider = Roact.createElement(
						ReactFocusNavigation.FocusNavigationContext.Provider,
						{ value = focusNavigationService },
						{
							FocusNavigationRegistryProvider = Roact.createElement(provider, nil, {
								FocusNavigationCoreScriptsWrapper = Roact.createElement(FocusRoot, {
									surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.CentralOverlay,
									isIsolated = true,
									isAutoFocusRoot = true,
								}, children2),
							}),
						}
					),
				}),
			}
		end

		return Roact.createElement(RoactRodux.StoreProvider, { store = self.props.store }, {
			StyleProvider = self:renderWithStyle({
				LayoutValuesProvider = Roact.createElement(
					LayoutValuesProvider,
					{ isTenFootInterface = self.state.isTenFootInterface },
					{
						PolicyProvider = Roact.createElement(PurchasePromptPolicy.Provider, {
							policy = { PurchasePromptPolicy.Mapper },
						}, children2),
					}
				),
			}),
		})
	end)
end

return PurchasePromptApp