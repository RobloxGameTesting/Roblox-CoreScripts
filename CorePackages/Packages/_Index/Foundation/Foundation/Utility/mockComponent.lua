local Foundation = script:FindFirstAncestor("Foundation")
local React = require(Foundation.Parent.React)

local ColorMode = require(Foundation.Enums.ColorMode)

local ProvidersFoundation = require(Foundation.Providers.Foundation)
local PreferencesProvider = require(Foundation.Providers.Preferences.PreferencesProvider)
local View = require(Foundation.Components.View)

return function(children, preferences, colorMode)
	return React.createElement(ProvidersFoundation, {
		colorMode = colorMode or ColorMode.Dark,
		preferences = preferences,
	}, {
		Content = React.createElement(View, { Size = UDim2.fromScale(1, 1) }, children),
	})
end