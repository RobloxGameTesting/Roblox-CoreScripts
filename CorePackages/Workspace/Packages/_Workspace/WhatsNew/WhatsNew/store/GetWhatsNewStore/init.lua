local WhatsNew = script:FindFirstAncestor("WhatsNew")
local parent = WhatsNew.Parent

local Signals = require(parent.Signals)
local createWhatsNewStore = require(script.createWhatsNewStore)

return Signals.createComputed(createWhatsNewStore)