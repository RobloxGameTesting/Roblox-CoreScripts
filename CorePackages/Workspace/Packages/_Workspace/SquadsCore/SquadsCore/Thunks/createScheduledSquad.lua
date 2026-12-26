local SquadsCore = script:FindFirstAncestor("SquadsCore")

local createScheduledSquad = require(SquadsCore.NetworkRequests.createScheduledSquad)
local SquadPromptType = require(SquadsCore.Enums.SquadPromptType)
local Types = require(SquadsCore.Types)

return function(p, callback, callback2)
	return function(p2)
		local function fn(p: number)
			callback(p2, {
				promptType = if p == 409 then SquadPromptType.ScheduledSquadConflict else SquadPromptType.Error,
			})
		end

		createScheduledSquad(p, callback2, fn)
	end
end