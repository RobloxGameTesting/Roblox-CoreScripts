local Squads = script:FindFirstAncestor("Squads")

local dependencies = require(Squads.dependencies)

local squadCoordinationUIChangesExperimentation = dependencies.SocialExperiments.SquadCoordinationUIChangesExperimentation

return squadCoordinationUIChangesExperimentation.getPartyCoordinationUiChangesEnabled()