local CoreGui = game:GetService("CoreGui")
local LocalizationService = game:GetService("LocalizationService")

local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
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
local UIBlox = require(parent.UIBlox)
local SelectionCursorProvider = UIBlox.App.SelectionImage.SelectionCursorProvider
local CursorProvider = UIBlox.App.SelectionCursor.CursorProvider
local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local universalAppPolicy = UniversalAppPolicy.UniversalAppPolicy
local AppFeaturePolicies = UniversalAppPolicy.AppFeaturePolicies

local BulkPurchaseApp2 = require(BulkPurchaseApp.BulkPurchaseApp)
local BulkPurchaseReducer = require(BulkPurchaseApp.Store.Reducers.BulkPurchaseReducer)
local NetworkContext = require(parent.EconomyCommonCoreScriptHooks).NetworkContext

local FFlagAXAddPlusUpsellToBulkPurchase = require(BulkPurchaseApp.Flags.FFlagAXAddPlusUpsellToBulkPurchase)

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
		maxRetryCount = game:DefineFastInt("BulkPurchaseMaxHttpRequestRetries", 2),
		maxWaitTime = game:DefineFastInt("BulkPurchaseMaxHttpRequestWaitTime", 1),
	})
end

local function createStore() -- 1 equivalent call inferred from this helper
	return Rodux.Store.new(BulkPurchaseReducer, nil, { Rodux.makeThunkMiddleware() })
end

local function renderBulkPurchaseApp()
	local bulkPurchaseApp = Instance.new("Folder")
	bulkPurchaseApp.Name = "BulkPurchaseApp"
	bulkPurchaseApp.Parent = CoreGui
	local store = createStore() -- inferred equivalent call
	local networkImpl = createNetworkImpl()
	local focusNavigationService = createFocusNavigationService() -- inferred equivalent call

	local element = React.createElement(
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
											FocusNavigationRegistryProvider = React.createElement(
												Provider,
												nil,
												if FFlagAXAddPlusUpsellToBulkPurchase then {
													PolicyProvider = React.createElement(universalAppPolicy.Provider, {
														policy = { AppFeaturePolicies },
													}, {
														BulkPurchaseApp = React.createElement(BulkPurchaseApp2),
													}),
												} else {
													BulkPurchaseApp = React.createElement(BulkPurchaseApp2),
												}
											),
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

	local root = ReactRoblox.createRoot(bulkPurchaseApp)
	root:render(element)
	return root
end

return renderBulkPurchaseApp