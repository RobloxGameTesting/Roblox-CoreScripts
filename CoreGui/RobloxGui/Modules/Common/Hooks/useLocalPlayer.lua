local CorePackages = game:GetService("CorePackages")
local Players = game:GetService("Players")
local useProperty = require(CorePackages.Workspace.Packages.GuiObjectUtils).useProperty

local function useLocalPlayer()
	return useProperty(Players, "LocalPlayer")
end

return useLocalPlayer