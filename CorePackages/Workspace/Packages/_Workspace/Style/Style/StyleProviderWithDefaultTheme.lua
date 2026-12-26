local Style = script:FindFirstAncestor("Style")
local parent = Style.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)

local UIBlox = require(parent.UIBlox)
local AppStyleProvider = UIBlox.App.Style.AppStyleProvider
local Constants = UIBlox.App.Style.Constants
local UiModeStyleProvider = require(Style.UiModeStyleProvider)

local Foundation = require(parent.Foundation)
local FoundationProvider = Foundation.FoundationProvider
local ColorMode = Foundation.Enums.ColorMode
local useTokens = Foundation.Hooks.useTokens

local v = {
	withUiModeSupport = true,
	withDarkTheme = true,
}

return function(p)
	local joined = Cryo.Dictionary.join(v, p)

	local hasConfig = useTokens().Config ~= nil

	local children = React.createElement(if p.withUiModeSupport then UiModeStyleProvider else AppStyleProvider, {
		style = {
			themeName = if joined.withDarkTheme then ColorMode.Dark else ColorMode.Light,
			fontName = Constants.FontName.Gotham,
		},
	}, joined.children)

	if not p.withUiModeSupport and not hasConfig then
		return React.createElement(FoundationProvider, {
			colorMode = if joined.withDarkTheme then ColorMode.Dark else ColorMode.Light,
		}, children)
	end

	return children
end