local UserLib = script:FindFirstAncestor("UserLib")
local parent = UserLib.Parent

local makeActionCreator = require(parent.Rodux).makeActionCreator

local DateTime = require(parent.Time).DateTime

return makeActionCreator(
	script.Name,
	function(userId, presence, lastLocation, placeId, rootPlaceId, gameInstanceId, p, universeId, previousUniverseId)
		local unixTimestamp = 0
		if p ~= nil then
			local dateTime = DateTime.fromIsoDate(p)
			if dateTime ~= nil then
				unixTimestamp = dateTime:GetUnixTimestamp()
			end
		end

		return {
			userId = userId,
			presence = presence,
			lastLocation = lastLocation,
			placeId = placeId,
			rootPlaceId = rootPlaceId,
			gameInstanceId = gameInstanceId,
			lastOnline = unixTimestamp,
			universeId = universeId,
			previousUniverseId = previousUniverseId,
		}
	end
)