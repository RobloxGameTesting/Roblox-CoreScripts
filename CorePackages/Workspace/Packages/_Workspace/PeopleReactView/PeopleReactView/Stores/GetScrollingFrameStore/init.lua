local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local parent = PeopleReactView.Parent

local Signals = require(parent.Signals)
local createScrollingFrameStore = require(script.createScrollingFrameStore)

return Signals.createComputed(createScrollingFrameStore)