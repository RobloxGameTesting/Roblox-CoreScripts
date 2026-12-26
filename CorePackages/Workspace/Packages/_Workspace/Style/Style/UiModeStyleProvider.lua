local Style = script:FindFirstAncestor("Style")
local UserGameSettings = UserSettings():GetService("UserGameSettings")
local parent = Style.Parent
local Cryo = require(parent.Cryo)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local useDeviceType = require(parent.RobloxAppHooks).useDeviceType
local AppearanceContext = require(script.Parent.AppearanceContext)
local SceneOverridesRegistry = require(script.Parent.SceneOverridesRegistry)
local appStyleProvider = require(parent.UIBlox).App.Style.AppStyleProvider
local Foundation = require(parent.Foundation)
local FoundationProvider = Foundation.FoundationProvider
local ColorMode = Foundation.Enums.ColorMode
local ThemeName = Foundation.Enums.ThemeName
local Display = require(parent.Display)
local getUIScale = Display.GetDisplayStore(false).getUIScale

local enableDisplaySize = game:DefineFastFlag("LuaAppEnableWindowsHandheldTokenScale", false)
	and game:GetEngineFeature("EnableDisplaySize")
local defineFastFlag = game:DefineFastFlag("DebugLuaAppEnableTokenScale", false)

local v = enableDisplaySize or defineFastFlag
local FFlagAppNavBarPerItemThemeOverride = require(parent.SharedFlags).FFlagAppNavBarPerItemThemeOverride

local UiModeBrandThemeContext =
	if FFlagAppNavBarPerItemThemeOverride then require(script.Parent.UiModeBrandThemeContext) else nil

local FFlagAppClassicThemeGreenButtonColors = require(script.Parent.FFlagAppClassicThemeGreenButtonColors)

local colors = {
	["Color.ActionEmphasis.Background.Color3"] = Color3.fromHex("#137F1F"),
	["Color.ActionSoftEmphasis.Background.Color3"] = Color3.fromHex("#137F1F"),
	["Color.ActionSoftEmphasis.Foreground.Color3"] = Color3.fromHex("#E2F8E3"),
}

local colors2 = {
	["Color.ActionEmphasis.Background.Color3"] = Color3.fromHex("#12891D"),
	["Color.ActionEmphasis.Foreground.Color3"] = Color3.fromHex("#FFFFFF"),
	["Color.ActionSoftEmphasis.Background.Color3"] = Color3.fromHex("#12891D"),
	["Color.ActionSoftEmphasis.Foreground.Color3"] = Color3.fromHex("#022708"),
}

local colorModes = {}
colorModes.dark = ColorMode.Dark
colorModes.light = ColorMode.Light

local function useTokenScale() -- 1 equivalent call inferred from this helper
	local signalState = SignalsReact.useSignalState(getUIScale)
	return signalState
end

local function UiModeStyleProvider(props)
	local deviceType = useDeviceType()

	local scale
	if v then
		scale = useTokenScale() -- inferred equivalent call
	end

	local state, setState = React.useState({
		preferredTransparency = UserGameSettings.PreferredTransparency,
		reducedMotion = UserGameSettings.ReducedMotion,
		preferredTextSize = UserGameSettings.PreferredTextSize,
	})

	React.useEffect(function()
		local function updateSettings()
			setState({
				preferredTransparency = UserGameSettings.PreferredTransparency,
				reducedMotion = UserGameSettings.ReducedMotion,
				preferredTextSize = UserGameSettings.PreferredTextSize,
			})
		end
		local preferredTransparencyChangedConnection = UserGameSettings:GetPropertyChangedSignal("PreferredTransparency")
			:Connect(updateSettings)
		local reducedMotionChangedConnection = UserGameSettings:GetPropertyChangedSignal("ReducedMotion")
			:Connect(updateSettings)
		local preferredTextSizeChangedConnection = UserGameSettings:GetPropertyChangedSignal("PreferredTextSize")
			:Connect(updateSettings)

		return function()
			preferredTransparencyChangedConnection:Disconnect()
			reducedMotionChangedConnection:Disconnect()
			preferredTextSizeChangedConnection:Disconnect()
		end
	end, {})

	local style = props.style
	local style2 = React.useMemo(function()
		return Cryo.Dictionary.join(
			{
				deviceType = style.deviceType or deviceType,
			},
			style,
			{
				settings = if v then Cryo.Dictionary.join(state, { scale = scale }) else state,
			}
		)
	end, { style, deviceType, state, scale })

	local isActive = style2.foundationThemeName ~= nil
	local tokenOverrides
	if FFlagAppClassicThemeGreenButtonColors and style2.foundationThemeName == ThemeName.Classic then
		tokenOverrides = if colorModes[style2.themeName:lower()] == ColorMode.Light then colors2 else colors
	end

	return React.createElement(
		FoundationProvider,
		{
			device = style2.deviceType,
			colorMode = colorModes[style2.themeName:lower()],
			themeName = style2.foundationThemeName,
			preferences = style2.settings,
			tokenOverrides = tokenOverrides,
		},
		React.createElement(
			SceneOverridesRegistry,
			{ isActive = isActive },
			React.createElement(appStyleProvider, { style = style2 }, props.children)
		)
	)
end

local function ThemeProvider(props)
	local theme, setTheme = React.useState(props.style.themeName)
	local v
	if FFlagAppNavBarPerItemThemeOverride and props.syncThemeFromProps then
		v = props.style.themeName
	else
		v = theme
	end

	local clone = table.clone(props)

	clone.style = Cryo.Dictionary.join(clone.style, {
		themeName = v,
		foundationThemeName = if props.foundationThemeName then props.foundationThemeName else Cryo.None,
	})

	local children = React.createElement(
		AppearanceContext.Provider,
		{
			value = {
				theme = v,
				setTheme = setTheme,
			},
		},
		React.createElement(UiModeStyleProvider, clone)
	)

	if FFlagAppNavBarPerItemThemeOverride then
		return React.createElement(UiModeBrandThemeContext.Provider, {
			value = { foundationThemeName = props.foundationThemeName },
		}, children)
	end

	return children
end

return ThemeProvider