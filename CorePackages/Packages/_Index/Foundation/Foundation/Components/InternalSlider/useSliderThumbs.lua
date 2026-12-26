local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local calculateSliderStepValue = require(script.Parent.calculateSliderStepValue)
local calculateSliderValueFraction = require(script.Parent.calculateSliderValueFraction)
local getThumbOffset = require(script.Parent.ThumbLayout.getThumbOffset)
local toThumbFraction = require(script.Parent.ThumbLayout.toThumbFraction)
local toThumbTrackFraction = require(script.Parent.ThumbLayout.toThumbTrackFraction)

local function getKnobFraction(knobScale: Vector2, isVertical: boolean): number -- 5 equivalent calls inferred from this helper
	return if isVertical then knobScale.Y else knobScale.X
end

local function useSliderThumbs(data)
	local toFraction = React.useCallback(function(p: number)
		return calculateSliderValueFraction(p, data.range)
	end, { data.range })

	local valueFromFraction = React.useCallback(function(x: number)
		local sum = data.range.Min + x * (data.range.Max - data.range.Min)
		return if data.step then calculateSliderStepValue(sum, data.step, data.range) else sum
	end, { data.range, data.step })

	local callback = React.useCallback(function(p: number, p2: number)
		if not data.step or data.step <= 0 then
			return p
		end
		local ratio = (p - data.range.Min) / data.step
		local v = math.max(1, math.abs(ratio)) * 1e-6
		local v2 = if p2 > 0 then math.ceil(ratio - v) else math.floor(ratio + v)
		return data.range.Min + v2 * data.step
	end, { data.range.Min, data.step })

	local clampToNeighbors = React.useCallback(function(key: number, p: number)
		local v
		if data.step and data.step > 0 then
			v = data.step
		else
			v = 0.01 * (data.range.Max - data.range.Min)
		end
		local value = data.thumbs[key].value:getValue()
		local v2 = p
		if key > 1 then
			local value2 = data.thumbs[key - 1].value:getValue()
			v2 = math.max(v2, value2, math.min(callback(value2 + v, 1), value))
		end
		if key < #data.thumbs then
			local value2 = data.thumbs[key + 1].value:getValue()
			v2 = math.min(v2, value2, math.max(callback(value2 - v, -1), value))
		end
		return v2
	end, { data.thumbs, data.range.Min, data.range.Max, data.step, callback })

	local updateThumbValue = React.useCallback(function(key: number, p: number)
		if p ~= data.thumbs[key].value:getValue() then
			data.onValueChanged(key, p)
		end
	end, { data.thumbs, data.onValueChanged })

	local seekThumb = React.useCallback(function(p: number, value: number)
		updateThumbValue(p, clampToNeighbors(p, valueFromFraction(math.clamp(value, 0, 1))))
	end, { updateThumbValue, clampToNeighbors, valueFromFraction })

	local fractions = {}
	for i = 1, #data.thumbs do
		fractions[i] = data.thumbs[i].value:map(toFraction)
	end

	local len = #data.thumbs
	local getThumbTrackFraction = React.useCallback(function(key: number)
		return toThumbTrackFraction(
			toFraction(data.thumbs[key].value:getValue()),
			key,
			len,
			getKnobFraction(data.getKnobScale(), data.isVertical) -- inferred equivalent call
		)
	end, { data.thumbs, toFraction, len, data.getKnobScale, data.isVertical })

	local seekThumbToTrackFraction = React.useCallback(function(p: number, p2: number)
		local knobFraction = getKnobFraction(data.getKnobScale(), data.isVertical) -- inferred equivalent call
		seekThumb(p, toThumbFraction(p2, p, len, knobFraction))
	end, { seekThumb, len, data.getKnobScale, data.isVertical })

	local trackFractions = {}
	for i = 1, len do
		trackFractions[i] = React.joinBindings({ fraction = fractions[i], knobScale = data.knobScale }):map(function(value)
			return toThumbTrackFraction(
				value.fraction,
				i,
				len,
				getKnobFraction(value.knobScale, data.isVertical) -- inferred equivalent call
			)
		end)
	end

	local positions = {}
	for i = 1, len do
		positions[i] = React.joinBindings({ fraction = fractions[i], knobScale = data.knobScale }):map(function(value): UDim2
			local xScale = value.fraction + getThumbOffset(
				value.fraction,
				i,
				len,
				getKnobFraction(value.knobScale, data.isVertical), -- inferred equivalent call
				data.isContained
			)
			return if data.isVertical then UDim2.fromScale(0.5, 1 - xScale) else UDim2.fromScale(xScale, 0.5)
		end)
	end

	local span = React.joinBindings({
		first = fractions[1],
		last = fractions[len],
		knobScale = data.knobScale,
	}):map(function(data2)
		local knobFraction = getKnobFraction(data2.knobScale, data.isVertical) -- inferred equivalent call
		local xScale = data2.first + getThumbOffset(data2.first, 1, len, knobFraction, data.isContained)
		local sum = data2.last + getThumbOffset(data2.last, len, len, knobFraction, data.isContained)
		local difference = sum - xScale
		if data.isVertical then
			return {
				Position = UDim2.fromScale(0, 1 - sum),
				Size = UDim2.fromScale(1, difference),
			}
		end
		return {
			Position = UDim2.fromScale(xScale, 0),
			Size = UDim2.fromScale(difference, 1),
		}
	end)

	return {
		fractions = fractions,
		trackFractions = trackFractions,
		positions = positions,
		span = span,
		getThumbTrackFraction = getThumbTrackFraction,
		seekThumbToTrackFraction = seekThumbToTrackFraction,
		toFraction = toFraction,
		valueFromFraction = valueFromFraction,
		clampToNeighbors = clampToNeighbors,
		updateThumbValue = updateThumbValue,
		seekThumb = seekThumb,
	}
end

return useSliderThumbs