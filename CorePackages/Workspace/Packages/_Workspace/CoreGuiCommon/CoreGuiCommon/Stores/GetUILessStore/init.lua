local CoreGuiCommon = script:FindFirstAncestor("CoreGuiCommon")
local parent = CoreGuiCommon.Parent
local Signals = require(parent.Signals)
local createUILessStore = require(script.createUILessStore)

return Signals.createComputed(createUILessStore)