local GameHydrationReact = script:FindFirstAncestor("GameHydrationReact")
local parent = GameHydrationReact.Parent

local Signals = require(parent.Signals)
local DataHydration = require(parent.DataHydration)

local function toId(p): string? -- 2 equivalent calls inferred from this helper
	return if p ~= nil then tostring(p) else nil
end

local function subscribeGameIcon(data)
	local gameIconStore = DataHydration.Game.getGameIconStore(false)

	local id = toId(data.universeId) -- inferred equivalent call
	local signal, fn = Signals.createSignal(id)
	local current

	local flag = true
	local effect = Signals.createEffect(function(p)
		local result = signal(p)
		if result == nil then
			current = nil
		else
			local gameIcon = gameIconStore.getGameIcon(result, data.size)
			current = gameIcon.data(p)
		end

		if flag then
			flag = false
			return
		end
		data.onChange(current)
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

return subscribeGameIcon