local SocialLibraries = script:FindFirstAncestor("SocialLibraries")
local Logger = require(SocialLibraries.Logger)

local result = Logger:new(script:GetFullName() .. ":RoactPaginator")

return result