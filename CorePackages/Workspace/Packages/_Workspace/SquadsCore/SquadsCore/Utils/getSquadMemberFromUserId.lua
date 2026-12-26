local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local Cryo = require(parent.Cryo)
local RoduxSquads = require(parent.RoduxSquads)

local function getSquadMemberFromUserId(p, userId: string)
	if p and p.members then
		local key = Cryo.List.findWhere(p.members, function(member)
			return member.userId == userId
		end)

		if key then
			return p.members[key]
		end
	end

	return nil
end

return getSquadMemberFromUserId