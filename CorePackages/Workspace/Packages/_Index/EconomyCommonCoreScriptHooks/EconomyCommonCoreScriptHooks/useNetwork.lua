local EconomyCommonCoreScriptHooks = script:FindFirstAncestor("EconomyCommonCoreScriptHooks")
local parent = EconomyCommonCoreScriptHooks.Parent
local React = require(parent.React)

local NetworkContext = require(script.Parent.NetworkContext)

local function useNetwork()
	return React.useContext(NetworkContext)
end

return useNetwork