local EconomyCommonCoreScriptHooks = script:FindFirstAncestor("EconomyCommonCoreScriptHooks")
local parent = EconomyCommonCoreScriptHooks.Parent
local React = require(parent.React)

return React.createContext(Vector2.new(0, 0))