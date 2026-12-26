local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local getTextSizeOffset = require(parent3.Utility.getTextSizeOffset)

local parent4 = parent3.Parent
local React = require(parent4.React)
local Roact = require(parent4.Roact)
local Cryo = require(parent4.Cryo)

local Foundation = require(parent4.Foundation)
local FoundationProvider = Foundation.FoundationProvider

local useTokens = Foundation.Hooks.useTokens
local LuauPolyfill = require(parent4.LuauPolyfill)
local Object = LuauPolyfill.Object

local getThemeFromName = require(parent.Themes.getThemeFromName)
local getFontFromName = require(parent.Fonts.getFontFromName)
local Constants = require(parent.Constants)
local StyleTypes = require(script.Parent.StyleTypes)
local Tokens = require(script.Parent.Tokens)
local StyleContext = require(parent3.Core.Style.StyleContext)
local Logger = require(parent3.Logger)
local UIBloxConfig = require(parent3.UIBloxConfig)

local getTokens = Tokens.getTokens
local getFoundationTokens = Tokens.getFoundationTokens
local Mappers = Tokens.Mappers
local foundationSurfaceTokensDiffer = require(script.Parent.foundationSurfaceTokensDiffer)

local themes = {}
themes.dark = Foundation.Enums.Theme.Dark
themes.light = Foundation.Enums.Theme.Light

local v = {
	themeName = Constants.DefaultThemeName,
	fontName = Constants.DefaultFontName,
	deviceType = Constants.DefaultDeviceType,
	settings = Constants.DefaultSettings,
}

local function deriveStyle(deviceType, state, scale: number?, tokens)
	local hasConfig = tokens.Config ~= nil
	local tokens2 = getTokens(deviceType, state, scale)
	local foundationTokens = getFoundationTokens(deviceType, state)

	local v = if hasConfig then Cryo.Dictionary.join(foundationTokens, tokens) else foundationTokens

	tokens2 = Mappers.mapColorTokensToFoundation(tokens2, v)

	local theme = Mappers.mapThemeToFoundation(
		getThemeFromName(state),
		if hasConfig then tokens else foundationTokens
	)

	local tokens3 = Mappers.addFoundationFlatKeys(
		tokens2,
		if hasConfig then tokens else foundationTokens
	)
	return { tokens = tokens3, theme = theme, foundationTokens = foundationTokens }
end

local object = setmetatable({}, { __mode = "k" })
local v2 = {}

local function getSharedDerivedStyle(deviceType, state, scale: number?, tokens)
	local key = if tokens.Config ~= nil then tokens else v2
	local v = object[key]
	if v == nil then
		v = {}
		object[key] = v
	end
	local text = `{state}|{deviceType}|{scale}`
	local sharedDerivedStyle = v[text]
	if sharedDerivedStyle == nil then
		sharedDerivedStyle = deriveStyle(deviceType, state, scale, tokens)
		v[text] = sharedDerivedStyle
	end
	return sharedDerivedStyle
end

local function AppStyleProvider(props)
	local result = Object.assign({}, v, props.style)
	local state, setState = React.useState(result.themeName)
	local scale = result.settings and result.settings.scale
	local textSizeOffset, setTextSizeOffset = React.useState(0)
	local tokens = useTokens()
	local hasConfig = tokens.Config ~= nil

	local style
	if UIBloxConfig.shareDerivedStyleTokens then
		style = getSharedDerivedStyle(result.deviceType, state, scale, tokens)
	else
		style = deriveStyle(result.deviceType, state, scale, tokens)
	end
	local foundationTokens = style.foundationTokens
	local theme = style.theme
	local styleTokens = style.tokens

	local style2 = {
		Font = getFontFromName(result.fontName, styleTokens),
		Theme = theme,
		Tokens = styleTokens,
		Settings = if result.settings
			then {
				PreferredTransparency = result.settings.preferredTransparency,
				ReducedMotion = result.settings.reducedMotion,
				PreferredTextSize = result.settings.preferredTextSize,
				Scale = result.settings.scale,
			}
			else Constants.DefaultSettings,
	}

	local ref = React.useRef(false)
	React.useEffect(function()
		ref.current = true
		setState(result.themeName)
		return function()
			ref.current = false
		end
	end, { ref, result.themeName, setState })

	React.useEffect(function()
		local textSizeOffset, v = getTextSizeOffset(styleTokens.Typography.BodyLarge.Font)
		if textSizeOffset then
			setTextSizeOffset(v)
		end
	end, { result.settings.preferredTextSize })

	local updateTheme = React.useCallback(function(_, p)
		if ref.current then
			setState(p)
		end
	end, { ref, setState })

	local themeName = React.useMemo(function()
		if state:lower() == Constants.ThemeName.Dark:lower() then
			return Constants.ThemeName.Dark
		elseif state:lower() == Constants.ThemeName.Light:lower() then
			return Constants.ThemeName.Light
		end
		return Constants.DefaultThemeName
	end, { state })

	local children = React.createElement(
		StyleContext.Provider,
		{
			value = {
				style = style2,
				updateTheme = updateTheme,
				derivedValues = { textSizeOffset = textSizeOffset },
				styleMetadata = {
					ThemeName = themeName,
					HasSurfaceOverrides =
						if hasConfig then foundationSurfaceTokensDiffer(foundationTokens, tokens) else false,
				},
			},
		},
		Roact.oneChild(props.children)
	)

	if not hasConfig then
		if _G.ENVIRONMENT ~= "PRODUCTION" and (_G.ENVIRONMENT == "DEVELOPMENT" or _G.__DEV__) then
			local parent = script.Parent.Parent.Parent
			local packages = parent:FindFirstAncestor("Packages") or parent:FindFirstAncestor("CorePackages")

			local success
			if packages and packages:FindFirstChild("Dev") and packages.Dev:FindFirstChild("JestGlobals") then
				success = pcall(require, packages.Dev.JestGlobals)
			else
				success = false
			end

			if not success then
				Logger:warning(
					debug.traceback(
						"FoundationProvider not found. Please ensure that the FoundationProvider is present in the component tree."
					)
				)
			end
		end

		return React.createElement(FoundationProvider, {
			theme = themes[state:lower()],
			device = result.deviceType,
			preferences = result.settings,
		}, children)
	end
	return children
end

return AppStyleProvider