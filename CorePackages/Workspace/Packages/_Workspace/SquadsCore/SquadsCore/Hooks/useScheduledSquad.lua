local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)

local GetScheduledSquadsStore = require(SquadsCore.Stores.GetScheduledSquadsStore)
local Types = require(SquadsCore.Types)

local function useScheduledSquad(key: number)
	local scheduledSquadsStore = GetScheduledSquadsStore(false)

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			return scheduledSquadsStore.getScheduledSquadsStatus(p)[key]
		end)
	end, { scheduledSquadsStore, key })

	local state, setState = React.useState(function()
		return computed(false)
	end)

	React.useLayoutEffect(function()
		setState(computed(false))
		return Signals.createEffect(function(p)
			setState(computed(p))
		end)
	end, { computed })

	return state
end

return useScheduledSquad