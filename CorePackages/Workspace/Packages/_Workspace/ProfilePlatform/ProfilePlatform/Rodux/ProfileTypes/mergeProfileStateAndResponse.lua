local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local Cryo = require(parent.Cryo)

local Enums = require(ProfilePlatform.Common.Enums)
local Types = require(ProfilePlatform.Common.Types)
local getDeepValue = require(ProfilePlatform.Utils.getDeepValue)

local FFlagProfilePlatformEnableLazyLoadingComponents = require(ProfilePlatform.Flags.FFlagProfilePlatformEnableLazyLoadingComponents)

return function(p, data, options)
	local deepValue = getDeepValue(p, `{data.profileId}`) or {}

	local componentOrdering
	if FFlagProfilePlatformEnableLazyLoadingComponents and data.onlyEssentialComponents then
		componentOrdering = deepValue.componentOrdering or data.componentOrdering
	else
		componentOrdering = data.componentOrdering or deepValue.componentOrdering
	end

	local components = deepValue.components or {}
	local nones = {}
	local options2 = options or {}
	for _, option in options2 do
		nones[option] = Cryo.None
	end
	local joined = Cryo.Dictionary.join(components, data.components, nones)

	local v = {
		profileType = data.profileType,
		profileId = data.profileId,
		componentOrdering = componentOrdering,
		components = joined,
	}

	return Cryo.Dictionary.join(p, { [data.profileId] = v })
end