local parent = script.Parent.Parent
local parent2 = parent.Parent

local RoactAppExperiment = require(parent2.RoactAppExperiment)
local SharedFlags = require(parent2.SharedFlags)

local useUserExperiment = RoactAppExperiment.useUserExperiment
local FStringPaginatedCarouselExperimentLayer = SharedFlags.FStringPaginatedCarouselExperimentLayer

return {
	usePaginatedFriendsCarouselExperiment = function()
		local userExperiment = useUserExperiment(
			{ FStringPaginatedCarouselExperimentLayer },
			function(fStringPaginatedCarouselExperimentLayers)
				local fStringPaginatedCarouselExperimentLayer = fStringPaginatedCarouselExperimentLayers[FStringPaginatedCarouselExperimentLayer]
					or {}
				return fStringPaginatedCarouselExperimentLayer.friendsSortVariant
			end
		)

		return true, userExperiment
	end,
}