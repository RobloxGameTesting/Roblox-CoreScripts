local AppChat = script:FindFirstAncestor("AppChat")

local AnalyticsContext = require(script.Parent.AnalyticsContext)

local Context = require(AppChat.SocialLibraries).Context

return Context.getConnect(AnalyticsContext)