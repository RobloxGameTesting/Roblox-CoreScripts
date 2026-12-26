local Immutable = require(script.Parent.Parent.Immutable)

local Actions = script.Parent.Parent.Actions
local SetLuauHeapState = require(Actions.SetLuauHeapState)
local SetLuauHeapProfileTarget = require(Actions.SetLuauHeapProfileTarget)
local SetLuauHeapActiveSnapshot = require(Actions.SetLuauHeapActiveSnapshot)
local SetLuauHeapCompareSnapshot = require(Actions.SetLuauHeapCompareSnapshot)
local LuauHeapTypes = require(script.Parent.Parent.Components.LuauHeap.LuauHeapTypes)

local v = {
	isClientView = true,

	client = {
		snapshots = {},
		active = 0,
		compare = 0,
	},
	server = {
		snapshots = {},
		active = 0,
		compare = 0,
	},
}

return function(p, data)
	local v2 = p or v

	if data.type == SetLuauHeapState.name then
		local v3
		if data.isClientState then
			v3 = { client = data.sessionState }
		else
			v3 = { server = data.sessionState }
		end
		return (Immutable.JoinDictionaries(v2, v3))
	elseif data.type == SetLuauHeapProfileTarget.name then
		return Immutable.JoinDictionaries(v2, { isClientView = data.isClientView })
	elseif data.type == SetLuauHeapActiveSnapshot.name then
		if v2.isClientView then
			local clone = table.clone(v2.client)
			clone.active = data.active
			return Immutable.JoinDictionaries(v2, { client = clone })
		end
		local clone = table.clone(v2.server)
		clone.active = data.active
		return Immutable.JoinDictionaries(v2, { server = clone })
	elseif data.type == SetLuauHeapCompareSnapshot.name then
		if v2.isClientView then
			local clone = table.clone(v2.client)
			clone.compare = data.compare
			return Immutable.JoinDictionaries(v2, { client = clone })
		end
		local clone = table.clone(v2.server)
		clone.compare = data.compare
		return Immutable.JoinDictionaries(v2, { server = clone })
	end

	return v2
end