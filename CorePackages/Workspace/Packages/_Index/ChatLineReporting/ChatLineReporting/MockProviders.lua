local ChatLineReporting = script:FindFirstAncestor("ChatLineReporting")
local parent = ChatLineReporting.Parent
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local ProviderContainer = RoactUtils.Components.ProviderContainer
local Style = require(parent.Style)
local StyleProviderWithDefaultTheme = Style.StyleProviderWithDefaultTheme
local Localization = require(parent.Localization)
local LocalizationProvider = Localization.LocalizationProvider
local UIBlox = require(parent.UIBlox)
local LayerCollectorProvider = UIBlox.Core.Layout.LayerCollector.LayerCollectorProvider

local function MockProviders(props)
	local providers = {}

	table.insert(providers, {
		class = StyleProviderWithDefaultTheme,
		props = { withDarkTheme = true },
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

	table.insert(providers, {
		class = LayerCollectorProvider,
		props = {},
	})

	return React.createElement(ProviderContainer, { providers = providers }, props.children)
end

return MockProviders