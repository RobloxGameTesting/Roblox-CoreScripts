local AppComposition = script:FindFirstAncestor("AppComposition")
local parent = AppComposition.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local useStyleSheet = Foundation.Hooks.useStyleSheet
local useTokens = Foundation.Hooks.useTokens

local setupCompositionStyleRules = require(AppComposition.setupCompositionStyleRules)

local function CompositionStyleSheet()
	local ref = React.useRef(nil)
	local styleSheet = useStyleSheet()
	local tokens = useTokens()

	React.useLayoutEffect(function()
		if ref.current and styleSheet then
			ref.current:SetDerives({ styleSheet })
			return setupCompositionStyleRules(ref.current, tokens)
		end
		return function() end
	end, { ref, styleSheet, tokens })

	return React.createElement(React.Fragment, nil, {
		CompositionStyleSheet = React.createElement("StyleSheet", { ref = ref }),
		CompositionStyleLink = React.createElement("StyleLink", { StyleSheet = ref.current }),
	})
end

return CompositionStyleSheet