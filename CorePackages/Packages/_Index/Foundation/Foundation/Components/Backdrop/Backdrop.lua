local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local Dash = require(parent.Dash)
local React = require(parent.React)

local Constants = require(Foundation.Constants)
local StateLayerAffordance = require(Foundation.Enums.StateLayerAffordance)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local mapBindable = require(Foundation.Utility.mapBindable)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local options = {
	transparency = 0,
	Size = UDim2.fromScale(2, 2),
	testId = "--foundation-backdrop",
}

local function Backdrop(p, ref)
	local result = withDefaults(p, options)
	local tokens = useTokens()
	return React.createElement(
		View,
		withCommonProps(result, {
			Size = result.Size,
			backgroundStyle = mapBindable(result.transparency, function(x: number)
				return {
					Color3 = tokens.Color.Common.Backdrop.Color3,
					Transparency = math.lerp(tokens.Color.Common.Backdrop.Transparency, 1, x),
				}
			end),
			onActivated = result.onActivated or Dash.noop,
			selection = Constants.MODAL.DISABLE_SELECTION,
			stateLayer = { affordance = StateLayerAffordance.None },
			tag = {
				["position-center-center"] = result.Position == nil,
				["anchor-center-center"] = result.AnchorPoint == nil,
			},
			ref = ref,
		})
	)
end

return React.memo(React.forwardRef(Backdrop))