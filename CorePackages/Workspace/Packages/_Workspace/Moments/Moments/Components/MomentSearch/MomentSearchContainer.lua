local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local MomentSearchView = require(script.Parent.MomentSearchView)
local useMomentSearchViewModel = require(script.Parent.useMomentSearchViewModel)

local function MomentSearchContainer(p)
	local momentSearchViewModel = useMomentSearchViewModel(p)
	local preferences = Foundation.Hooks.usePreferences()
	local tokens = Foundation.Hooks.useTokens()

	return React.createElement(Foundation.View, { tag = "size-full" }, {
		Theme = React.createElement(Foundation.FoundationProvider, {
			colorMode = Foundation.Enums.ColorMode.Dark,
			preferences = {
				preferredTextSize = preferences.preferredTextSize,
				preferredTransparency = preferences.preferredTransparency,
				reducedMotion = preferences.reducedMotion,
				scale = tokens.Config.UI.Scale,
			},
		}, {
			Search = React.createElement(MomentSearchView, momentSearchViewModel),
		}),
	})
end

return MomentSearchContainer