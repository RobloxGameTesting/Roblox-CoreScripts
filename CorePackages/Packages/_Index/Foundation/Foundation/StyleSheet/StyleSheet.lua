local parent = script.Parent
local Foundation = script:FindFirstAncestor("Foundation")
local foundationParent = Foundation.Parent
local React = require(foundationParent.React)
local Tokens = require(Foundation.Providers.Style.Tokens)
local Types = require(parent.Rules.Types)
local createStyleSheetRules = require(parent.createStyleSheetRules)
local getOverrideAttributes = require(parent.getOverrideAttributes)
local useGeneratedRules = require(Foundation.Utility.useGeneratedRules)

local ColorMode = require(Foundation.Enums.ColorMode)
local Device = require(Foundation.Enums.Device)
local ThemeName = require(Foundation.Enums.ThemeName)

local function StyleSheet(props)
	local styleSheet, setStyleSheet = React.useState(nil)
	local ref = React.useRef({})

	React.useLayoutEffect(function()
		if props.setStyleSheetRef and props.setStyleSheetRef.current then
			props.setStyleSheetRef.current(styleSheet)
		end
	end, { styleSheet })

	local generatedRules = useGeneratedRules(props.themeName, props.colorMode, props.device)

	local overrideAttributes = React.useMemo(
		function()
			return getOverrideAttributes(props.themeName, props.colorMode, props.device, props.tokenOverrides)
		end,
		{
			props.themeName,
			props.colorMode,
			props.device,
			props.tokenOverrides,
		}
	)

	local styleSheetRules = React.useMemo(function()
		if styleSheet then
			return createStyleSheetRules(
				generatedRules,
				props.tags,
				styleSheet,
				ref.current,
				props.scale,
				overrideAttributes
			)
		end
		return nil
	end, { styleSheet, generatedRules, props.tags, props.scale, overrideAttributes })

	return React.createElement(React.Fragment, nil, {
		FoundationStyleSheet = React.createElement("StyleSheet", { ref = setStyleSheet }, styleSheetRules),
		FoundationStyleLink = React.createElement("StyleLink", { StyleSheet = styleSheet }),
	})
end

return React.memo(StyleSheet)