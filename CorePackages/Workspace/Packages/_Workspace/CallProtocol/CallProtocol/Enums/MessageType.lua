local CallProtocol = script:FindFirstAncestor("CallProtocol")
local parent = CallProtocol.Parent

local enumerate = require(parent.enumerate)

return enumerate(script.Name, { CallError = "CallError" })