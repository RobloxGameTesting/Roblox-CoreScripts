local SduiFoundation = script:FindFirstAncestor("SduiFoundation")
local parent = SduiFoundation.Parent

local getSduiComponentRegistry = require(parent.SduiCoreSystem).getSduiComponentRegistry
local getComponentDefinitions = require(SduiFoundation.Components.getComponentDefinitions)

local function registerFoundationComponents()
	getSduiComponentRegistry().registerComponentDefinitions(getComponentDefinitions())
end

return registerFoundationComponents