local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Signals = require(parent.Signals)

local createSignal = Signals.createSignal

local function createCharacterStore()
	local signal, fn = createSignal({})

	local function getKey(p): string -- 2 equivalent calls inferred from this helper
		return tostring(p)
	end

	local function handleCharacterAdded(p, p2)
		local key = getKey(p) -- inferred equivalent call
		fn(function(p)
			local clone = table.clone(p)
			clone[key] = p2
			return clone
		end)
	end

	local function handlePlayerRemoved(player)
		local key = getKey(player) -- inferred equivalent call
		fn(function(p)
			local clone = table.clone(p)
			clone[key] = nil
			return clone
		end)
	end

	return {
		getCharacters = signal,
		handleCharacterAdded = handleCharacterAdded,
		handlePlayerRemoved = handlePlayerRemoved,
	}
end

return createCharacterStore