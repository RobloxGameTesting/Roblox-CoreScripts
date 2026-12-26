local InlineRichText = script:FindFirstAncestor("InlineRichText")
local parent = InlineRichText.Parent
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local ProviderContainer = RoactUtils.Components.ProviderContainer
local Style = require(parent.Style)
local StyleProviderWithDefaultTheme = Style.StyleProviderWithDefaultTheme
local FoundationProvider = require(parent.Foundation).FoundationProvider
local Cryo = require(parent.Cryo)
local Rodux = require(parent.Rodux)
local RoactRodux = require(parent.RoactRodux)
local Localization = require(parent.Localization)
local LocalizationProvider = Localization.LocalizationProvider
local NavigationRodux = require(parent.NavigationRodux)

local v = { withUiModeSupport = false }

local function MockProviders(p)
	local union = Cryo.Dictionary.union(v, p)
	local providers = {}

	table.insert(providers, {
		class = FoundationProvider,
		props = {
			device = "Desktop",
			theme = union.themeName,
		},
	})

	table.insert(providers, {
		class = RoactRodux.StoreProvider,
		props = {
			store = Rodux.Store.new(
				function(resolve, _)
					return resolve
				end,
				{
					Navigation = { lockNavigationActions = false },
				},
				{
					Rodux.thunkMiddleware,
					NavigationRodux.Thunks.RNAdapterThunk.middleware(function(p)
						print(`[Mock Providers Debug] Navigating to {p.routeName} with detail {p.params.detail}`)
					end),
				}
			),
		},
	})

	table.insert(providers, {
		class = StyleProviderWithDefaultTheme,
		props = {
			withDarkTheme = union.themeName ~= "Light",
			withUiModeSupport = union.withUiModeSupport,
		},
	})

	table.insert(providers, {
		class = Style.DesignTokenProvider,
		props = { tokenMappers = {} },
	})

	table.insert(providers, {
		class = LocalizationProvider,
		props = {
			localization = {
				Format = function(_, p: string): string
					return p
				end,
			},
		},
	})

	return React.createElement(ProviderContainer, { providers = providers }, union.children)
end

return MockProviders