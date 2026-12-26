local InExperienceIntervention = script:FindFirstAncestor("InExperienceIntervention")
local parent = InExperienceIntervention.Parent
local UIBlox = require(parent.UIBlox)
local RobloxAppUIBloxConfig = require(parent.Dev.RobloxAppUIBloxConfig)

UIBlox.init(RobloxAppUIBloxConfig)

local React = require(parent.React)
local Roact = require(parent.Roact)
local Cryo = require(parent.Cryo)

local RoactUtils = require(parent.RoactUtils)
local ProviderContainer = RoactUtils.Components.ProviderContainer
local Style = require(parent.Style)
local StyleProviderWithDefaultTheme = Style.StyleProviderWithDefaultTheme
local Localization = require(parent.Localization)
local LocalizationProvider = Localization.LocalizationProvider
local FoundationProvider = require(parent.Foundation).FoundationProvider
local LayerCollectorProvider = UIBlox.Core.Layout.LayerCollector.LayerCollectorProvider
local Signal = require(parent.AppCommonLib).Signal

local function MockProviders(props)
	local providers = {}

	table.insert(providers, {
		class = FoundationProvider,
		props = {},
	})

	table.insert(providers, {
		class = StyleProviderWithDefaultTheme,
		props = {
			withDarkTheme = true,
			withUiModeSupport = false,
		},
	})

	table.insert(providers, {
		class = LocalizationProvider,
		props = {
			localization = {
				Format = function(_, p: string): string
					return p
				end,
				changed = Signal.new(),
			},
		},
	})

	table.insert(providers, {
		class = LayerCollectorProvider,
		props = {},
	})

	return React.createElement(ProviderContainer, { providers = providers }, props.children)
end

return {
	roact = Roact,
	mapStory = function(props)
		return function(p)
			local definitionProps = p and p.definition and p.definition.props or {}

			return Roact.createElement(MockProviders, {}, {
				story = Roact.createElement(props, Cryo.Dictionary.union(definitionProps, p)),
			})
		end
	end,
}