local CorePackages = game:GetService("CorePackages")

local isConnectDropdownEnabled = require(script.Parent.isConnectDropdownEnabled)
local GetFFlagIsSquadEnabled = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagIsSquadEnabled

return function()
	local connectDropdownEnabled = isConnectDropdownEnabled()

	return connectDropdownEnabled and GetFFlagIsSquadEnabled()
end