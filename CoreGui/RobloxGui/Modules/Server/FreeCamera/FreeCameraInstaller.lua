local defineFastFlag = game:DefineFastFlag("AllowLuobuFreecamGroup", false)
local playerScriptStatusProperty = game:DefineFastFlag("FreeCameraToIAS", false)
	and game:GetEngineFeature("PlayerScriptStatusProperty")

local list = { 4358041 }

local list2 = { 7842878 }

local Players = game:GetService("Players")
local PolicyService = game:GetService("PolicyService")
local RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local ServerUtil = require(RobloxGui.Modules.Server.ServerUtil)

local function Install()
	local function WaitForChildOfClass(player, className)
		local firstChildOfClass = player:FindFirstChildOfClass(className)
		while not firstChildOfClass or firstChildOfClass.ClassName ~= className do
			firstChildOfClass = player.ChildAdded:Wait()
		end
		return firstChildOfClass
	end

	local function AddFreeCamera(player)
		local firstChildOfClass = WaitForChildOfClass(player, "PlayerGui")
		local freeCamera

		if playerScriptStatusProperty then
			local playerModuleStatus = StarterPlayer.PlayerModuleStatus
			local childName = (playerModuleStatus == 1 or playerModuleStatus == 2) and "FreeCameraIAS" or "FreeCamera"

			freeCamera = script.Parent:WaitForChild(childName)
		else
			freeCamera = script.Parent:WaitForChild("FreeCamera")
		end

		local freecam = Instance.new("ScreenGui")
		freecam.Name = "Freecam"
		freecam.ResetOnSpawn = false

		local freecamScript = Instance.new("LocalScript")
		freecamScript.Name = "FreecamScript"
		freecamScript.Source = ServerUtil.getSourceForServerScript(freeCamera)
		freecamScript.Parent = freecam

		freecam.Parent = firstChildOfClass
	end

	local function ShouldAddFreeCam(player): boolean
		if RunService:IsStudio() then
			return true
		end
		if player.UserId <= 0 then
			return false
		end

		local success, canManageAsync = pcall(player.GetCanManageAsync, player)

		if success and canManageAsync then
			return true
		end

		for _, item in ipairs(list) do
			local success2, result = pcall(player.IsInGroup, player, item)
			if success2 and result then
				return true
			end
		end

		if
			defineFastFlag
			and game:GetEngineFeature("LuobuModerationStatus")
			and PolicyService.IsLuobuServer == Enum.TriStateBoolean.True
		then
			for _, item in ipairs(list2) do
				local success2, result = pcall(player.IsInGroup, player, item)
				if success2 and result then
					return true
				end
			end
		end

		return false
	end

	local function PlayerAdded(player)
		if ShouldAddFreeCam(player) then
			AddFreeCamera(player)
		end
	end

	Players.PlayerAdded:Connect(PlayerAdded)
	for _, player in ipairs(Players:GetPlayers()) do
		coroutine.wrap(PlayerAdded)(player)
	end
end

return Install