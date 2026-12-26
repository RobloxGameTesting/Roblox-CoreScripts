local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent
local Logger = require(parent.RobloxAppLoggers).Logger

return Logger:new("AbuseReport")