local GameHydrationReact = script:FindFirstAncestor("GameHydrationReact")
local parent = GameHydrationReact.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local DataHydration = require(parent.DataHydration)

local signal = Signals.createSignal(false)
local v = {}

local function useGameInfos(items)
	local texts = {}
	for _, item in items do
		table.insert(texts, tostring(item))
	end
	table.sort(texts)

	local text = table.concat(texts, ",")

	local parts = React.useMemo(function()
		return if text == "" then {} else string.split(text, ",")
	end, { text })

	local result = React.useMemo(function()
		local gameInfos = DataHydration.Game.getGameInfoStore(false).getGameInfos(parts)
		return function(p)
			if next(gameInfos) == nil then
				signal(p)
				return v
			end

			local result = {}
			for k, gameInfo in gameInfos do
				local data = gameInfo.data(p)
				if data then
					result[k] = data
				end
			end
			return result
		end
	end, { parts })

	return SignalsReact.useSignalState(result)
end

return useGameInfos