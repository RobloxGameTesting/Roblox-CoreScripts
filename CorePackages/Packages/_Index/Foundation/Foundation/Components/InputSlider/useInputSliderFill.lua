local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)
local ReactIs = require(parent.ReactIs)
local ReactOtter = require(parent.ReactOtter)

local Types = require(Foundation.Components.Types)
local mapBindable = require(Foundation.Utility.mapBindable)
local usePreferences = require(Foundation.Providers.Preferences.usePreferences)
local useTokens = require(Foundation.Providers.Style.useTokens)

local function getFraction(value: number, range: NumberRange) -- 3 equivalent calls inferred from this helper
	local difference = range.Max - range.Min
	if difference <= 0 then
		return 1
	end
	return (math.clamp(value, range.Min, range.Max) - range.Min) / difference
end

local function getGradientOffset(x: number): Vector2
	if x <= 0 then
		return Vector2.new(-1, 0)
	elseif x >= 1 then
		return Vector2.new(1, 0)
	end
	return Vector2.new(x - 0.5, 0)
end

local function useInputSliderFill(input, range: NumberRange, options, options2, p)
	local tokens = useTokens()
	local preferences = usePreferences()

	local binding = ReactIs.isBinding(input)
	local input2 = if binding then nil else input
	local animatedBinding, fn = ReactOtter.useAnimatedBinding(getFraction(input2 or 0, range)) -- inferred equivalent call

	React.useEffect(function()
		if input2 == nil then
			return
		end

		local fraction = getFraction(input2, range) -- inferred equivalent call
		if p.current and not preferences.reducedMotion then
			fn(ReactOtter.ease(fraction, {
				easingStyle = tokens.Ease.StandardOut,
				duration = tokens.Time.Time_300,
			}))
		else
			fn((ReactOtter.instant(fraction)))
		end
		p.current = false
	end, { input2, range, preferences.reducedMotion, tokens })

	local offset = React.useMemo(function()
		local v = if binding
			then mapBindable(input, function(value: number)
				return getFraction(value, range) -- inferred equivalent call
			end)
			else animatedBinding

		return mapBindable(v, getGradientOffset)
	end, { binding, input, range, animatedBinding })

	local result = React.useMemo(function()
		return {
			color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, options.Color3),
				ColorSequenceKeypoint.new(0.499, options.Color3),
				ColorSequenceKeypoint.new(0.5, options2.Color3),
				ColorSequenceKeypoint.new(1, options2.Color3),
			}),
			transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, options.Transparency or 0),
				NumberSequenceKeypoint.new(0.499, options.Transparency or 0),
				NumberSequenceKeypoint.new(0.5, options2.Transparency or 0),
				NumberSequenceKeypoint.new(1, options2.Transparency or 0),
			}),
		}
	end, { options, options2 })

	return {
		color = result.color,
		transparency = result.transparency,
		offset = offset,
	}
end

return useInputSliderFill