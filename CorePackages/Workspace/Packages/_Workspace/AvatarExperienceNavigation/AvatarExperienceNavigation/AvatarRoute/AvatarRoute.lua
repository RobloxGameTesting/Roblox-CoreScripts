local AvatarExperienceNavigation = script:FindFirstAncestor("AvatarExperienceNavigation")
local parent = AvatarExperienceNavigation.Parent
local t = require(parent.t)
local RouteInfo = require(script.Parent.RouteInfo)
local Types = require(script.Parent.Types)

local AvatarRoute = {}
AvatarRoute.__index = AvatarRoute
AvatarRoute.maxPreviousCount = 2

AvatarRoute.Interface = t.strictInterface({
	current = RouteInfo.Interface,
	previousPages = t.optional(t.array(RouteInfo.Interface)),
	opaque = RouteInfo.Interface,
	isVisible = t.boolean,
	isOverlayVisible = t.boolean,
})

function AvatarRoute.new(options)
	local self = {
		current = options.current or RouteInfo.EMPTY,
		previousPages = options.previousPages or {},
		opaque = options.opaque or RouteInfo.EMPTY,
		isVisible = options.isVisible or false,
		isOverlayVisible = options.isOverlayVisible or false,
	}
	setmetatable(self, AvatarRoute)
	return self
end

function AvatarRoute:__tostring()
	local current = self.current
	local opaque = self.opaque
	local text = "AvatarRoute["
	text ..= self.isVisible and "Visible" or "Not Visible"
	text ..= self.isOverlayVisible and " *Overlay" or ""
	text ..= ", " .. tostring(current)
	if current.name ~= opaque.name then
		text ..= ", opaque: " .. tostring(opaque)
	end
	return text .. "]"
end

function AvatarRoute.__eq(a, b): boolean
	if not a or not b then
		return false
	elseif rawequal(a, b) then
		return true
	end
	return a.isVisible == b.isVisible
		and a.isOverlayVisible == b.isOverlayVisible
		and a.current == b.current
		and a.opaque == b.opaque
end

return AvatarRoute