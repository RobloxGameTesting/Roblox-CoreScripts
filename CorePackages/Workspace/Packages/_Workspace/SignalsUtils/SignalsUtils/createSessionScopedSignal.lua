local SignalsUtils = script:FindFirstAncestor("SignalsUtils")
local parent = SignalsUtils.Parent
local Signals = require(parent.Signals)
local LocalUserIdStore = require(parent.LocalUserIdStore).LocalUserIdStore

local getCurrentUserId = LocalUserIdStore.getCurrentUserId

local function createSessionScopedSignal(a, b)
	local computed = Signals.createComputed(function(p)
		getCurrentUserId(p)
		local signal, setter = Signals.createSignal(a, b)
		return { getter = signal, setter = setter }
	end)
	local function getter(p)
		return computed(p).getter(p)
	end
	local function setter(p)
		computed().setter(p)
	end
	return getter, setter
end

return createSessionScopedSignal