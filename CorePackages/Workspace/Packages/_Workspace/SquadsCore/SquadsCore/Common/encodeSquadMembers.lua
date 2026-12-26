local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local Cryo = require(parent.Cryo)

local encodeUserIds = require(SquadsCore.Common.encodeUserIds)

local function encodeSquadMembers(options)
	local mapped = Cryo.List.map(options or {}, function(option)
		return option.userId
	end)

	return encodeUserIds(mapped)
end

return encodeSquadMembers