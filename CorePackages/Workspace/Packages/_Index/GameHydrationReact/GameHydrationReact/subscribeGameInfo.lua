local GameHydrationReact = script:FindFirstAncestor("GameHydrationReact")
local parent = GameHydrationReact.Parent

local Signals = require(parent.Signals)
local DataHydration = require(parent.DataHydration)

local function toId(p): string? -- 2 equivalent calls inferred from this helper
	return if p ~= nil then tostring(p) else nil
end

local function subscribeGameInfo(p)
	local gameInfoStore = DataHydration.Game.getGameInfoStore(false)
	local votesStore = DataHydration.Game.getVotesStore(false)

	local signal, fn = Signals.createSignal(toId(p.universeId)) -- inferred equivalent call
	local current = {}

	local effect = Signals.createEffect(function(p2)
		local result = signal(p2)
		if result == nil then
			current = {}
		else
			current = {
				gameInfo = gameInfoStore.getGameInfo(result).data(p2),
				votes = votesStore.getVote(result).data(p2),
			}
		end

		p.onChange(current)
	end)

	return {
		getCurrent = function()
			return current
		end,
		update = function(p)
			fn(toId(p)) -- inferred equivalent call
		end,
		dispose = effect,
	}
end

return subscribeGameInfo