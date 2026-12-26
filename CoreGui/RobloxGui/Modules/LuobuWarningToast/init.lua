local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")

local Roact = require(CorePackages.Packages.Roact)

local LuobuWarningToastComponent = require(script.LuobuWarningToastComponent)
local class = {}

class.__index = class

function class.new()
	local self = setmetatable({}, class)

	self.element = Roact.createElement(LuobuWarningToastComponent)

	self.root = Roact.mount(self.element, CoreGui, "LuobuWarningToast")

	task.delay(10, function()
		Roact.unmount(self.root)
	end)

	return self
end

return class.new()