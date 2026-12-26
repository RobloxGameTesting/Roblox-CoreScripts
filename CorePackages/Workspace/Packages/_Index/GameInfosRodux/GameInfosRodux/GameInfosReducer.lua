local GameInfosRodux = script:FindFirstAncestor("GameInfosRodux")
local parent = GameInfosRodux.Parent

local AddGames = require(script.Parent.AddGames)
local Cryo = require(parent.Cryo)
local DiscoveryTypes = require(parent.DiscoveryTypes)

local function getMergedState(options, games)
	local dict = {}
	for k, _ in pairs(games) do
		if options[k] then
			dict[k] = Cryo.Dictionary.join(options[k], games[k])
		else
			dict[k] = games[k]
		end
	end

	options = Cryo.Dictionary.join(options, dict)
	return options
end

local function reducer(options, p)
	options = options or {}
	assert(options, "")

	if p.type == AddGames.name then
		options = getMergedState(options, p.games)
	end

	return options
end

return {
	key = "GameInfosKey",
	reducer = reducer,
}