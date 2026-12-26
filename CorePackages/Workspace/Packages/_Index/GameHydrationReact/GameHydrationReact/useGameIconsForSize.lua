local GameHydrationReact = script:FindFirstAncestor("GameHydrationReact")
local parent = GameHydrationReact.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local DataHydration = require(parent.DataHydration)

local signal = Signals.createSignal(false)
local v = {}

local function useGameIconsForSize(items, p, flag: boolean?)
	local texts = {}
	for _, item in items do
		table.insert(texts, tostring(item))
	end
	table.sort(texts)

	local text = table.concat(texts, ",")

	local result = React.useMemo(function()
		local gameIconStore = DataHydration.Game.getGameIconStore(false)

		local gameIcons =
			if flag then gameIconStore.getAndFetchGameIcons(texts, p) else gameIconStore.getGameIcons(texts, p)
		return function(p)
			if next(gameIcons) == nil then
				signal(p)
				return v
			end

			local urls = {}
			for k, gameIcon in gameIcons do
				local data = gameIcon.data(p)
				if data and data.url then
					urls[k] = data.url
				end
			end
			return urls
		end
	end, { text, p, flag })

	return SignalsReact.useSignalState(result)
end

return useGameIconsForSize