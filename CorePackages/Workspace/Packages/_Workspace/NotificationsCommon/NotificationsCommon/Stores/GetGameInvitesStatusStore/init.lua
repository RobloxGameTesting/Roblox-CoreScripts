local NotificationsCommon = script:FindFirstAncestor("NotificationsCommon")
local parent = NotificationsCommon.Parent

local Signals = require(parent.Signals)
local createGameInvitesStatusStore = require(script.createGameInvitesStatusStore)

return Signals.createComputed(createGameInvitesStatusStore)