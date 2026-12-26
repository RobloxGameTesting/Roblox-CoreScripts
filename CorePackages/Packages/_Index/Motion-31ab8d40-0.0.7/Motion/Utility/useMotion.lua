-- 5 of 5 functions are the same as in Motion 0.0.7 (Roblox, MIT) and take their names from there

local Utility = script.Parent
local Motion = Utility.Parent
local Packages = Motion.Parent
local React = require(Packages.React)
local useAnimatedValue = require(Utility.useAnimatedValue)
local Types = require(Motion.Types)
local TimingConfigs = require(Utility.TimingConfigs)
local TransitionPreset = require(Motion.Enums.TransitionPreset)

local function useMotion(initialState)
	local animatedValues = {}
	local animators = {}

	local delayedAnimationsRef = React.useRef({})

	for propName, initialValue in initialState do
		if type(initialValue) ~= "table" or propName ~= "transition" then
			animatedValues[propName], animators[propName] = useAnimatedValue(initialValue)
		end
	end

	local function animate(newState, options)
		if not newState then
			return
		end

		local totalProperties = 0
		local completedProps = {}
		for propName in animators do
			if propName ~= "transition" and newState[propName] ~= nil then
				totalProperties += 1
			end
		end

		local completedCount = 0

		local function propertyOnComplete(propName: string) -- 1 equivalent call inferred from this helper
			completedProps[propName] = newState[propName]
			completedCount += 1

			if options and options.onAnimationComplete then
				options.onAnimationComplete(propName)
			end

			if completedCount == totalProperties and options and options.onAnimationComplete then
				options.onAnimationComplete(true)
			end
		end

		for propName, animator in animators do
			if propName ~= "transition" and newState[propName] ~= nil then
				if delayedAnimationsRef.current[propName] then
					local thread = delayedAnimationsRef.current[propName]
					if thread then
						task.cancel(thread)
					end
					delayedAnimationsRef.current[propName] = nil
				end

				local transitionTable = newState.transition
					or { [TransitionPreset.Default] = TimingConfigs.getDefaultTransition() }
				local transitionConfig = transitionTable[propName]
					or transitionTable[TransitionPreset.Default]
					or TimingConfigs.getDefaultTransition()

				local clonedTransitionConfig = table.clone(transitionConfig)

				function clonedTransitionConfig.onComplete()
					propertyOnComplete(propName) -- inferred equivalent call
				end

				local delay = clonedTransitionConfig.delay or 0

				if delay > 0 then
					local thread = task.delay(delay, function()
						delayedAnimationsRef.current[propName] = nil

						animator(newState[propName], clonedTransitionConfig)
					end)

					delayedAnimationsRef.current[propName] = thread
				else
					animator(newState[propName], clonedTransitionConfig)
				end
			end
		end
	end

	return animatedValues, animate
end

return useMotion