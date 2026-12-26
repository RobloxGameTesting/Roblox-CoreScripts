local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local Cryo = require(parent.Cryo)
local Signals = require(parent.Signals)

local createComputed = Signals.createComputed

local getSubscribedScheduledSquads = require(SquadsCore.NetworkRequests).getSubscribedScheduledSquads
local getScheduledSquadStatus = require(SquadsCore.NetworkRequests).getScheduledSquadStatus
local Types = require(SquadsCore.Types)

local function createScheduledSquadStore()
	local signal, fn = Signals.createSignal({})

	local signal2, fn2 = Signals.createSignal({})

	local computed = createComputed(function(p)
		return signal(p)
	end)

	local computed2 = createComputed(function(p)
		return signal2(p)
	end)

	local function fetchSubscribedScheduledSquads()
		getSubscribedScheduledSquads(function(p)
			fn(p)
		end, nil)
	end

	local function fn3(p) -- 1 equivalent call inferred from this helper
		local result = signal2(false)
		fn2(Cryo.Dictionary.join(result, { [p.scheduledGroupUpId] = p }))
	end

	local function fetchAndCacheScheduledSquadStatus(p: number, callback)
		getScheduledSquadStatus(p, function(p)
			fn3(p) -- inferred equivalent call
			if callback then
				callback()
			end
		end, function()
			if callback then
				callback()
			end
		end)
	end

	return {
		getSubscribedScheduledSquads = computed,
		getScheduledSquadsStatus = computed2,
		fetchSubscribedScheduledSquads = fetchSubscribedScheduledSquads,
		fetchAndCacheScheduledSquadStatus = fetchAndCacheScheduledSquadStatus,
	}
end

return createScheduledSquadStore