local ProgressLoading = script:FindFirstAncestor("ProgressLoading")
local parent = ProgressLoading.Parent

local Signals = require(parent.Signals)

local createLoadingScreenStore = require(script.Parent.createLoadingScreenStore)

return Signals.createComputed(createLoadingScreenStore)