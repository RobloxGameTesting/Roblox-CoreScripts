local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local React = require(parent.React)
local Style = require(parent.Style)
local StyleProviderWithDefaultTheme = Style.StyleProviderWithDefaultTheme

return function(children, p)
	return React.createElement(StyleProviderWithDefaultTheme, {
		withUiModeSupport = if p then p.withUiModeSupport else false,
		withDarkTheme = not p or p.withDarkTheme,
	}, children)
end