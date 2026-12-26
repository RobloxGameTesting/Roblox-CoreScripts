local UserProfiles = script:FindFirstAncestor("UserProfiles")
local parent = UserProfiles.Parent

return require(parent.Analytics).Analytics.new(game:GetService("RbxAnalyticsService"))