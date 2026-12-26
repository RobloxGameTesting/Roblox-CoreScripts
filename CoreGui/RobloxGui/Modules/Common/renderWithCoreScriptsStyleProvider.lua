local CorePackages = game:GetService("CorePackages")
local React = require(CorePackages.Packages.React)
local Style = require(CorePackages.Workspace.Packages.Style)
local StyleProviderWithDefaultTheme = Style.StyleProviderWithDefaultTheme

return function(children, p)
	return React.createElement(StyleProviderWithDefaultTheme, {
		withUiModeSupport = if p then p.withUiModeSupport else false,
		withDarkTheme = not p or p.withDarkTheme,
	}, children)
end