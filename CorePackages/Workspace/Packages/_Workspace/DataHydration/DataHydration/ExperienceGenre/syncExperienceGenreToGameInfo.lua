local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local getGameInfoStore = require(DataHydration.Game.GameInfo.getGameInfoStore)

local FFlagLuaAppDataHydrationUpdateItem = require(parent.SharedFlags).FFlagLuaAppDataHydrationUpdateItem

local function syncExperienceGenreToGameInfo(p: number, genreL1: string?, genreL2: string?)
	if not FFlagLuaAppDataHydrationUpdateItem then
		return
	end
	if not genreL1 and not genreL2 then
		return
	end

	local gameInfoStore = getGameInfoStore(false)
	gameInfoStore.updateGameInfo(tostring(p), {
		genreL1 = genreL1,
		genreL2 = genreL2,
	})
end

return { syncExperienceGenreToGameInfo = syncExperienceGenreToGameInfo }