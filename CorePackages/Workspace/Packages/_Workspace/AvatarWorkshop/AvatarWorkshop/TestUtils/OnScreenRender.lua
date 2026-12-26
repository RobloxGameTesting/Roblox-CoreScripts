local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)
local ReactTestingLibrary = require(parent.Dev.ReactTestingLibrary)

local render = ReactTestingLibrary.render
local act = ReactTestingLibrary.act

local CoreGui = game:GetService("CoreGui")

local screenGuis = {}

local function renderOnScreen(p, value: number?, value2: number?)
	local screenGui = Instance.new("ScreenGui")
	screenGui.Parent = CoreGui
	table.insert(screenGuis, screenGui)

	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromOffset(value or 1000, value2 or 600)
	frame.Parent = screenGui

	local result = render(p, { container = frame })

	act(function()
		task.wait()
	end)
	act(function()
		task.wait()
	end)

	return result
end

local function cleanup()
	for _, instance in screenGuis do
		instance:Destroy()
	end
	table.clear(screenGuis)
end

return {
	render = renderOnScreen,
	cleanup = cleanup,
}