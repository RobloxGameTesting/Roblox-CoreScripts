local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local DataHydration = require(parent.DataHydration)
local Types = require(ProfilePlatform.Components.ProfileTemplateSection.Types)

local function getInputData(input)
	local experiences = if typeof(input) == "table" then input.experiences else nil

	if typeof(experiences) ~= "table" then
		return nil
	end

	local experiences2 = {}
	local universeIds = {}
	for _, experience in experiences do
		if experience.universeId then
			local universeId = tostring(experience.universeId)
			table.insert(experiences2, { universe_id = universeId })
			table.insert(universeIds, universeId)
		end
	end
	if #experiences2 == 0 then
		return nil
	end

	DataHydration.Game.getGameInfoStore(false).getAndFetchGameInfos(universeIds)
	DataHydration.Game.getVotesStore(false).getAndFetchVotes(universeIds)
	return { experiences = experiences2 }
end

return {
	robloxComponentType = "ProfileFavoritesCarousel",
	getInputData = getInputData,
}