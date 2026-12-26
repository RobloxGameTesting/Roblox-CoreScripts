local NotificationsCommon = script:FindFirstAncestor("NotificationsCommon")
local parent = NotificationsCommon.Parent

return require(parent.Loggers).Logger:new("NotificationsCommon")