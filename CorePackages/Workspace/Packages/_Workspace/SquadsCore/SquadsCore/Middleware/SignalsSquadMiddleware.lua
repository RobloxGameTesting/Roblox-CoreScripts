local SquadsCore = script:FindFirstAncestor("SquadsCore")

local NetworkingSquads = require(SquadsCore.Http.NetworkingSquads)
local GetSquadExperienceInviteStore = require(SquadsCore.Stores.GetSquadExperienceInviteStore)

local functions = {
	[NetworkingSquads.GetExperienceInvite.Succeeded.name] = function(p)
		GetSquadExperienceInviteStore(false).getExperienceInviteSucceeded(p.responseBody)
	end,
	[NetworkingSquads.VoteForExperienceInvite.Succeeded.name] = function(p)
		GetSquadExperienceInviteStore(false).voteForExperienceInviteSucceeded(p.responseBody)
	end,
}

local function SignalsSquadMiddleware(callback, _)
	return function(p)
		local result = callback(p)

		local fn = functions[p.type]
		if fn then
			fn(p)
		end

		return result
	end
end

return SignalsSquadMiddleware