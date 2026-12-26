local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local GameGetGameInfoStore = require(parent.DataHydration.GameGetGameInfoStore)

local useSignalState = SignalsReact.useSignalState
local createComputed = Signals.createComputed

local computed = createComputed(function()
	return nil
end)

local function useExperienceName(p: number?)
	local text = if p ~= nil and p ~= 0 then tostring(p) else nil
	local v
	if text ~= nil then
		v = GameGetGameInfoStore(false).getAndFetchGameInfo(text).data
	else
		v = computed
	end

	local signalState = useSignalState(v)
	return if signalState ~= nil then signalState.name else nil
end

return useExperienceName