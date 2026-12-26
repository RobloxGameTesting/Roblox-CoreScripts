local CoreGuiCommon = script:FindFirstAncestor("CoreGuiCommon")
local parent = CoreGuiCommon.Parent
local Signals = require(parent.Signals)
local createUiSelectorSignalStore = require(script.createUiSelectorSignalStore)

return Signals.createComputed(createUiSelectorSignalStore)