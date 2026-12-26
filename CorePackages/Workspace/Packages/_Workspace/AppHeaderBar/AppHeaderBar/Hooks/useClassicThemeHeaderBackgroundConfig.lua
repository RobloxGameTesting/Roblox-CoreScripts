local parent = script.Parent.Parent
local parent2 = parent.Parent

local Foundation = require(parent2.Foundation)
local FoundationCloudAssets = require(parent2.FoundationCloudAssets)
local React = require(parent2.React)
local Style = require(parent2.Style)

local AppHeaderBarClassicThemeBackground = require(script.Parent.Parent.Components.AppHeaderBarClassicThemeBackground)

local SharedFlags = require(parent2.SharedFlags)
local FFlagAppNavBarPerItemThemeOverride = SharedFlags.FFlagAppNavBarPerItemThemeOverride
local FFlagThemeAssetsFromTokens = SharedFlags.FFlagThemeAssetsFromTokens
local FFlagClassicThemeHeaderGradientFromTokens = require(parent.Flags.FFlagClassicThemeHeaderGradientFromTokens)

local uiModeBrandThemeContext = if FFlagThemeAssetsFromTokens then nil else Style.UiModeBrandThemeContext
local useTokens = Foundation.Hooks.useTokens

local dict

if FFlagThemeAssetsFromTokens then
	dict = nil
else
	dict = {
		Classic_light = {
			centerImage = "rbxasset://textures/ui/LuaApp/graphic/starburst_center_classic_light.png",
			gradientColor = if FFlagClassicThemeHeaderGradientFromTokens then nil else Color3.fromHex("#CDECFF"),
		},
		Classic_dark = {
			centerImage = "rbxasset://textures/ui/LuaApp/graphic/starburst_center_classic_dark.png",
			gradientColor = if FFlagClassicThemeHeaderGradientFromTokens then nil else Color3.fromHex("#042349"),
		},
	}
end
local function useClassicThemeHeaderBackgroundConfig()
	if FFlagAppNavBarPerItemThemeOverride then
		if FFlagThemeAssetsFromTokens then
			local tokens = useTokens()
			local centerImage = tokens.Assets.TopBar.CenterImage

			local color3 =
				if FFlagClassicThemeHeaderGradientFromTokens then nil else tokens.Color.Common.NavigationBar.Color3

			return React.useMemo(function()
				local asset = if centerImage then FoundationCloudAssets.Assets[centerImage] else nil
				if asset then
					return { centerImage = asset.assetId, gradientColor = color3 }
				end
				return nil
			end, { centerImage, color3 })
		end
		local appearance = React.useContext(Style.AppearanceContext)
		local theme = appearance.theme:lower()

		local uiModeBrandTheme = React.useContext(uiModeBrandThemeContext)
		local foundationThemeName = uiModeBrandTheme.foundationThemeName

		return dict[`{foundationThemeName}_{theme}`]
	end

	return nil
end

return useClassicThemeHeaderBackgroundConfig