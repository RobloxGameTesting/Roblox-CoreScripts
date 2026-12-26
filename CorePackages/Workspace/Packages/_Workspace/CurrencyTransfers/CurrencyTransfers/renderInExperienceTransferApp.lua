local CoreGui = game:GetService("CoreGui")
local LocalizationService = game:GetService("LocalizationService")

local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local parent = CurrencyTransfers.Parent
local ReactRoblox = require(parent.ReactRoblox)
local Rodux = require(parent.Rodux)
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

local InExperienceTransferApp = require(CurrencyTransfers.Components.InExperienceTransferApp)
local NetworkContext = require(parent.EconomyCommonCoreScriptHooks).NetworkContext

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
		maxRetryCount = game:DefineFastInt("InExperienceTransferMaxHttpRequestRetries", 2),
		maxWaitTime = game:DefineFastInt("InExperienceTransferMaxHttpRequestWaitTime", 1),
	})
end

local function renderInExperienceTransferApp()
	local inExperienceTransferApp = Instance.new("Folder")
	inExperienceTransferApp.Name = "InExperienceTransferApp"
	inExperienceTransferApp.Parent = CoreGui

	local networkImpl = createNetworkImpl()
	local focusNavigationService = createFocusNavigationService() -- inferred equivalent call

	local store = Rodux.Store.new(function(resolve)
		return resolve or {}
	end)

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
											FocusNavigationRegistryProvider = React.createElement(Provider, nil, {
												InExperienceTransferApp = React.createElement(InExperienceTransferApp),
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

	local root = ReactRoblox.createRoot(inExperienceTransferApp)
	root:render(element)
	return root
end

return renderInExperienceTransferApp