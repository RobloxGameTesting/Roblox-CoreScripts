local parent = script.Parent
local UIBlox = require(parent.UIBlox)
local StyleProviderWithDefaultTheme = require(script.StyleProviderWithDefaultTheme)
local FFlagAppNavBarPerItemThemeOverride = require(parent.SharedFlags).FFlagAppNavBarPerItemThemeOverride

local DesignTokens = require(script.DesignTokens)
local UiModeStyleProvider = require(script.UiModeStyleProvider)
local AppFoundationThemeName = require(script.AppFoundationThemeName)
local FFlagAppClassicThemeGreenButtonColors = require(script.FFlagAppClassicThemeGreenButtonColors)
local getClassicThemeTokenOverrides = require(script.getClassicThemeTokenOverrides)

return {
	AppStyleProvider = UIBlox.App.Style.AppStyleProvider,
	Colors = require(script.Colors),
	Constants = UIBlox.App.Style.Constants,
	Themes = {
		DarkTheme = UIBlox.App.Style.Themes.DarkTheme,
		LightTheme = UIBlox.App.Style.Themes.LightTheme,
	},
	DesignTokenProvider = DesignTokens.DesignTokenProvider,
	UiModeStyleProvider = UiModeStyleProvider,
	useDesignTokens = DesignTokens.useDesignTokens,
	mapTypographyVariantToFontEnum = DesignTokens.mapTypographyVariantToFontEnum,
	GetTextSize = require(script.Utils.GetTextSize),
	StyleProviderWithDefaultTheme = StyleProviderWithDefaultTheme,
	AppFoundationThemeName = AppFoundationThemeName,
	FFlagAppClassicThemeGreenButtonColors = FFlagAppClassicThemeGreenButtonColors,
	getClassicThemeTokenOverrides = getClassicThemeTokenOverrides,
	AppFonts = require(script.AppFonts),
	AppearanceContext = require(script.AppearanceContext),
	UiModeBrandThemeContext =
		if FFlagAppNavBarPerItemThemeOverride then require(script.UiModeBrandThemeContext) else nil,

	getSceneOverridesStore = require(script.getSceneOverridesStore),
	["jest.config"] = script["jest.config"],
}