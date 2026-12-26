local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local Rodux = require(parent.Rodux)

local Enums = require(ProfilePlatform.Common.Enums)
local Types = require(ProfilePlatform.Common.Types)
local getProfilePlatform = require(ProfilePlatform.Networking.getProfilePlatform)
local mergeProfileStateAndResponse = require(ProfilePlatform.Rodux.ProfileTypes.mergeProfileStateAndResponse)

local v = {}

return Rodux.createReducer(v, {
	[getProfilePlatform.Succeeded.name] = function(p, p2)
		local responseBody = p2.responseBody
		if responseBody.profileType ~= Enums.ProfileTypes.Community then
			return p
		end
		return mergeProfileStateAndResponse(p, responseBody)
	end,
})