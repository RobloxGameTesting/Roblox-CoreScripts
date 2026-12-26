local parent = script.Parent.Parent
local parent2 = parent.Parent

local Signals = require(parent2.Signals)

local LeaderboardStore = require(parent2.LeaderboardStore)

local function getSortedPlayerInstances(items)
	local sortedPlayerInstances = {}

	for _, item in items do
		for _, playerInstance in item.players do
			table.insert(sortedPlayerInstances, {
				teamId = item.teamId,
				teamOrder = item.order(false),
				playerOrder = playerInstance.order(false),
				playerInstance = playerInstance,
			})
		end
	end

	table.sort(sortedPlayerInstances, function(a, b): boolean
		if a.teamOrder == b.teamOrder then
			return a.playerOrder < b.playerOrder
		end
		return a.teamOrder < b.teamOrder
	end)

	return sortedPlayerInstances
end

local function getNextPlayerInstance(items, p, teamId)
	local sortedPlayerInstances = getSortedPlayerInstances(items)
	local playerInstance

	for i, sortedPlayerInstance in sortedPlayerInstances do
		if sortedPlayerInstance.playerInstance.userId == p.userId then
			if sortedPlayerInstance.playerInstance.object ~= p.object then
				return sortedPlayerInstance.playerInstance
			end

			local sortedPlayerInstance2 = if i - 1 > 0 then sortedPlayerInstances[i - 1] else nil
			local sortedPlayerInstance3 = if i + 1 <= #sortedPlayerInstances then sortedPlayerInstances[i + 1] else nil

			if sortedPlayerInstance3 then
				if
					sortedPlayerInstance3.teamId == teamId
					or not sortedPlayerInstance2
					or sortedPlayerInstance2.teamId ~= teamId
				then
					playerInstance = sortedPlayerInstance3.playerInstance
				else
					playerInstance = sortedPlayerInstance2.playerInstance
				end
			elseif sortedPlayerInstance2 then
				playerInstance = sortedPlayerInstance2.playerInstance
			end
		end
	end

	return playerInstance
end

local function getFirstPlayerInstance(items)
	local firstPlayerInstance
	local maxOrder = math.huge

	for _, item in items do
		if not next(item.players) then
			continue
		end

		local order = item.order(false)
		if firstPlayerInstance and order > maxOrder then
			continue
		end

		for _, player in item.players do
			if not firstPlayerInstance or player.order(false) < firstPlayerInstance.order(false) then
				firstPlayerInstance = player
				maxOrder = order
			end
		end
	end

	return firstPlayerInstance
end

return {
	getNextPlayerInstance = getNextPlayerInstance,
	getFirstPlayerInstance = getFirstPlayerInstance,
}