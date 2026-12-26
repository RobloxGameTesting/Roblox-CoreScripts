local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens

local stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None }

local function getHoverTransparency(flag): number
	return if flag then 0 else 0.2
end

local function useHoverBinding()
	local state, setState = React.useBinding(false)

	local callback = React.useCallback(
		function(p)
			if p == Foundation.Enums.ControlState.Default then
				setState(false)
			elseif p == Foundation.Enums.ControlState.Hover then
				setState(true)
			end
		end,
		{}
	)

	return state, callback
end

local function ContextualActionButton(props, ref)
	local tokens = useTokens()

	local hoverBinding, callback = useHoverBinding()

	local callback2 = React.useCallback(function(flag)
		if flag then
			return tokens.Color.Shift.Shift_200
		end
		if props.isActive then
			return tokens.Color.Shift.Shift_400
		end
		return {
			Color3 = tokens.Color.Shift.Shift_200.Color3,
			Transparency = 1,
		}
	end, { props.isActive, tokens })

	return React.createElement(Foundation.View, {
		ref = ref,
		backgroundStyle = tokens.Color.OverMedia.OverMedia_0,
		LayoutOrder = props.LayoutOrder,
		stateLayer = stateLayer,
		onStateChanged = if props.disabled then nil else callback,
		onActivated = props.onActivated,
		disabled = props.disabled,
		selection = { Selectable = props.Selectable or false },
		tag = "radius-circle clip auto-xy",
	}, {
		HoverHandler = React.createElement(Foundation.View, {
			Size = if props.size then UDim2.new(props.size, props.size) else UDim2.fromScale(1, 1),
			GroupTransparency = props.GroupTransparencyOverwrite or hoverBinding:map(getHoverTransparency),
			backgroundStyle = hoverBinding:map(callback2),
			tag = "padding-small radius-circle clip auto-xy",
		}, {
			Children = React.createElement(React.Fragment, nil, props.children),
		}),
	})
end

return React.forwardRef(ContextualActionButton)