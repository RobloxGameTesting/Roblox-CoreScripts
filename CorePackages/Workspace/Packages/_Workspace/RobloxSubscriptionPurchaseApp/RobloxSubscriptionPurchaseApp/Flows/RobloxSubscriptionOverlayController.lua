local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent

local LocalizationService = game:GetService("LocalizationService")

local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local SignalsReact = require(parent.SignalsReact)
local Style = require(parent.Style)
local RoactRodux = require(parent.RoactRodux)
local Rodux = require(parent.Rodux)
local useSelectedTheme = require(parent.RoactUtils).Hooks.useSelectedTheme
local StyleProviderWithDefaultTheme = Style.StyleProviderWithDefaultTheme
local Foundation = require(parent.Foundation)
local FoundationProvider = Foundation.FoundationProvider
local UIBlox = require(parent.UIBlox)
local SelectionCursorProvider = UIBlox.App.SelectionImage.SelectionCursorProvider
local CursorProvider = UIBlox.App.SelectionCursor.CursorProvider

local Localization = require(parent.AppLocales).Localization
local Localization2 = require(parent.Localization)
local LocalizationProvider = Localization2.LocalizationProvider

local providerContainer = require(parent.RoactUtils).Components.ProviderContainer

local RobloxSubscriptionContainer = require(RobloxSubscriptionPurchaseApp.Components.RobloxSubscriptionContainer)
local RobloxSubscriptionStore = require(RobloxSubscriptionPurchaseApp.Store.RobloxSubscriptionStore)
local FFlagSubscriptionPurchaseFollowsAppTheme = require(parent.SharedFlags).FFlagSubscriptionPurchaseFollowsAppTheme
local FFlagAppClassicThemeGreenButtonColors = Style.FFlagAppClassicThemeGreenButtonColors

local fn

local list = { Rodux.thunkMiddleware }

local function close()
	if fn then
		fn()
		fn = nil
	end
end

local function ThemedOverlay(props)
	local selectedTheme = useSelectedTheme()

	local themeName
	if FFlagSubscriptionPurchaseFollowsAppTheme then
		themeName = SignalsReact.useSignalState(Style.AppFoundationThemeName.getAppFoundationThemeName)
	end

	local store = React.useMemo(function()
		return Rodux.Store.new(Rodux.combineReducers({}), nil, list)
	end, {})

	local providers = React.useMemo(function()
		local list = {}
		table.insert(list, {
			class = RoactRodux.StoreProvider,
			props = { store = store },
		})
		table.insert(list, {
			class = StyleProviderWithDefaultTheme,
			props = { withDarkTheme = selectedTheme ~= "light", withUiModeSupport = false },
		})
		table.insert(list, {
			class = LocalizationProvider,
			props = { localization = Localization.new(LocalizationService.RobloxLocaleId) },
		})
		table.insert(list, {
			class = SelectionCursorProvider,
			props = {},
		})
		table.insert(list, {
			class = CursorProvider,
			props = {},
		})
		return list
	end, { selectedTheme, store })

	local colorMode = selectedTheme == "light" and "Light" or "Dark"

	local classicThemeTokenOverrides
	if FFlagSubscriptionPurchaseFollowsAppTheme and FFlagAppClassicThemeGreenButtonColors then
		classicThemeTokenOverrides = Style.getClassicThemeTokenOverrides(themeName, colorMode)
	end

	return React.createElement(FoundationProvider, {
		colorMode = colorMode,
		themeName = themeName,
		tokenOverrides = classicThemeTokenOverrides,
	}, {
		Providers = React.createElement(providerContainer, { providers = providers }, {
			Sheet = React.createElement(RobloxSubscriptionContainer, {
				title = props.params and props.params.title or nil,
				message = props.params and props.params.message or nil,
				onClose = props.onClose,
			}),
		}),
	})
end

local function render(params)
	local robloxSubscriptionStore = RobloxSubscriptionStore.get()
	robloxSubscriptionStore.triggerUnmountUI()

	local folder = Instance.new("Folder")
	folder.Name = "RobloxSubscriptionPurchaseOverlay"
	folder.Parent = game:GetService("CoreGui")

	local root = ReactRoblox.createRoot(folder)
	root:render(React.createElement(ThemedOverlay, {
		params = params,
		onClose = close,
	}))

	local function cleanup()
		root:unmount()
		folder:Destroy()
	end

	fn = cleanup
	robloxSubscriptionStore.setOnUnmountUI(cleanup)

	return cleanup
end

return {
	render = render,
	close = close,
}