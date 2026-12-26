local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")

local parent = AvatarExperienceCommon.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)

local useStore = require(parent.RoactUtils).Hooks.RoactRodux.useStore

local function fn(a, b): boolean
	return a == b
end

local function useSelectorSignal(callback, callback2)
	local store = useStore()
	local state = store:getState()

	local fn2, fn3 = React.useMemo(function()
		return Signals.createSignal(state)
	end, {})

	React.useEffect(function()
		local state = store:getState()
		fn3(state)
		local changedConnection = store.changed:connect(fn3)
		return function()
			changedConnection:disconnect()
		end
	end, { store })

	return React.useMemo(function()
		return Signals.createComputed(function(p)
			return callback(fn2(p))
		end, callback2 or fn)
	end, { fn2, callback, callback2 })
end

return useSelectorSignal