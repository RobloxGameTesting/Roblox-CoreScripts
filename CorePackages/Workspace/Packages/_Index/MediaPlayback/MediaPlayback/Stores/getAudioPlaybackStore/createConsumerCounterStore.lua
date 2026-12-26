local MediaPlayback = script:FindFirstAncestor("MediaPlayback")

local Cryo = require(MediaPlayback.Parent.Cryo)
local Signals = require(MediaPlayback.Parent.Signals)

local function createConsumerCounterStore()
	local signal, fn = Signals.createSignal({})

	local function subscribe(key: string)
		fn(function(dict)
			local v = dict[key] or 0
			return Cryo.Dictionary.join(dict, {
				[key] = v + 1,
			})
		end)
	end

	local function unsubscribe(key: string)
		local clamped

		fn(function(dict)
			clamped = math.max(0, (dict[key] or 0) - 1)

			return Cryo.Dictionary.join(dict, {
				[key] = if clamped > 0 then clamped else Cryo.None,
			})
		end)

		return clamped
	end

	return {
		subscribe = subscribe,
		unsubscribe = unsubscribe,
		getConsumerCounts = signal,
	}
end

return createConsumerCounterStore