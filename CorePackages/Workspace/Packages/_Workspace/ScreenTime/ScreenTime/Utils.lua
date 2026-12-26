local parent = script:FindFirstAncestor("ScreenTime").Parent
local ArgCheck = require(parent.ArgCheck)
local Logging = require(parent.AppCommonLib).Logging

local Utils = {
	globalGetter = nil,
	globalSetter = nil,
}

function Utils.new(p, options)
	ArgCheck.isType(options.globalGetter, "function", "globalGetter")
	ArgCheck.isType(options.globalSetter, "function", "globalSetter")
	local self = {
		globalGetter = options.globalGetter,
		globalSetter = options.globalSetter,
	}
	setmetatable(self, p)
	p.__index = p
	return self
end

function Utils:isLockedOut(): boolean
	ArgCheck.isType(self.globalGetter, "function", "globalGetter")
	return self.globalGetter("ScreenTime.lockedOut") == "true"
end

function Utils:setLockedOut()
	Logging.warn("Utils setLockedOut")
	ArgCheck.isType(self.globalSetter, "function", "globalSetter")
	self.globalSetter("ScreenTime.lockedOut", "true")
end

return Utils