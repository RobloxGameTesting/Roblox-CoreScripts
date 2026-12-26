local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local InputMode = require(Foundation.Utility.Input.InputMode)
local getInputMode = require(Foundation.Utility.Input.getInputMode)

local Services = require(Foundation.Utility.Wrappers.Services)
local UserInputService = Services.UserInputService

local calculateSliderFraction = require(script.Parent.calculateSliderFraction)
local getGuiInputPosition = require(script.Parent.getGuiInputPosition)

local useSliderThumbs = require(script.Parent.useSliderThumbs)

local function getNearestThumbIndex(p: number, thumbTrackFractions)
	local nearestThumbIndex = 1
	local v = math.abs(thumbTrackFractions[1] - p)
	for i = 2, #thumbTrackFractions do
		local difference = math.abs(thumbTrackFractions[i] - p)
		if difference < v - 1e-9 then
			nearestThumbIndex = i
			v = difference
		end
	end
	return nearestThumbIndex
end

local function useSliderPointerDrag(data)
	local draggedIndex, setDraggedIndex = React.useState(nil)
	local ref = React.useRef(nil)

	local onThumbDragStarted = React.useCallback(function(activeIndex: number)
		setDraggedIndex(activeIndex)
		data.setActiveIndex(activeIndex)
		if data.onDragStarted then
			data.onDragStarted()
		end
	end, { data.setActiveIndex, data.onDragStarted })

	local onThumbDragEnded = React.useCallback(function()
		setDraggedIndex(nil)
		if data.onDragEnded then
			data.onDragEnded()
		end
	end, { data.onDragEnded })

	local callback = React.useCallback(function(vector2: Vector2)
		local current = data.rootRef.current
		if not current then
			return nil
		end
		return calculateSliderFraction(getGuiInputPosition(vector2, current), current, data.isVertical)
	end, { data.isVertical, data.rootRef })

	local onTrackDragStarted = React.useCallback(
		function(_, vector2: Vector2)
			local result = callback(vector2)

			if getInputMode(UserInputService:GetLastInputType()) == InputMode.Directional or result == nil then
				return
			end

			local thumbTrackFractions = {}
			for k in data.thumbs do
				thumbTrackFractions[k] = data.getThumbTrackFraction(k)
			end
			local nearestThumbIndex = getNearestThumbIndex(result, thumbTrackFractions)
			ref.current = nearestThumbIndex
			onThumbDragStarted(nearestThumbIndex)
			data.seekThumbToTrackFraction(nearestThumbIndex, result)
		end,
		{
			callback,
			data.thumbs,
			data.getThumbTrackFraction,
			onThumbDragStarted,
			data.seekThumbToTrackFraction,
		}
	)

	local onTrackDrag = React.useCallback(function(_, vector2: Vector2)
		local current = ref.current
		local result = callback(vector2)
		if current == nil or result == nil then
			return
		end
		data.seekThumbToTrackFraction(current, result)
	end, { callback, data.seekThumbToTrackFraction })

	local onTrackDragEnded = React.useCallback(function()
		if ref.current == nil then
			return
		end
		ref.current = nil
		onThumbDragEnded()
	end, { onThumbDragEnded })

	return {
		draggedIndex = draggedIndex,
		onThumbDragStarted = onThumbDragStarted,
		onThumbDragEnded = onThumbDragEnded,
		onTrackDragStarted = onTrackDragStarted,
		onTrackDrag = onTrackDrag,
		onTrackDragEnded = onTrackDragEnded,
	}
end

return useSliderPointerDrag