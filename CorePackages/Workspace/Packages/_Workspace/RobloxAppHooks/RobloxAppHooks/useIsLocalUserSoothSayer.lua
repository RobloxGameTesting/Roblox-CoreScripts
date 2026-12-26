local RobloxAppHooks = script:FindFirstAncestor("RobloxAppHooks")
local parent = RobloxAppHooks.Parent
local RoactUtils = require(parent.RoactUtils)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useSignalState = require(parent.SignalsReact).useSignalState
local FFlagUseSignalsForIsLocalUserSoothsayer = require(parent.SharedFlags).FFlagUseSignalsForIsLocalUserSoothsayer

local getIsLocalUserSoothsayerStore = if FFlagUseSignalsForIsLocalUserSoothsayer
	then require(parent.IsLocalUserSoothsayerStore).GetIsLocalUserSoothsayerStore
	else nil

return function()
	if FFlagUseSignalsForIsLocalUserSoothsayer then
		return useSignalState(getIsLocalUserSoothsayerStore(false).getIsLocalUserSoothsayer)
	end
	return useSelector(function(p)
		return p.IsLocalUserSoothsayer
	end)
end