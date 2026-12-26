local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local parent = PeopleReactView.Parent

local Signals = require(parent.Signals)
local createVirtualizedGridStore = require(script.createVirtualizedGridStore)

return Signals.createComputed(createVirtualizedGridStore)