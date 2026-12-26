local AvatarExperienceNavigation = script:FindFirstAncestor("AvatarExperienceNavigation")
local parent = AvatarExperienceNavigation.Parent

local Roact = require(parent.Roact)
local Cryo = require(parent.Cryo)
local ArgCheck = require(parent.ArgCheck)
local ReactIs = require(parent.ReactIs)

local function withMappedNavigationParams(p, options)
	ArgCheck.assert(
		ReactIs.isValidElementType(p),
		"withMappedNavigationParams must be called with a Roact component (stateful or functional)"
	)
	local options2 = options or {}

	if options2.forwardRef == nil then
		options2.forwardRef = true
	end

	return function(p2)
		local params = p2.navigation.state.params or {}
		return Roact.createElement(
			p,
			Cryo.Dictionary.join(p2, params, {
				[Roact.Ref] = options2.forwardRef and p2[Roact.Ref] or Cryo.None,
			})
		)
	end
end

return withMappedNavigationParams