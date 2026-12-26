local RobloxAppHooks = script:FindFirstAncestor("RobloxAppHooks")
local parent = RobloxAppHooks.Parent
local useProperty = require(parent.GuiObjectUtils).useProperty

local function useCurrentCamera()
	return useProperty(workspace, "CurrentCamera")
end

return useCurrentCamera