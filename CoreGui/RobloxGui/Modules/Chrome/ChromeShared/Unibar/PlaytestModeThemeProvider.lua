local CorePackages = game:GetService("CorePackages")

local React = require(CorePackages.Packages.React)
local UIBlox = require(CorePackages.Packages.UIBlox)
local Constants = UIBlox.App.Style.Constants
local Style = require(CorePackages.Workspace.Packages.Style)
local UiModeStyleProvider = Style.UiModeStyleProvider
local AppearanceContext = Style.AppearanceContext
local Foundation = require(CorePackages.Packages.Foundation)
local ColorMode = Foundation.Enums.ColorMode

local useIsPlaytestMode = require(script.Parent.Parent.Hooks.useIsPlaytestMode)

local function ThemeSwitcher(props)
	local appearance = React.useContext(AppearanceContext)

	React.useLayoutEffect(function()
		appearance.setTheme(props.themeName)
	end, { props.themeName, appearance })

	return React.createElement(React.Fragment, nil, props.children)
end

local function PlaytestModeThemeProvider(props)
	local isPlaytestMode = useIsPlaytestMode()
	local themeName = if isPlaytestMode then ColorMode.Light else ColorMode.Dark

	return React.createElement(UiModeStyleProvider, {
		style = {
			themeName = themeName,
			fontName = Constants.FontName.Gotham,
		},
	}, {
		ThemeSwitcher = React.createElement(ThemeSwitcher, { themeName = themeName }, props.children),
	})
end

return PlaytestModeThemeProvider