local TransientUIOverlay = script:FindFirstAncestor("TransientUIOverlay")
local parent = TransientUIOverlay.Parent

local Signals = require(parent.Signals)
local createTransientUIOverlayStore = require(script.createTransientUIOverlayStore)

return Signals.createComputed(createTransientUIOverlayStore)