local ServerTriggeredModals = script:FindFirstAncestor("ServerTriggeredModals")
local parent = ServerTriggeredModals.Parent

local PromptsEntryPoint = require(script.Parent.Parent.PromptsEntryPoint)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)

return {}