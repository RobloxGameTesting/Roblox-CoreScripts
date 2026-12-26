local SocialLuaAnalytics = script:FindFirstAncestor("SocialLuaAnalytics")
local parent = SocialLuaAnalytics.Parent

local ScrollIntervalTracker = require(parent.ScrollIntervalTracker)

return { createScrollIntervalTracker = ScrollIntervalTracker.createScrollIntervalTracker }