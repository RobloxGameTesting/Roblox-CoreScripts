local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")

local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local FoundationProvider = require(parent3.Foundation).FoundationProvider

local Roact = require(parent3.Roact)

local dumpInstanceTree = require(parent.dumpInstanceTree)

local function TestApp(byChildren)
	return Roact.createElement(
		"ScreenGui",
		{ ZIndexBehavior = Enum.ZIndexBehavior.Sibling },
		byChildren[Roact.Children]
	)
end

local function testWithComponent(testComponent, callback)
	local element = Roact.createElement(TestApp, nil, {
		FoundationProvider = Roact.createElement(
			FoundationProvider,
			{ theme = "Dark" },
			{ TestComponent = testComponent }
		),
	})

	local childName = ("TestApp-%s"):format(HttpService:GenerateGUID(false))
	local tree = Roact.mount(element, CoreGui, childName)
	local text = ("game.CoreGui.%s.TestComponent"):format(childName)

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

return testWithComponent