local AvatarExperienceNavigation = script:FindFirstAncestor("AvatarExperienceNavigation")
local parent = AvatarExperienceNavigation.Parent
local React = require(parent.React)
local Types = require(AvatarExperienceNavigation.AvatarRoute.Types)
local AvatarScreen = require(AvatarExperienceNavigation.Enums.AvatarScreen)
local AvatarRouteContext = require(AvatarExperienceNavigation.AvatarRoute.Context.AvatarRouteContext)
local AvatarRoute = require(AvatarExperienceNavigation.AvatarRoute.AvatarRoute)

local function avatarRouteFromString(name: string)
	local v = {
		name = name,
		key = name,
		params = {},
	}
	return AvatarRoute.new({
		current = v,
		previousPages = { v },
		opaque = v,
		isVisible = true,
		isOverlayVisible = false,
	})
end

local function avatarRouteFromTable(options)
	options = options or {}
	local current = options.current or {}
	local previous = options.previous or {}
	local opaque = options.opaque or {}
	local name = current.name or AvatarScreen.None
	local previousName = previous.name or AvatarScreen.None
	local opaqueName = opaque.name or AvatarScreen.None
	return AvatarRoute.new({
		current = {
			name = name,
			key = current.key or name,
			params = current.params or {},
		},
		previousPages = {
			{
				name = previousName,
				key = previous.key or previousName,
				params = previous.params or {},
			},
		},
		opaque = {
			name = opaqueName,
			key = opaque.key or opaqueName,
			params = opaque.params or {},
		},
		isVisible = options.isVisible ~= false,
		isOverlayVisible = options.isOverlayVisible == true,
	})
end

return function(p, value)
	local value2 = if type(value) == "string" then avatarRouteFromString(value) else avatarRouteFromTable(value)

	return React.forwardRef(function(p2, ref)
		local clone = table.clone(p2)
		clone.ref = ref
		return React.createElement(AvatarRouteContext.Provider, { value = value2 }, {
			component = React.createElement(p, clone),
		})
	end)
end