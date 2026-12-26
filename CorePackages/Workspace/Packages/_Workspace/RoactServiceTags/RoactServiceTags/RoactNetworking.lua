local RoactServiceTags = script:FindFirstAncestor("RoactServiceTags")
local parent = RoactServiceTags.Parent

local RoactServices = require(parent.RoactServices).RoactServices
local service = RoactServices.createService(script.Name)
return service