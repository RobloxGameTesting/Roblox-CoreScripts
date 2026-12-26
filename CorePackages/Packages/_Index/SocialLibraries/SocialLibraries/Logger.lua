local SocialLibraries = script:FindFirstAncestor("SocialLibraries")
local logger = require(SocialLibraries.dependencies).Lumberyak.Logger

local object = logger.new(nil, script:GetFullName() .. ":SocialLibraries")

return object