-- 11 of 13 functions are the same as in Motion 0.1.0 (Roblox, MIT) and take their names from there; others: useAnimatedValue, the main chunk

local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local React = require(parent3.React)
local ReactOtter = require(parent3.ReactOtter)

local TimingConfigs = require(parent.TimingConfigs)
local presets = TimingConfigs.presets
local TransitionPreset = require(parent2.Enums.TransitionPreset)
local defaultTransition = presets[TransitionPreset.Default]

local Types = require(parent2.Types)

local function validateNumber(value, defaultValue: number?) -- 31 equivalent calls inferred from this helper
	if type(value) == "number" then
		return value
	end
	return defaultValue or 0
end

local function useAnimatedValue(value2)
	local onCompleteRef = React.useRef(nil)

	local callback = React.useCallback(function(...)
		if onCompleteRef.current ~= nil then
			if type(onCompleteRef.current) == "function" or onCompleteRef.current._isMockFunction then
				onCompleteRef.current(...)
			end
		end
	end, { onCompleteRef })

	if typeof(value2) == "table" and value2.Color3 and value2.Transparency then
		local animatedBinding, setBinding = ReactOtter.useAnimatedBinding({
			r = validateNumber(value2.Color3.R), -- inferred equivalent call
			g = validateNumber(value2.Color3.G), -- inferred equivalent call
			b = validateNumber(value2.Color3.B), -- inferred equivalent call
			Transparency = validateNumber(value2.Transparency), -- inferred equivalent call
		}, callback)

		local mapped = animatedBinding:map(function(value)
			return {
				Color3 = Color3.new(value.r, value.g, value.b),
				Transparency = value.Transparency,
			}
		end)

		local function fn(target, timing)
			if typeof(target) ~= "table" or not target.Color3 or target.Transparency == nil then
				warn("Expected target to be a table with Color3 and Transparency fields")
				return
			end

			onCompleteRef.current = timing and timing.onComplete or nil
			local easeOptions

			if timing then
				easeOptions = {
					duration = timing.duration or defaultTransition.duration,
					easingStyle = timing.easingStyle,
				}
			else
				easeOptions = nil
			end
			setBinding({
				r = ReactOtter.ease(validateNumber(target.Color3.R), easeOptions), -- inferred equivalent call
				g = ReactOtter.ease(validateNumber(target.Color3.G), easeOptions), -- inferred equivalent call
				b = ReactOtter.ease(validateNumber(target.Color3.B), easeOptions), -- inferred equivalent call
				Transparency = ReactOtter.ease(validateNumber(target.Transparency), easeOptions), -- inferred equivalent call
			})
		end

		return mapped, fn
	elseif typeof(value2) == "UDim" then
		local animatedBinding, setUDim = ReactOtter.useAnimatedBinding({
			scale = validateNumber(value2.Scale), -- inferred equivalent call
			offset = validateNumber(value2.Offset), -- inferred equivalent call
		}, callback)

		local mapped = animatedBinding:map(function(value)
			return UDim.new(value.scale, value.offset)
		end)

		local function fn(target, timing)
			if not target then
				return
			end

			if typeof(target) ~= "UDim" then
				warn("Expected UDim target but got", typeof(target))
				return
			end

			onCompleteRef.current = timing and timing.onComplete or nil
			local easeOptions

			if timing then
				easeOptions = {
					duration = timing.duration or defaultTransition.duration,
					easingStyle = timing.easingStyle,
				}
			else
				easeOptions = nil
			end
			setUDim({
				scale = ReactOtter.ease(validateNumber(target.Scale), easeOptions), -- inferred equivalent call
				offset = ReactOtter.ease(validateNumber(target.Offset), easeOptions), -- inferred equivalent call
			})
		end

		return mapped, fn
	elseif typeof(value2) == "UDim2" then
		local animatedBinding, setUDim2 = ReactOtter.useAnimatedBinding({
			xScale = validateNumber(value2.X.Scale), -- inferred equivalent call
			xOffset = validateNumber(value2.X.Offset), -- inferred equivalent call
			yScale = validateNumber(value2.Y.Scale), -- inferred equivalent call
			yOffset = validateNumber(value2.Y.Offset), -- inferred equivalent call
		}, callback)

		local mapped = animatedBinding:map(function(value)
			return UDim2.new(value.xScale, value.xOffset, value.yScale, value.yOffset)
		end)

		local function fn(target, timing)
			if not target then
				return
			end
			if typeof(target) ~= "UDim2" then
				warn("Expected UDim2 target but got", typeof(target))
				return
			end

			onCompleteRef.current = timing and timing.onComplete or nil
			local easeOptions

			if timing then
				easeOptions = {
					duration = timing.duration or defaultTransition.duration,
					easingStyle = timing.easingStyle,
				}
			else
				easeOptions = nil
			end
			setUDim2({
				xScale = ReactOtter.ease(validateNumber(target.X.Scale), easeOptions), -- inferred equivalent call
				xOffset = ReactOtter.ease(validateNumber(target.X.Offset), easeOptions), -- inferred equivalent call
				yScale = ReactOtter.ease(validateNumber(target.Y.Scale), easeOptions), -- inferred equivalent call
				yOffset = ReactOtter.ease(validateNumber(target.Y.Offset), easeOptions), -- inferred equivalent call
			})
		end

		return mapped, fn
	elseif typeof(value2) == "Vector2" then
		local animatedBinding, setVector2 = ReactOtter.useAnimatedBinding({
			x = validateNumber(value2.X), -- inferred equivalent call
			y = validateNumber(value2.Y), -- inferred equivalent call
		}, callback)

		local mapped = animatedBinding:map(function(vector)
			return Vector2.new(vector.x, vector.y)
		end)

		local function fn(target, timing)
			if not target then
				return
			end

			if typeof(target) ~= "Vector2" then
				warn("Expected Vector2 target but got", typeof(target))
				return
			end

			onCompleteRef.current = timing and timing.onComplete or nil
			local easeOptions

			if timing then
				easeOptions = {
					duration = timing.duration or defaultTransition.duration,
					easingStyle = timing.easingStyle,
				}
			else
				easeOptions = nil
			end
			setVector2({
				x = ReactOtter.ease(validateNumber(target.X), easeOptions), -- inferred equivalent call
				y = ReactOtter.ease(validateNumber(target.Y), easeOptions), -- inferred equivalent call
			})
		end

		return mapped, fn
	elseif typeof(value2) == "Color3" then
		local animatedBinding, setColor3 = ReactOtter.useAnimatedBinding({
			r = validateNumber(value2.R), -- inferred equivalent call
			g = validateNumber(value2.G), -- inferred equivalent call
			b = validateNumber(value2.B), -- inferred equivalent call
		}, callback)

		local mapped = animatedBinding:map(function(value)
			return Color3.new(value.r, value.g, value.b)
		end)

		local function fn(target, timing)
			if not target then
				return
			end

			if typeof(target) ~= "Color3" then
				warn("Expected Color3 target but got", typeof(target))
				return
			end

			onCompleteRef.current = timing and timing.onComplete or nil
			local easeOptions

			if timing then
				easeOptions = {
					duration = timing.duration or defaultTransition.duration,
					easingStyle = timing.easingStyle,
				}
			else
				easeOptions = nil
			end
			setColor3({
				r = ReactOtter.ease(validateNumber(target.R), easeOptions), -- inferred equivalent call
				g = ReactOtter.ease(validateNumber(target.G), easeOptions), -- inferred equivalent call
				b = ReactOtter.ease(validateNumber(target.B), easeOptions), -- inferred equivalent call
			})
		end
		return mapped, fn
	elseif typeof(value2) == "number" then
		local animatedBinding, setValue = ReactOtter.useAnimatedBinding(validateNumber(value2), callback) -- inferred equivalent call

		local mapped = animatedBinding:map(function(value: number)
			return value
		end)

		local function fn(target, timing)
			if typeof(target) ~= "number" then
				return
			end

			onCompleteRef.current = timing and timing.onComplete or nil
			local easeOptions

			if timing then
				easeOptions = {
					duration = timing.duration or defaultTransition.duration,
					easingStyle = timing.easingStyle,
				}
			else
				easeOptions = nil
			end
			setValue(ReactOtter.ease(target, easeOptions))
		end

		return mapped, fn
	end
	warn("Unsupported type for animated value:", typeof(value2))
	return React.createBinding(value2), function() end
end

return useAnimatedValue