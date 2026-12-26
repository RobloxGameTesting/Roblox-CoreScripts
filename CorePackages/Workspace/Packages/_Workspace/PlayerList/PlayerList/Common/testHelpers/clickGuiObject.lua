local VirtualInputManager = game:GetService("VirtualInputManager")

local function clickGuiObject(instance)
	local screenGui = instance:FindFirstAncestorOfClass("ScreenGui")
	local instance2 = screenGui or Instance.new("ScreenGui")
	local flag = screenGui == nil
	local v
	if flag then
		instance2.Parent = game:GetService("CoreGui")
		local v2 = instance
		while v2.Parent ~= nil and v2.Parent.Parent ~= game do
			v2 = v2.Parent
		end
		v = v2
		v2.Parent = instance2
	end

	VirtualInputManager:WaitForInputEventsProcessed()
	local absolutePosition = instance.AbsolutePosition
	local absoluteSize = instance.AbsoluteSize
	local x = absolutePosition.X + absoluteSize.X / 2
	local y = absolutePosition.Y + absoluteSize.Y / 2

	local activated = false
	local activatedConnection = instance.Activated:Connect(function()
		activated = true
	end)

	VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, nil, 1)
	VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, nil, 1)
	VirtualInputManager:WaitForInputEventsProcessed()

	if not activated then
		VirtualInputManager:SendTouchEvent(1, 0, x, y)
		VirtualInputManager:SendTouchEvent(1, 2, x, y)
		VirtualInputManager:WaitForInputEventsProcessed()
	end

	activatedConnection:Disconnect()

	if flag then
		if v then
			v.Parent = nil
		end
		instance2:Destroy()
	end
end

return clickGuiObject