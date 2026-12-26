local GameInfosRodux = script:FindFirstAncestor("GameInfosRodux")
local GameInfosReducer = require(GameInfosRodux.GameInfosReducer)
local AddGames = require(GameInfosRodux.AddGames)
local syncGameInfosToStore = require(GameInfosRodux.syncGameInfosToStore)

local parent = GameInfosRodux.Parent
local tutils = require(parent.tutils)
local DataHydration = require(parent.DataHydration)
local DiscoveryTypes = require(parent.DiscoveryTypes)

local function parseAndAddGameInfos(_, object, items, callback, callback2, callback3)
	local entry = object:getState().Personalization[GameInfosReducer.key]

	local byUniverseId = {}
	local universeIds = {}

	local byUniverseId2 = {}

	for _, item in items do
		local result = callback(item)

		result:match(function(p)
			local universeId = p.universeId
			byUniverseId2[universeId] = p

			local shallowEqual = tutils.shallowEqual(p, entry[universeId])
			if not shallowEqual then
				byUniverseId[universeId] = p
				if not callback3 or callback3(universeId) then
					table.insert(universeIds, universeId)
				end
			end

			if callback2 then
				callback2(item, p)
			end
		end)
			:matchError(function(p)
				warn(`parseAndAddGameInfos could not parse gameInfo: {p}`)
			end)
	end

	if next(byUniverseId) then
		object:dispatch(AddGames(byUniverseId))
	end

	if next(byUniverseId2) then
		syncGameInfosToStore(byUniverseId2)
	end

	if #universeIds > 0 then
		DataHydration.Game.getGameIconStore(false).getAndFetchGameIcons(universeIds)
	end
end

return parseAndAddGameInfos