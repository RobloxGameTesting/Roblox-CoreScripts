local RobloxGui = game:GetService("CoreGui"):WaitForChild("RobloxGui")
local ServerUtil = require(RobloxGui.Modules.Server.ServerUtil)

local function ServerPlayerInstaller()
	if game:GetService("StarterPlayer"):FindFirstChild("PlayerSettings") == nil then
		local playerSettings = Instance.new("ModuleScript")
		playerSettings.Name = "PlayerSettings"
		playerSettings.Source = ServerUtil.getSourceForServerScript(script.Parent.DefaultServerPlayerModules:WaitForChild("PlayerSettings"))
		playerSettings.Parent = game:GetService("StarterPlayer")
		playerSettings.Archivable = false
	end
end

return ServerPlayerInstaller