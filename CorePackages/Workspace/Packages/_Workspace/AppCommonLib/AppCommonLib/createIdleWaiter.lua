local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local set = {
	[Enum.UserInputType.MouseMovement] = true,
	[Enum.UserInputType.Accelerometer] = true,
	[Enum.UserInputType.Gyro] = true,
	[Enum.UserInputType.Focus] = true,
	[Enum.UserInputType.None] = true,
}

local function createIdleWaiter(data)
	local idleSeconds = if data ~= nil and data.idleSeconds ~= nil then data.idleSeconds else 1

	local longFrameSeconds = if data ~= nil and data.longFrameSeconds ~= nil then data.longFrameSeconds else 0.05

	local inputBegan
	if data ~= nil and data.inputBegan ~= nil then
		inputBegan = data.inputBegan
	else
		inputBegan = UserInputService.InputBegan
	end
	local inputChanged
	if data ~= nil and data.inputChanged ~= nil then
		inputChanged = data.inputChanged
	else
		inputChanged = UserInputService.InputChanged
	end
	local heartbeat
	if data ~= nil and data.heartbeat ~= nil then
		heartbeat = data.heartbeat
	else
		heartbeat = RunService.Heartbeat
	end
	local clock = if data ~= nil and data.clock ~= nil then data.clock else os.clock

	local v = clock()
	local result = clock()

	local function onInput(input)
		if not set[input.UserInputType] then
			v = clock()
		end
	end

	local connections = {
		inputBegan:Connect(onInput),
		inputChanged:Connect(onInput),
		heartbeat:Connect(function(x: number)
			result = clock()
			if x > longFrameSeconds then
				v = result
			end
		end),
	}

	local function isIdle(): boolean
		local result2 = clock()

		if result2 - result > longFrameSeconds then
			return false
		end
		return result2 - v >= idleSeconds
	end

	local function destroy()
		for _, connection in connections do
			connection:Disconnect()
		end
	end

	return {
		isIdle = isIdle,
		destroy = destroy,
	}
end

return createIdleWaiter