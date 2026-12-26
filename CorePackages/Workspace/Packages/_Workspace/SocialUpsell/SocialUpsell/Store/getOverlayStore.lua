local SocialUpsell = script:FindFirstAncestor("SocialUpsell")

local parent = SocialUpsell.Parent
local Signals = require(parent.Signals)

local createOverlayStore = require(script.Parent.createOverlayStore)

return Signals.createComputed(createOverlayStore)