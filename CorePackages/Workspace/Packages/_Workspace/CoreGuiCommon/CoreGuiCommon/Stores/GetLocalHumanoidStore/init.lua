local CoreGuiCommon = script:FindFirstAncestor("CoreGuiCommon")
local parent = CoreGuiCommon.Parent
local Signals = require(parent.Signals)
local createLocalHumanoidStore = require(script.createLocalHumanoidStore)

return Signals.createComputed(createLocalHumanoidStore)