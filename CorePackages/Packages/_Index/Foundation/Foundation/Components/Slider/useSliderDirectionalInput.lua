local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Services = require(Foundation.Utility.Wrappers.Services)

local SliderStepDirection = require(Foundation.Components.InternalSlider.SliderStepDirection)

local SliderStepSize = require(Foundation.Components.InternalSlider.SliderStepSize)

local Flags = require(Foundation.Utility.Flags)
local calculateAdjacentStepValue = require(Foundation.Components.InternalSlider.calculateAdjacentStepValue)
local calculateDirectionalStepValue = require(script.Parent.calculateDirectionalStepValue)
local constants = require(Foundation.Components.InternalSlider.constants)

local function getStepForKeyCode(keyCode, flag: boolean)
	if not Flags.FoundationSliderCapture then
		if table.find(constants.coarseIncrement, keyCode) then
			return { sign = 1, size = SliderStepSize.Page }
		elseif table.find(constants.coarseDecrement, keyCode) then
			return { sign = -1, size = SliderStepSize.Page }
		end
	end

	local key = flag and "vertical" or "horizontal"
	if table.find(constants.stepIncrement[key], keyCode) then
		return { sign = 1, size = SliderStepSize.Step }
	elseif table.find(constants.stepDecrement[key], keyCode) then
		return { sign = -1, size = SliderStepSize.Step }
	end

	return nil
end

local function isExitKey(keyCode): boolean -- 1 equivalent call inferred from this helper
	return table.find(constants.exit, keyCode) ~= nil
end

local function getRepeatInterval(count: number, step: number?): number -- 1 equivalent call inferred from this helper
	if not Flags.FoundationSliderCapture or step ~= nil and step > 0 then
		return 0.1
	elseif count >= 15 then
		return 0.03
	elseif count >= 5 then
		return 0.06
	end
	return 0.1
end

local function useSliderDirectionalInput(flag: boolean, step: number?, range: NumberRange, flag2: boolean, handlers)
	local ref = React.useRef({
		step = step,
		range = range,
		handlers = handlers,
	})
	ref.current = {
		step = step,
		range = range,
		handlers = handlers,
	}

	React.useEffect(function()
		if not flag then
			return
		end

		local lastInput
		local lastSign = 0
		local lastValue = SliderStepSize.Step
		local thread
		local lastSign2 = 0
		local v = 0

		local function performStep(sign: number, p)
			local current = ref.current
			local v
			if sign > 0 then
				v = SliderStepDirection.Increment
			else
				v = SliderStepDirection.Decrement
			end
			current.handlers.onStep(
				if Flags.FoundationSliderCapture then calculateAdjacentStepValue(
					current.handlers.getValue(),
					v,
					current.range,
					current.step,
					p
				) else calculateDirectionalStepValue(
					current.handlers.getValue(),
					v,
					current.range,
					current.step,
					p
				)
			)
		end

		local function stopStepping(input) -- 5 equivalent calls inferred from this helper
			if input ~= nil and input ~= lastInput then
				return
			end
			lastInput = nil
			lastSign = 0
			if thread then
				task.cancel(thread)
				thread = nil
			end
		end

		local function startStepping(input, sign: number, p)
			if input == lastInput and sign == lastSign and p == lastValue then
				return
			end
			stopStepping(nil) -- inferred equivalent call

			lastInput = input
			lastSign = sign
			lastValue = p

			performStep(sign, p)

			thread = task.spawn(function()
				task.wait(0.4)
				local count = 0
				while lastInput == input and lastSign == sign and lastValue == p do
					performStep(sign, p)
					count += 1
					task.wait(getRepeatInterval(count, ref.current.step)) -- inferred equivalent call
				end
			end)
		end

		local function evaluateInput(input)
			if Flags.FoundationSliderCapture and isExitKey(input.KeyCode) then -- inferred equivalent call
				local onExit = ref.current.handlers.onExit
				if onExit then
					onExit()
				end
				return
			end

			local step = getStepForKeyCode(input.KeyCode, flag2)
			if step then
				startStepping(input, step.sign, step.size)
				return
			end

			if table.find(constants.analogStep, input.KeyCode) then
				local v2 = if flag2 then input.Position.Y else input.Position.X
				if math.abs(v2) >= constants.thumbstickDeadzone then
					local sign = if v2 > 0 then 1 else -1
					local flag = lastSign2 ~= 0 and sign ~= lastSign2
					v = if flag then v + 1 else 0

					if Flags.FoundationSliderCapture and flag and v < 3 then
						stopStepping(input) -- inferred equivalent call
					else
						lastSign2 = sign
						startStepping(input, sign, SliderStepSize.Step)
					end
				else
					lastSign2 = 0
					v = 0
					stopStepping(input) -- inferred equivalent call
				end
			end
		end

		local function handleInputEnded(input)
			if table.find(constants.analogStep, input.KeyCode) then
				lastSign2 = 0
				v = 0
			end
			stopStepping(input) -- inferred equivalent call
		end

		local connections = {
			Services.UserInputService.InputBegan:Connect(evaluateInput),
			Services.UserInputService.InputChanged:Connect(evaluateInput),
			Services.UserInputService.InputEnded:Connect(handleInputEnded),
		}

		return function()
			stopStepping(nil) -- inferred equivalent call
			for _, connection in connections do
				connection:Disconnect()
			end
		end
	end, { flag, flag2 })
end

return useSliderDirectionalInput