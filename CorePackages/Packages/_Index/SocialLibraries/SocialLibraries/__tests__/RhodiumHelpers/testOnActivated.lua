local CoreGui = game:GetService("CoreGui")
local Packages = script:FindFirstAncestor("Packages")
local Rhodium = require(Packages.Dev.Rhodium)
local Roact = require(Packages.Roact)
local Element = Rhodium.Element
local XPath = Rhodium.XPath
local mockStyle = require(script.Parent.Parent.UnitTestHelpers.mockStyle)

return function(p)
	local flag = false

	local element = Roact.createElement("ScreenGui", {}, {
		buttonElement = Roact.createElement(p, {
			onActivated = function()
				flag = true
			end,
		}),
	})

	local result = mockStyle(element)

	local tree = Roact.mount(result, CoreGui, "TestRoot")
	local xPath = XPath.new("game.CoreGui.Children.buttonElement")

	local element2 = Element.new(xPath)

	assert(element2:getRbxInstance() ~= nil, "button was nil")

	element2:click()

	wait(0)

	assert(flag == true, "button was not activated")

	Roact.unmount(tree)
end