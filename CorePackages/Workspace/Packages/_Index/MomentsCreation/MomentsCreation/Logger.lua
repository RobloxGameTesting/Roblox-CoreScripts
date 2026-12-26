local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent
local Logger = require(parent.Loggers).Logger

local result = Logger:new("Moments.Upload")

return result