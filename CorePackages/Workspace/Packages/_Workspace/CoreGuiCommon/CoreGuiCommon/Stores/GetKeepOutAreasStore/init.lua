local CoreGuiCommon = script:FindFirstAncestor("CoreGuiCommon")
local parent = CoreGuiCommon.Parent
local Signals = require(parent.Signals)
local createKeepOutAreasStore = require(script.createKeepOutAreasStore)

return Signals.createComputed(createKeepOutAreasStore)