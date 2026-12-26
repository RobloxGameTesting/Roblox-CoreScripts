local LocalizationService = game:GetService("LocalizationService")

local InterstitialAdPlayer = script:FindFirstAncestor("InterstitialAdPlayer")
local parent = InterstitialAdPlayer.Parent

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local InExperienceLocales = require(parent.InExperienceLocales)
local Localization = require(parent.Localization)
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)

local function Providers(props)
	local localization = React.useState(function()
		return InExperienceLocales.Localization.new(LocalizationService.RobloxLocaleId)
	end)
	local value = React.useState(function()
		return ReactFocusNavigation.FocusNavigationService.new(ReactFocusNavigation.EngineInterface.CoreGui)
	end)
	React.useEffect(function()
		return function()
			value:teardown()
		end
	end, { value })

	return React.createElement(Localization.LocalizationProvider, { localization = localization }, {
		FocusNavigation = React.createElement(ReactFocusNavigation.FocusNavigationContext.Provider, {
			value = value,
		}, {
			Surfaces = React.createElement(
				FocusNavigationUtils.FocusNavigableSurfaceRegistry.Provider,
				nil,
				props.children
			),
		}),
	})
end

return Providers