local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Signals = require(parent.Signals)
local DataHydrationUtils = require(parent.DataHydration).DataHydrationUtils
local createBuildModelSelectionStore = require(script.createBuildModelSelectionStore)

return Signals.createComputed(function()
	return createBuildModelSelectionStore(if game.GameId > 0 then DataHydrationUtils.getLocalPlayerUserId() else nil)
end)