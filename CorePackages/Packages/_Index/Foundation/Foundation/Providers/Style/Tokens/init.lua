local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local RbxDesignFoundations = require(parent.RbxDesignFoundations)

local ColorMode = require(Foundation.Enums.ColorMode)
local DeprecatedTokenUtilities = require(script.DeprecatedTokenUtilities)
local Device = require(Foundation.Enums.Device)
local Flags = require(Foundation.Utility.Flags)
local ThemeName = require(Foundation.Enums.ThemeName)
local TokenProcessingUtilities = require(script.TokenProcessingUtilities)
local Types = require(Foundation.Components.Types)
local themeGenerators = require(script.themeGenerators)

local function getPlatformScale(p, value: number?) -- 1 equivalent call inferred from this helper
	if Flags.FoundationDisableTokenScaling then
		return 1
	end

	if value == nil then value = 1 end
	value = math.clamp(value, 0, math.huge)

	local v = if p == Device.Console then 1.5 else 1

	return v * value
end

local function applyTokenOverrides(tokens, items)
	for k, item in items do
		local tokenOverride = TokenProcessingUtilities.resolveTokenOverride(tokens, k, item)
		if tokenOverride ~= nil then
			TokenProcessingUtilities.setTokenValue(tokens, k, tokenOverride)
		end
	end

	return tokens
end

local function buildTokens(generator, platformScale: number, items)
	local result = generator(platformScale)

	local tokens = {
		Assets = result.Assets,
		Color = result.Color,
		Config = result.Config,
		DarkMode = result.DarkMode,
		Ease = result.Ease,
		LightMode = result.LightMode,
		Inverse = result.Inverse,
		Size = result.Size,
		Padding = result.Padding,
		Margin = result.Margin,
		Gap = result.Gap,
		Gutter = result.Gutter,
		Radius = result.Radius,
		Stroke = result.Stroke,
		LineHeight = result.LineHeight,
		FontSize = result.FontSize,
		FontWeight = result.FontWeight,
		Time = result.Time,
		Typography = result.Typography,
	}

	if items then
		applyTokenOverrides(tokens, items)
	end

	if Flags.FoundationRemoveDeprecatedSemanticTokens then
		tokens.Semantic = nil
	else
		tokens.Semantic = DeprecatedTokenUtilities.getDeprecatedSemanticTokens(tokens, platformScale)
	end

	return tokens
end

local dict = {}

local function getTokens(dark, desktop, value: number?, items, p)
	local platformScale = getPlatformScale(desktop or Device.Desktop, value) -- inferred equivalent call

	if Flags.FoundationShareTokenSets and items == nil then
		local v = p or ThemeName.Default
		local text = `{v}|{dark}|{platformScale}`
		local v2 = dict[text]
		if v2 == nil then
			v2 = buildTokens(themeGenerators.getGenerator(v, dark), platformScale, nil)
			dict[text] = v2
		end
		return v2
	end

	local generator = themeGenerators.getGenerator(p or ThemeName.Default, dark)

	return buildTokens(generator, platformScale, items)
end

return {
	getTokens = getTokens,
	defaultTokens = getTokens(ColorMode.Dark, Device.Desktop),
}