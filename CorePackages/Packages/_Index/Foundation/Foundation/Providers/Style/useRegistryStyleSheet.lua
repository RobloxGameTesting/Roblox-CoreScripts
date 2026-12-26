local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local ColorMode = require(Foundation.Enums.ColorMode)
local Device = require(Foundation.Enums.Device)
local React = require(parent.React)
local ThemeName = require(Foundation.Enums.ThemeName)
local Tokens = require(Foundation.Providers.Style.Tokens)

local StyleSheetRegistry = require(Foundation.StyleSheet.StyleSheetRegistry)

local function useRegistryStyleSheet(p, registry, p2, p3: number, p4)
	local ref = React.useRef({})

	local styleSheet = React.useMemo(function()
		return StyleSheetRegistry.resolveStyleSheet(registry, p2, p3, p4, p)
	end, { p, registry, p2, p3, p4 })
	local ref2 = React.useRef(styleSheet)
	ref2.current = styleSheet

	local callback = React.useCallback(function(items)
		for _, item in items do
			ref.current[item] = true
		end
		StyleSheetRegistry.addStyleTags(ref2.current, items)
	end, {})

	React.useLayoutEffect(function()
		local keys = {}
		for key in ref.current do
			table.insert(keys, key)
		end
		StyleSheetRegistry.addStyleTags(styleSheet, keys)

		StyleSheetRegistry.acquireStyleSheet(styleSheet)
		return function()
			StyleSheetRegistry.releaseStyleSheet(styleSheet)
		end
	end, { styleSheet })

	return styleSheet, callback
end

return useRegistryStyleSheet