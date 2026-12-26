local AvatarExperienceNavigation = script:FindFirstAncestor("AvatarExperienceNavigation")
local parent = AvatarExperienceNavigation.Parent
local tutils = require(parent.tutils)
local t = require(parent.t)

local AvatarScreen = require(AvatarExperienceNavigation.Enums.AvatarScreen)
local Types = require(script.Parent.Types)

local RouteInfo = {}
RouteInfo.__index = RouteInfo

RouteInfo.Interface = t.strictInterface({
	name = t.string,
	key = t.string,
	params = t.table,
})

function RouteInfo.new(name: string, none: string, params)
	local self = {
		name = name,
		key = none,
		params = params or {},
	}
	setmetatable(self, RouteInfo)
	return self
end

RouteInfo.EMPTY = RouteInfo.new(AvatarScreen.None, AvatarScreen.None)

function RouteInfo:__tostring(): string
	return string.format("%s(key=%s)", self.name, tostring(self.key))
end

function RouteInfo.__eq(a, b)
	if rawequal(a, b) then
		return true
	end
	return a.key == b.key and a.name == b.name and tutils.shallowEqual(a.params, b.params, nil)
end

return RouteInfo