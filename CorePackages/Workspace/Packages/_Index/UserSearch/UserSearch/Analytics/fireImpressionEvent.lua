local EventNames = require(script.Parent.EventNames)
local getTileRowInSort = require(script.Parent.getTileRowInSort)

return function(data, callback)
	local impressions = data.impressions
	local entries = data.entries
	local startRowNumber = data.startRowNumber
	local itemsPerRow = data.itemsPerRow

	if not entries then
		return
	end

	local tilePos = {}
	local playerId = {}
	local playerName = {}
	local rowInSort = {}

	for i = 1, #impressions do
		local impression = impressions[i]
		local entry = entries[impression]

		if entry then
			table.insert(tilePos, impression)
			table.insert(playerId, entry.id)
			table.insert(playerName, entry.name)

			local tileRowInSort = getTileRowInSort(impression, startRowNumber, itemsPerRow)
			table.insert(rowInSort, tileRowInSort)
		end
	end

	callback(EventNames.PlayerTileImpressions, {
		tilePos = tilePos,
		playerId = playerId,
		playerName = playerName,
		rowInSort = rowInSort,
	})
end