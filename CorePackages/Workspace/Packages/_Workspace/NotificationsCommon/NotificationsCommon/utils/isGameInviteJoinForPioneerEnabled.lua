local NotificationsCommon = script:FindFirstAncestor("NotificationsCommon")
local parent = NotificationsCommon.Parent

local FFlagGameInviteEnableJoinForPioneer = require(parent.SharedFlags).FFlagGameInviteEnableJoinForPioneer

local isPioneerLaunch
if FFlagGameInviteEnableJoinForPioneer then
	isPioneerLaunch = require(parent.PioneerUtils).isPioneerLaunch
end

return if FFlagGameInviteEnableJoinForPioneer then isPioneerLaunch() else false