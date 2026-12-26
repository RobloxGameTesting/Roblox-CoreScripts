local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local isNewInGameMenuEnabled = require(RobloxGui.Modules.isNewInGameMenuEnabled)
local Enabled = require(CorePackages.Workspace.Packages.Chrome).Enabled

return function()
	return Enabled() and not isNewInGameMenuEnabled()
end