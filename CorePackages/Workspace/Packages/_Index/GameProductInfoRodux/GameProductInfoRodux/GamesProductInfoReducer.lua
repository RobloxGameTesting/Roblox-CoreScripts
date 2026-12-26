local GameProductInfoRodux = script:FindFirstAncestor("GameProductInfoRodux")
local parent = GameProductInfoRodux.Parent
local Immutable = require(parent.AppCommonLib).Immutable
local SetGamesProductInfo = require(GameProductInfoRodux.SetGamesProductInfo)
local GameProductInfo = require(GameProductInfoRodux.GameProductInfo)

local function reducer(options, p)
	options = options or {}
	assert(options, "")

	if p.type == SetGamesProductInfo.name then
		options = Immutable.JoinDictionaries(options, p.gamesProductInfo)
	end

	return options
end

return {
	key = "GamesProductInfoKey",
	reducer = reducer,
}