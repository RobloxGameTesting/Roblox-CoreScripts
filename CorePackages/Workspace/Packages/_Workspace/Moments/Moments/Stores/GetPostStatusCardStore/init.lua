local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent
local Signals = require(parent.Signals)
local createPostStatusCardStore = require(script.createPostStatusCardStore)

return Signals.createComputed(createPostStatusCardStore)