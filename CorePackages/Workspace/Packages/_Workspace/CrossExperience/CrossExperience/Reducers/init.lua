local CrossExperience = script:FindFirstAncestor("CrossExperience")
local dependencies = require(CrossExperience.dependencies)

local Rodux = dependencies.Rodux

local Participants = require(script.Participants)
local Experience = require(script.Experience)

return function(p)
	local participants
	local experience
	if p and p.Participants then
		participants = p.Participants
	end
	if p and p.Experience then
		experience = p.Experience
	end

	return Rodux.combineReducers({
		Participants = Participants(participants),
		Experience = Experience(experience),
	})
end