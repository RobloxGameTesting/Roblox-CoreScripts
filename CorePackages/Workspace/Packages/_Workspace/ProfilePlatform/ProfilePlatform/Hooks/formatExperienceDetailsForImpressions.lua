local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local Cryo = require(parent.Cryo)

local Types = require(ProfilePlatform.Common.Types)

return function(p)
	if not p then
		return {}
	end

	return Cryo.Dictionary.map(p, function(p)
		return {
			id = p.experienceId,
			universeId = tonumber(p.experienceId),
			placeId = tonumber(p.rootPlaceId),
		}
	end)
end