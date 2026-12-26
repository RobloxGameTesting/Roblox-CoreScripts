local CoreScriptsRoactCommon = script:FindFirstAncestor("CoreScriptsRoactCommon")
local parent = CoreScriptsRoactCommon.Parent
local Signals = require(parent.Signals)
local createPlaytestModeStore = require(script.createPlaytestModeStore)

return Signals.createComputed(createPlaytestModeStore)