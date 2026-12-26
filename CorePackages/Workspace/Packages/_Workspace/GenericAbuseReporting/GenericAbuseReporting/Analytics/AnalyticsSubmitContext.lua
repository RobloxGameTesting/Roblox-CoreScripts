local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local React = require(parent.React)

local submitAnalytics = require(script.Parent.submitAnalytics)

return React.createContext(function() end)