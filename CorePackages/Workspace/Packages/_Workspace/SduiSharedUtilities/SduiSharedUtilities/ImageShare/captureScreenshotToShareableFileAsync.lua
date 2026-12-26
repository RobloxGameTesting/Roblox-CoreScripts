local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local screenshotInFlight = require(script.Parent.screenshotInFlight)

local function hideAppUi(keepVisible)
	local screenGuis = {}
	local function hide(screenGui) -- 2 equivalent calls inferred from this helper
		if screenGui.Enabled then
			screenGui.Enabled = false
			table.insert(screenGuis, screenGui)
		end
	end

	local luaAppScreenGui = CoreGui:FindFirstChild("LuaAppScreenGui")
	if luaAppScreenGui ~= nil and luaAppScreenGui:IsA("ScreenGui") then
		hide(luaAppScreenGui) -- inferred equivalent call
	end
	if keepVisible ~= nil then
		for _, screenGui in CoreGui:GetChildren() do
			if
				screenGui:IsA("ScreenGui")
				and screenGui ~= keepVisible
				and screenGui.DisplayOrder >= keepVisible.DisplayOrder
			then
				hide(screenGui) -- inferred equivalent call
			end
		end
	end

	local mouseIconEnabled = UserInputService.MouseIconEnabled
	UserInputService.MouseIconEnabled = false

	return function()
		for _, item in screenGuis do
			if item.Parent ~= nil then
				item.Enabled = true
			end
		end
		UserInputService.MouseIconEnabled = mouseIconEnabled
	end
end

local function resumeOnce(callback)
	local thread = coroutine.running()
	local done = false
	local flag = false
	local args

	local function settle(...)
		if done then
			return
		end
		done = true
		if flag then
			task.defer(thread, ...)
		else
			args = table.pack(...)
		end
	end
	local thread2 = task.delay(10, function()
		callback()
		settle(nil, "Timed out waiting for the screenshot")
	end)
	local function stopWaiting()
		pcall(task.cancel, thread2)
	end
	local function awaitResult()
		local currentArgs = args
		if currentArgs ~= nil then
			return table.unpack(currentArgs, 1, currentArgs.n)
		end
		flag = true
		return coroutine.yield()
	end
	return settle, stopWaiting, awaitResult
end

local function takeCoreGuiScreenshotAsync(screenshotReady, keepVisible, isCancelled)
	local currentStopWaiting
	local connection
	local heartbeatConnection
	local fn
	local flag = false

	local flag2 = false

	local function finishNativeCapture() -- 2 equivalent calls inferred from this helper
		if not flag then
			return
		end
		flag = false
		screenshotInFlight.setInFlight(false)
		if currentStopWaiting ~= nil then
			currentStopWaiting()
		end
		if connection ~= nil then
			connection:Disconnect()
		end
	end

	local function throwIfCancelled() -- 2 equivalent calls inferred from this helper
		if isCancelled ~= nil and isCancelled() then
			error("The screenshot was cancelled")
		end
	end

	local success, result = pcall(function()
		if screenshotInFlight.isInFlight() then
			error("A screenshot is already being saved")
		end
		throwIfCancelled() -- inferred equivalent call
		fn = hideAppUi(keepVisible)

		RunService.RenderStepped:Wait()
		throwIfCancelled() -- inferred equivalent call

		local settle, stopWaiting, awaitResult = resumeOnce(finishNativeCapture)
		currentStopWaiting = stopWaiting
		connection = screenshotReady:Connect(function(p: string)
			finishNativeCapture() -- inferred equivalent call
			settle(p, nil)
		end)

		flag = true
		screenshotInFlight.setInFlight(true)
		CoreGui:TakeScreenshot()

		if isCancelled ~= nil then
			heartbeatConnection = RunService.Heartbeat:Connect(function()
				if isCancelled() then
					flag2 = true
					settle(nil, "The screenshot was cancelled")
				end
			end)
		end

		local v, v2 = awaitResult()
		if type(v) ~= "string" or v == "" then
			error(tostring(v2 or "Screenshot failed"))
		end
		return v
	end)

	if not flag2 then
		finishNativeCapture() -- inferred equivalent call
	end
	if heartbeatConnection ~= nil then
		heartbeatConnection:Disconnect()
	end
	if fn ~= nil then
		fn()
	end
	if not success then
		error(result)
	end
	return result
end

local function captureScreenshotToShareableFileAsync(data)
	local screenshotReady
	if data ~= nil and data.screenshotReady ~= nil then
		screenshotReady = data.screenshotReady
	else
		screenshotReady = game.ScreenshotReady
	end
	return takeCoreGuiScreenshotAsync(
		screenshotReady,
		if data ~= nil then data.keepVisible else nil,
		if data ~= nil then data.isCancelled else nil
	)
end

return captureScreenshotToShareableFileAsync