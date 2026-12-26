local Foundation = script:FindFirstAncestor("Foundation")

local Wrappers = require(Foundation.Utility.Wrappers)
local CoreGui = Wrappers.Services.CoreGui
local RunService = Wrappers.Services.RunService
local Players = Wrappers.Services.Players

local isPluginSecurity = require(Foundation.Utility.isPluginSecurity)

local playerGui

local function getPlayerGui(): Instance? -- 1 equivalent call inferred from this helper
	if not RunService:IsClient() or not Players.LocalPlayer or not RunService:IsRunning() then
		return nil
	end

	return Players.LocalPlayer:WaitForChild("PlayerGui", 3)
end

local function getMainGui()
	if isPluginSecurity() then
		return CoreGui
	end

	if playerGui == nil then
		playerGui = getPlayerGui() -- inferred equivalent call
	end

	return playerGui
end

return getMainGui