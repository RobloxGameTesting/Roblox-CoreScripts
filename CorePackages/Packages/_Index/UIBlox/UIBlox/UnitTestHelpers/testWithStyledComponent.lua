local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")

local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local Roact = require(parent3.Roact)
local dumpInstanceTree = require(parent.dumpInstanceTree)

local mockStyleComponent = require(parent2.Utility.mockStyleComponent)

local function testWithStyledComponent(p, props, callback)
	local element = Roact.createElement("ScreenGui", {
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, {
		StyleProvider = mockStyleComponent({ TestComponent = Roact.createElement(p, props) }),
	})

	local childName = ("TestApp-%s"):format(HttpService:GenerateGUID())
	local tree = Roact.mount(element, CoreGui, childName)
	local text = ("game.CoreGui.%s.Children.TestComponent"):format(childName)

	local success, result = pcall(function()
		callback(text)
	end)

	if not success then
		print("Test instance tree:")
		dumpInstanceTree(CoreGui:FindFirstChild(childName))
		print("Test instance tree end\n")
	end

	Roact.unmount(tree)

	if not success then
		error(result)
	end
end

return testWithStyledComponent