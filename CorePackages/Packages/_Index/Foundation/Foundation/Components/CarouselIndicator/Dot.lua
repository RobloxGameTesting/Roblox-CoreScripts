local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Otter = require(parent.Otter)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)

local StateLayerMode = require(Foundation.Enums.StateLayerMode)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local useTokens = require(Foundation.Providers.Style.useTokens)

local function Dot(props, ref)
	local tokens = useTokens()
	local contrast = tokens.Color.System.Contrast
	local transparency = if props.isActive then contrast.Transparency or 0 else 0.78
	local udim = UDim.new(0, tokens.Radius.Circle)

	local scale, fn = ReactOtter.useAnimatedBinding(props.scale)
	local animatedBinding, fn2 = ReactOtter.useAnimatedBinding(transparency)

	React.useEffect(function()
		fn(ReactOtter.ease(props.scale, props.scaleEaseConfig))
	end, { props.scale, props.scaleEaseConfig })

	local selection = React.useMemo(
		function()
			return {
				Selectable = props.Selectable,
				NextSelectionUp = props.NextSelectionUp,
				NextSelectionDown = props.NextSelectionDown,
				NextSelectionLeft = props.NextSelectionLeft,
				NextSelectionRight = props.NextSelectionRight,
			}
		end,
		{
			props.Selectable,
			props.NextSelectionUp,
			props.NextSelectionDown,
			props.NextSelectionLeft,
			props.NextSelectionRight,
		}
	)

	local callback = React.useCallback(function()
		if props.onActivated ~= nil and not props.isActive then
			props.onActivated(props.page)
		end
	end, { props.isActive, props.onActivated, props.page })

	local stateLayer = React.useMemo(function()
		return {
			mode = if props.isActive then StateLayerMode.Inverse else StateLayerMode.Default,
		}
	end, { props.isActive })

	React.useEffect(function()
		fn2(ReactOtter.ease(transparency, props.colorEaseConfig))
	end, { transparency, props.colorEaseConfig })

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		Size = UDim2.fromOffset(props.maxSize, props.maxSize),
		backgroundStyle = animatedBinding:map(function(transparency)
			return {
				Color3 = contrast.Color3,
				Transparency = transparency,
			}
		end),
		cornerRadius = udim,
		onActivated = if props.onActivated then callback else nil,
		selection = selection,
		stateLayer = stateLayer,
		ref = ref,
		testId = props.testId,
		scale = scale,
	})
end

return React.memo(React.forwardRef(Dot))