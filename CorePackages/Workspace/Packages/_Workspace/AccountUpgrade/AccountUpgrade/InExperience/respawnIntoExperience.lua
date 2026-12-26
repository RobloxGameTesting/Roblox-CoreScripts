local functions = {
	getPlaceId = function()
		return game.PlaceId
	end,
	teleport = function(placeId: number)
		game:GetService("TeleportService"):Teleport(placeId)
	end,
}

local function respawnIntoExperience(p)
	local v = p or functions
	local placeId = v.getPlaceId()

	if placeId == 0 then
		warn("AccountUpgrade: cannot rejoin, PlaceId is 0")
		return false
	end

	local success, result = pcall(function()
		v.teleport(placeId)
	end)

	if not success then
		warn(`AccountUpgrade: rejoin failed, {tostring(result)}`)
	end

	return success
end

return respawnIntoExperience