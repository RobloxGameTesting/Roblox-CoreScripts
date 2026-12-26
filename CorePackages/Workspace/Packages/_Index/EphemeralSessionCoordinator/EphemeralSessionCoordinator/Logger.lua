local EphemeralSessionCoordinator = script:FindFirstAncestor("EphemeralSessionCoordinator")
local parent = EphemeralSessionCoordinator.Parent

local Logger = require(parent.Loggers).Logger

return Logger:new("EphemeralSessionCoordinator")