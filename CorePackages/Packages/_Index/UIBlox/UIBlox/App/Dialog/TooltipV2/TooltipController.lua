local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local React = require(parent5.React)
local Portal = require(parent5.Roact).Portal
local LuauPolyfill = require(parent5.LuauPolyfill)

local Types = require(parent.Types)
local Constants = require(parent.Constants)
local withAnimation = require(parent4.Core.Animation.withAnimation)
local TooltipCallout = require(parent.TooltipCallout)

local TooltipOrientation = require(parent2.Tooltip.Enum.TooltipOrientation)

local function argmax(distances, set)
	local foundKey
	for k, distance in pairs(distances) do
		if not set[k] and (foundKey == nil or distance > distances[foundKey]) then
			foundKey = k
		end
	end

	return foundKey
end

local function getDistances(triggerPointCenter: Vector2, state: Vector2)
	return {
		[TooltipOrientation.Top] = triggerPointCenter.Y - Constants.SCREEN_MARGIN,
		[TooltipOrientation.Bottom] = state.Y - triggerPointCenter.Y - Constants.SCREEN_MARGIN,
		[TooltipOrientation.Left] = triggerPointCenter.X - Constants.SCREEN_MARGIN,
		[TooltipOrientation.Right] = state.X - triggerPointCenter.X - Constants.SCREEN_MARGIN,
	}
end

function getOrientationAndContentOffset(preferredOrientation, distances, triggerPointRadius: Vector2, state: Vector2)
	local set = {}
	local vector2 = Vector2.zero
	while true do
		if not preferredOrientation or set[preferredOrientation] then
			local foundKey = argmax(distances, set)
			if not foundKey then
				break
			end

			preferredOrientation = foundKey
		end
		if preferredOrientation == TooltipOrientation.Top or preferredOrientation == TooltipOrientation.Bottom then
			local y = triggerPointRadius.Y + Constants.DISTANCE_TO_CONTENT + state.Y
			if y <= distances[preferredOrientation] then
				local key = TooltipOrientation.Left
				if distances[TooltipOrientation.Right] < distances[TooltipOrientation.Left] then
					key = TooltipOrientation.Right
				end
				local distance = distances[key]
				if distance >= Constants.MIN_DISTANCE_TO_CARET_MIDDLE then
					local x = math.max(0, state.X / 2 - distance)
					vector2 = x * -1 * Constants.ORIENTATION_VECTOR[key]
					break
				end

				set[Constants.OPPOSITE_ORIENTATION[preferredOrientation]] = true
			end
		else
			local x = triggerPointRadius.X + Constants.DISTANCE_TO_CONTENT + state.X
			if x <= distances[preferredOrientation] then
				local key = TooltipOrientation.Top
				if distances[TooltipOrientation.Bottom] < distances[TooltipOrientation.Top] then
					key = TooltipOrientation.Bottom
				end
				local distance = distances[key]
				if distance >= Constants.MIN_DISTANCE_TO_CARET_MIDDLE then
					local y = math.max(0, state.Y / 2 - distance)
					vector2 = y * -1 * Constants.ORIENTATION_VECTOR[key]
					break
				end

				set[Constants.OPPOSITE_ORIENTATION[preferredOrientation]] = true
			end
		end

		set[preferredOrientation] = true

		preferredOrientation = Constants.OPPOSITE_ORIENTATION[preferredOrientation]
	end
	return preferredOrientation, vector2
end

local function TooltipController(props)
	local state, setState = React.useState(Vector2.zero)
	local state2, setState2 = React.useState(Vector2.zero)
	local state3, setState3 = React.useState(Vector2.zero)
	local state4, setState4 = React.useState(Vector2.zero)
	local state5, onContentSizeChanged = React.useState(Vector2.zero)

	local callback = React.useCallback(function(guiObject)
		setState(guiObject.AbsolutePosition)
		setState2(guiObject.AbsoluteSize)
	end)

	local function ref(guiObject)
		if guiObject then
			setState4(guiObject.AbsolutePosition)
			setState3(guiObject.AbsoluteSize)
		end
	end

	local triggerPointRadius = state2 / 2
	local triggerPointCenter = state + triggerPointRadius - state4

	local preferredOrientation = props.preferredOrientation or TooltipOrientation.Top

	local orientation, contentOffsetVector = React.useMemo(function()
		local distances = getDistances(triggerPointCenter, state3)

		return getOrientationAndContentOffset(preferredOrientation, distances, triggerPointRadius, state5)
	end, { preferredOrientation, state3, triggerPointCenter, triggerPointRadius, state5 })

	local active = not props.disabled and props.active

	local animationTargets = if active then Constants.ACTIVE_ANIMATION_TARGETS else Constants.INACTIVE_ANIMATION_TARGETS

	local function renderWithAnimation(p)
		if p.transparency == 1 then
			return nil
		end

		local v = {
			orientation = orientation,
			triggerPointCenter = triggerPointCenter,
			triggerPointRadius = triggerPointRadius,
			contentOffsetVector = contentOffsetVector,
			onContentSizeChanged = onContentSizeChanged,
			distanceOffset = p.distanceOffset,
			transparency = p.transparency,
		}

		local props2 = LuauPolyfill.Object.assign({}, props.tooltipProps, v)

		local children = {
			Tooltip = React.createElement(TooltipCallout, props2),
		}

		local tooltipLayer
		if props.DEBUG_useTargetDirectly then
			tooltipLayer = React.createElement("Frame", {
				ZIndex = props.DisplayOrder,
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				[React.Change.AbsoluteSize] = ref,
				[React.Change.AbsolutePosition] = ref,
				ref = ref,
			}, children)
		else
			tooltipLayer = React.createElement("ScreenGui", {
				ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
				IgnoreGuiInset = true,
				DisplayOrder = props.DisplayOrder,
				[React.Change.AbsoluteSize] = ref,
				[React.Change.AbsolutePosition] = ref,
				ref = ref,
			}, children)
		end

		return React.createElement(Portal, { target = props.guiTarget }, {
			TooltipLayer = tooltipLayer,
		})
	end

	local portal = withAnimation(animationTargets, renderWithAnimation, Constants.ANIMATION_OPTIONS)

	local triggerPointName = props.triggerPointName or "TriggerPoint"

	return React.createElement(React.Fragment, nil, {
		Portal = portal,
		[triggerPointName] = props.renderTriggerPoint(callback),
	})
end

return TooltipController