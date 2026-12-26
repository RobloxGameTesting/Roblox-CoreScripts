local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)

local View = Foundation.View
local ControlState = Foundation.Enums.ControlState
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance
local usePreferences = Foundation.Hooks.usePreferences

local Reaction = MomentsCommon.Components.Reaction
local ReactionSize = MomentsCommon.Enums.ReactionSize

local options = { frequency = 4, dampingRatio = 0.65 }
local options2 = {
	frequency = 4,
	dampingRatio = 1,
}

local function PickerItem(props)
	local reducedMotion = usePreferences().reducedMotion
	local ref = React.useRef(nil)

	local onActivated = React.useCallback(function()
		local current = ref.current
		local position
		if current ~= nil then
			position = current.AbsolutePosition + current.AbsoluteSize / 2
		end
		props.onSelect(props.reaction, position)
	end, { props.onSelect, props.reaction })

	local entry, fn = ReactOtter.useAnimatedBinding(0)
	local hover, fn2 = ReactOtter.useAnimatedBinding(0)

	React.useEffect(function()
		if reducedMotion then
			fn(ReactOtter.instant(1))
			return
		end
		local thread = task.delay((props.index - 1) * 0.04, function()
			fn((ReactOtter.spring(1, options)))
		end)
		return function()
			task.cancel(thread)
		end
	end, { props.index, reducedMotion })

	local state, setState = React.useState(false)
	React.useEffect(function()
		local v = if state then 1 else 0

		if reducedMotion then
			fn2(ReactOtter.instant(v))
		else
			fn2((ReactOtter.spring(v, options2)))
		end
	end, { state, reducedMotion })

	local onStateChanged = React.useCallback(function(p)
		setState(
			p == ControlState.Hover
				or p == ControlState.Pressed
				or p == ControlState.Selected
				or p == ControlState.SelectedPressed
		)
	end, {})

	local scale = React.joinBindings({
		entry = entry,
		hover = hover,
	}):map(function(value)
		return value.entry * (value.hover * 0.1 + 1)
	end)
	local position = React.joinBindings({
		entry = entry,
		hover = hover,
	}):map(function(value): UDim2
		local yOffset = (1 - value.entry) * 12 - value.hover * 8
		return UDim2.new(0.5, 0, 0.5, yOffset)
	end)

	return React.createElement(View, {
		tag = "size-800-800",
		onActivated = onActivated,
		onStateChanged = onStateChanged,
		LayoutOrder = props.index,
		selection = { Selectable = true },
		stateLayer = { affordance = StateLayerAffordance.None },
		ref = ref,
	}, {
		Glyph = React.createElement(Reaction, {
			reactionType = props.reaction,
			size = ReactionSize.Medium,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = position,
			scale = scale,
		}),
	})
end

return React.memo(PickerItem)