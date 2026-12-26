local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Signals = require(parent.Signals)

local createPostInsightsCoachmarkSessionStore = require(script.Parent.createPostInsightsCoachmarkSessionStore)

return Signals.createComputed(createPostInsightsCoachmarkSessionStore)