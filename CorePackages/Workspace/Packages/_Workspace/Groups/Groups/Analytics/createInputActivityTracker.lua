local set = {
	[Enum.UserInputType.Keyboard] = true,
	[Enum.UserInputType.MouseButton1] = true,
	[Enum.UserInputType.MouseButton2] = true,
	[Enum.UserInputType.MouseButton3] = true,
	[Enum.UserInputType.Touch] = true,
}

local set2 = {
	[Enum.UserInputType.MouseWheel] = true,
	[Enum.UserInputType.Touch] = true,
}

local function defaultInputSource() -- 1 equivalent call inferred from this helper
	local UserInputService = game:GetService("UserInputService")
	return UserInputService
end

local function createInputActivityTracker(input)
	local clock = input.clock
	local inputSource = input.inputSource or defaultInputSource() -- inferred equivalent call
	local clock2 = clock()

	local function markAction() -- 2 equivalent calls inferred from this helper
		clock2 = clock()
	end

	local connections = {
		inputSource.InputBegan:Connect(function(input)
			if set[input.UserInputType] then
				markAction() -- inferred equivalent call
			end
		end),
		inputSource.InputChanged:Connect(function(input)
			if set2[input.UserInputType] then
				markAction() -- inferred equivalent call
			end
		end),
	}

	return {
		reset = markAction,
		getTimeSinceLastAction = function(): number
			return math.max(0, clock() - clock2)
		end,
		dispose = function()
			for _, connection in connections do
				connection:Disconnect()
			end
		end,
	}
end

return createInputActivityTracker