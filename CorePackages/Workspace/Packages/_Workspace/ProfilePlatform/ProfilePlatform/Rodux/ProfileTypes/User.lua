local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local Rodux = require(parent.Rodux)

local Enums = require(ProfilePlatform.Common.Enums)
local Types = require(ProfilePlatform.Common.Types)
local getProfilePlatform = require(ProfilePlatform.Networking.getProfilePlatform)
local mergeProfileStateAndResponse = require(ProfilePlatform.Rodux.ProfileTypes.mergeProfileStateAndResponse)
local FFlagProfilePlatformGracefulVisibility = require(ProfilePlatform.Flags.FFlagProfilePlatformGracefulVisibility)

local Component = require(ProfilePlatform.Types.Component)

local v = {}

return Rodux.createReducer(v, {
	[getProfilePlatform.Succeeded.name] = function(p, p2)
		local responseBody = p2.responseBody
		if responseBody.profileType ~= Enums.ProfileTypes.User then
			return p
		end

		local list
		if FFlagProfilePlatformGracefulVisibility and responseBody.onlyEssentialComponents ~= true then
			local components
			if p2.postBody and p2.postBody.components then
				components = p2.postBody.components
			else
				components = {}
			end

			for _, component in components do
				if
					component.component == Enums.Components.Friends
					and responseBody.components[Enums.Components.Friends] == nil
				then
					list = { Enums.Components.Friends }
					break
				end
			end
		end

		return mergeProfileStateAndResponse(p, responseBody, list)
	end,
})