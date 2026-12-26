local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local Signals = require(parent.Signals)

local createContentReactionsStore = require(script.Parent.createContentReactionsStore)

return Signals.createComputed(createContentReactionsStore)