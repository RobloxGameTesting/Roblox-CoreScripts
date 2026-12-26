local CoreGui = game:GetService("CoreGui")
local LocalizationService = game:GetService("LocalizationService")

local CancelSubscriptionApp = script:FindFirstAncestor("CancelSubscriptionApp")
local parent = CancelSubscriptionApp.Parent
local Rodux = require(parent.Rodux)
local ReactRoblox = require(parent.ReactRoblox)
local RoactRodux = require(parent.RoactRodux)
local React = require(parent.React)
local HttpRequest = require(parent.HttpRequest)
local DesignTokenProvider = require(parent.Style).DesignTokenProvider
local AppStyleProvider = require(parent.Style).AppStyleProvider
local LocalizationProvider = require(parent.Localization).LocalizationProvider
local Localization = require(parent.InExperienceLocales).Localization
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigableSurfaceRegistry = FocusNavigationUtils.FocusNavigableSurfaceRegistry
local Provider = FocusNavigableSurfaceRegistry.Provider

local Foundation = require(parent.Foundation)
local UIBlox = require(parent.UIBlox)
local SelectionCursorProvider = UIBlox.App.SelectionImage.SelectionCursorProvider
local CursorProvider = UIBlox.App.SelectionCursor.CursorProvider

local CancelSubscriptionReducer = require(CancelSubscriptionApp.Store.Reducers.CancelSubscriptionReducer)
local CancelSubscriptionApp2 = require(CancelSubscriptionApp.CancelSubscriptionApp)
local NetworkContext = require(parent.EconomyCommonCoreScriptHooks).NetworkContext
local FFlagLuaAppDefaultHttpRetry = require(parent.SharedFlags).FFlagLuaAppDefaultHttpRetry

local style = {
	themeName = "dark",
	fontName = "gotham",
}

local function createFocusNavigationService() -- 1 equivalent call inferred from this helper
	return ReactFocusNavigation.FocusNavigationService.new(ReactFocusNavigation.EngineInterface.CoreGui)
end

local function createNetworkImpl()
	return HttpRequest.config({
		requestFunction = function(p, p2, p3)
			local httpRbxApi = HttpRequest.requestFunctions.HttpRbxApi(p, p2, p3)
			return httpRbxApi
		end,
		maxRetryCount = if FFlagLuaAppDefaultHttpRetry
			then game:DefineFastInt("RenderCancelSubscriptionAppHttpRetryCount", 4)
			else nil,
	})
end

local function createStore() -- 1 equivalent call inferred from this helper
	return Rodux.Store.new(CancelSubscriptionReducer, nil, { Rodux.makeThunkMiddleware() })
end

local function renderCancelSubscriptionApp()
	local cancelSubscriptionApp = Instance.new("Folder")
	cancelSubscriptionApp.Name = "CancelSubscriptionApp"
	cancelSubscriptionApp.Parent = CoreGui
	local store = createStore() -- inferred equivalent call
	local networkImpl = createNetworkImpl()
	local focusNavigationService = createFocusNavigationService() -- inferred equivalent call

	local localizationProvider = React.createElement(
		LocalizationProvider,
		{
			localization = Localization.new(LocalizationService.RobloxLocaleId),
		},
		{
			StyleProvider = React.createElement(AppStyleProvider, { style = style }, {
				NetworkProvider = React.createElement(NetworkContext.Provider, { value = networkImpl }, {
					StoreProvider = React.createElement(RoactRodux.StoreProvider, { store = store }, {
						DesignTokenProvider = React.createElement(DesignTokenProvider, { tokenMappers = {} }, {
							CursorProvider = React.createElement(SelectionCursorProvider, {}, {
								NewCursorProvider = React.createElement(CursorProvider, {}, {
									FocusNavigationProvider = React.createElement(
										ReactFocusNavigation.FocusNavigationContext.Provider,
										{ value = focusNavigationService },
										{
											FocusNavigationRegistryProvider = React.createElement(Provider, nil, {
												CancelSubscriptionApp = React.createElement(CancelSubscriptionApp2),
											}),
										}
									),
								}),
							}),
						}),
					}),
				}),
			}),
		}
	)

	local element = React.createElement(
		Foundation.FoundationProvider,
		{ colorMode = Foundation.Enums.ColorMode.Dark },
		{ LocalizationProvider = localizationProvider }
	)

	local root = ReactRoblox.createRoot(cancelSubscriptionApp)
	root:render(element)
	return root
end

return renderCancelSubscriptionApp