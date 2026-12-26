local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Types = require(Foundation.Components.Types)
local useBindable = require(Foundation.Utility.useBindable)

local SliderType = require(Foundation.Enums.SliderType)

local useSliderThumbs = require(script.Parent.useSliderThumbs)

local function useSliderValue(data, range: NumberRange, p: string)
	local isRange = data.type == SliderType.Range
	local singleValue = useBindable(if data.type == SliderType.Range then 0 else data.value)

	local bindable = useBindable(if data.type == SliderType.Range then data.value else NumberRange.new(0))

	local thumbs = React.useMemo(function()
		if isRange then
			return {
				{
					value = bindable:map(function(range: NumberRange)
						return range.Min
					end),
					testId = `{p}--min`,
				},
				{
					value = bindable:map(function(range: NumberRange)
						return range.Max
					end),
					testId = `{p}--max`,
				},
			}
		end
		return {
			{
				value = singleValue:map(function(value: number)
					return math.clamp(value, range.Min, range.Max)
				end),
				testId = `{p}--thumb`,
			},
		}
	end, { isRange, bindable, singleValue, range.Min, range.Max, p })

	local onValueChanged = React.useCallback(function(p: number, p2: number)
		if data.type == SliderType.Range then
			if data.onValueChanged then
				local value = bindable:getValue()
				data.onValueChanged(
					if p == 1 then NumberRange.new(p2, value.Max) else NumberRange.new(value.Min, p2)
				)
			end
		elseif data.onValueChanged then
			data.onValueChanged(p2)
		end
	end, { data.type, data.onValueChanged, bindable })

	return {
		thumbs = thumbs,
		onValueChanged = onValueChanged,
		singleValue = singleValue,
	}
end

return useSliderValue