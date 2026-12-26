local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local ToastNotification = script:FindFirstAncestor("ToastNotification")
local parent = ToastNotification.Parent

local React = require(parent.React)

local function useKeyCodeHold(keyCode, duration: number, p: number, callback, flag: boolean?)
	local holding, setHolding = React.useState(false)
	local holdProgress, setHoldProgress = React.useBinding(0)
	local ref = React.useRef(nil)

	React.useEffect(function()
		if flag then
			return
		end

		local inputBeganConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if gameProcessed then
				return
			end

			if input.KeyCode == keyCode then
				setHolding(true)
			end
		end)

		local inputEndedConnection = UserInputService.InputEnded:Connect(function(input)
			if input.KeyCode == keyCode then
				setHolding(false)
			end
		end)

		return function()
			inputBeganConnection:Disconnect()
			inputEndedConnection:Disconnect()
			setHolding(false)
		end
	end, { flag, keyCode })

	React.useEffect(function()
		if not holding then
			return
		end

		local function disconnect() -- 3 equivalent calls inferred from this helper
			if ref.current then
				ref.current:Disconnect()
				ref.current = nil
			end
		end

		local elapsed = 0
		ref.current = RunService.Heartbeat:Connect(function(dt)
			elapsed += dt

			if elapsed < duration then
				return
			end

			if p == 0 then
				disconnect() -- inferred equivalent call
				callback()
				return
			end

			local clamped = math.clamp((elapsed - duration) / p, 0, 1)
			setHoldProgress(clamped)

			if clamped >= 1 then
				disconnect() -- inferred equivalent call
				callback()
			end
		end)

		return function()
			disconnect() -- inferred equivalent call
			setHoldProgress(0)
		end
	end, { holding, callback, duration, p })

	return {
		holding = holding,
		holdProgress = holdProgress,
	}
end

return useKeyCodeHold