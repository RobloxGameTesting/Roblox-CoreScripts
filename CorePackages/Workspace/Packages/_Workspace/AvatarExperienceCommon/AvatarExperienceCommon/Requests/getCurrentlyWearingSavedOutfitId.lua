local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local Http = require(parent.Http)
local HttpClient = require(parent.HttpClient)

local function getCurrentlyWearingSavedOutfitId(network)
	local url = `{Http.Url.AVATAR_URL}v1/avatar/currently-wearing-saved-outfit`

	return HttpClient.asPromise(HttpClient.fetch({
		method = "GET",
		url = url,
		analyticsKey = "avatar-experience.get-currently-wearing-saved-outfit",
		legacy = true,
		network = network,
		decode = function(p): string?
			local savedOutfitId = p.savedOutfitId
			return if savedOutfitId ~= nil then tostring(savedOutfitId) else nil
		end,
	}))
end

return getCurrentlyWearingSavedOutfitId