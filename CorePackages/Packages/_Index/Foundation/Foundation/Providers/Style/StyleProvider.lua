local parent = script.Parent
local Foundation = script:FindFirstAncestor("Foundation")
local foundationParent = Foundation.Parent
local React = require(foundationParent.React)

local ColorMode = require(Foundation.Enums.ColorMode)
local Device = require(Foundation.Enums.Device)
local StyleSheetContext = require(parent.StyleSheetContext)
local TagsContext = require(parent.TagsContext)
local TextSizeOffsetContext = require(parent.TextSizeOffsetContext)
local ThemeName = require(Foundation.Enums.ThemeName)
local Tokens = require(parent.Tokens)
local TokensContext = require(parent.TokensContext)
local VariantsContext = require(parent.VariantsContext)
local getTextSizeOffset = require(Foundation.Utility.getTextSizeOffset)
local usePreferences = require(Foundation.Providers.Preferences.usePreferences)
local withDefaults = require(Foundation.Utility.withDefaults)

local getTokens = Tokens.getTokens

local useRegistryStyleSheet = require(parent.useRegistryStyleSheet)

local v = {
	themeName = ThemeName.Default,
	colorMode = ColorMode.Dark,
	device = Device.Desktop,
	scale = 1,
}

local function StyleProvider(props)
	local result = withDefaults({
		themeName = props.themeName,
		colorMode = props.colorMode or props.theme,
		device = props.device,
		scale = props.scale,
	}, v)

	local variantsState = VariantsContext.useVariantsState()

	local tokens = React.useMemo(
		function()
			return getTokens(
				result.colorMode,
				result.device,
				result.scale,
				props.tokenOverrides,
				result.themeName
			)
		end,
		{
			result.colorMode,
			result.device,
			result.scale,
			props.tokenOverrides,
			result.themeName,
		}
	)

	local preferences = usePreferences()
	local preferredTextSize = preferences.preferredTextSize

	local textSizeOffset = React.useMemo(function()
		return getTextSizeOffset() or 0
	end, { preferredTextSize })

	local styleSheet, value = useRegistryStyleSheet(
		result.themeName,
		result.colorMode,
		result.device,
		result.scale,
		props.tokenOverrides
	)

	return React.createElement(TokensContext.Provider, { value = tokens }, {
		TextSizeOffsetContext = React.createElement(TextSizeOffsetContext.Provider, {
			value = textSizeOffset,
		}, {
			VariantsContext = React.createElement(VariantsContext.Provider, {
				value = variantsState,
			}, {
				TagsContext = React.createElement(
					TagsContext.Provider,
					{ value = value },
					React.createElement(StyleSheetContext.Provider, { value = styleSheet }, props.children)
				),
				StyleSheet = React.createElement("StyleLink", { StyleSheet = styleSheet }),
			}),
		}),
	})
end

return StyleProvider