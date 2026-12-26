local Reactions = script:FindFirstAncestor("Reactions")
local parent = Reactions.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)

local Reaction = require(Reactions.Components.Reaction)
local ReactionSize = require(Reactions.Enums.ReactionSize)
local ReactionType = require(Reactions.Enums.ReactionType)

local ControlState = Foundation.Enums.ControlState
local View = Foundation.View
local usePreferences = Foundation.Hooks.usePreferences
local useTokens = Foundation.Hooks.useTokens

local defineFastFlag = game:DefineFastFlag("ReactionPickerShiftHighlight", false)

local vector2 = Vector2.new(0.5, 0.5)

local options = { frequency = 4, dampingRatio = 0.65 }

local options2 = {
	frequency = 4,
	dampingRatio = 1,
}

local function getCenter(guiObject) -- 1 equivalent call inferred from this helper
	return guiObject.AbsolutePosition + guiObject.AbsoluteSize / 2
end

local function ReactionButton(props)
	local tokens = useTokens()
	local reducedMotion = usePreferences().reducedMotion

	local cursor = React.useMemo(function()
		return {
			radius = UDim.new(0, tokens.Radius.Circle),
			offset = tokens.Size.Size_150,
			borderWidth = tokens.Stroke.Thicker,
		}
	end, { tokens })

	local state, setState = React.useState(false)
	local onStateChanged = React.useCallback(function(p)
		setState(p == ControlState.Hover)
	end, {})

	local isHovered = props.isHovered == true or state
	local hover, fn = ReactOtter.useAnimatedBinding(0)
	React.useEffect(function()
		local v = if isHovered then 1 else 0

		if reducedMotion then
			fn((ReactOtter.instant(v)))
		else
			fn((ReactOtter.spring(v, options2)))
		end
	end, { isHovered, reducedMotion })

	local entryDelay = props.entryDelay
	local entry, fn2 = ReactOtter.useAnimatedBinding(if entryDelay == nil then 1 else 0)
	React.useEffect(function()
		if entryDelay == nil or reducedMotion then
			fn2((ReactOtter.instant(1)))
			return nil
		end
		local thread = task.delay(entryDelay, function()
			fn2((ReactOtter.spring(1, options)))
		end)
		return function()
			task.cancel(thread)
		end
	end, { entryDelay, reducedMotion })

	local joinedBindings = React.joinBindings({ entry = entry, hover = hover })
	local position = joinedBindings:map(function(value)
		return UDim2.new(0.5, 0, 0.5, (1 - value.entry) * 12 - value.hover * 8)
	end)
	local scale = joinedBindings:map(function(value)
		return value.entry * (value.hover * 0.1 + 1)
	end)

	local onActivated = props.onActivated
	local onActivated2 = React.useCallback(function(guiObject)
		onActivated(getCenter(guiObject)) -- inferred equivalent call
	end, { onActivated })

	return React.createElement(View, {
		tag = {
			["size-1000-1000 radius-circle"] = true,
			[defineFastFlag and "bg-shift-300" or "bg-surface-300"] = props.isActive == true,
		},
		onActivated = onActivated2,
		onStateChanged = onStateChanged,
		cursor = cursor,
		LayoutOrder = props.layoutOrder,
		ref = props.buttonRef,
		testId = props.testId,
	}, {
		Glyph = React.createElement(View, {
			tag = "auto-xy",
			Position = position,
			AnchorPoint = vector2,
			ZIndex = 2,
			scale = scale,
			testId = if props.testId then `{props.testId}--glyph` else nil,
		}, {
			Reaction = React.createElement(Reaction, {
				reactionType = props.reactionType,
				size = props.reactionSize or ReactionSize.Small,
				testId = if props.testId then `{props.testId}--reaction` else nil,
			}),
		}),
	})
end

return React.memo(ReactionButton)