local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent
local SignalsReact = require(parent.SignalsReact)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local getSduiClientPageScope = SduiCoreSystem.getSduiClientPageScope

local function fn()
	return nil
end

local function useSduiPageScopeField(p, p2: string)
	local v = if p and p.configKey then getSduiClientPageScope(p.configKey).getSignal(p2) else fn

	return SignalsReact.useSignalState(v)
end

return useSduiPageScopeField