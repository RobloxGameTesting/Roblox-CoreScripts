local SocialLuaAnalytics = script:FindFirstAncestor("SocialLuaAnalytics")
local parent = SocialLuaAnalytics.Parent
local Lumberyak = require(parent.Lumberyak)

local logger = Lumberyak.Logger.new(nil, "SocialLuaAnalytics")

return logger