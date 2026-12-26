local Players = game:GetService("Players")
local VRService = game:GetService("VRService")
local CorePackages = game:GetService("CorePackages")

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)

game:DefineFastInt("NewInGameMenuPercentRollout3", 0)
game:DefineFastString("NewInGameMenuForcedUserIds", "")
game:DefineFastFlag("NewInGameMenuDisabledInVR", false)

local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local isSubjectToDesktopPolicies = SharedFlags.isSubjectToDesktopPolicies

local isInExperienceUIVREnabled = require(CorePackages.Workspace.Packages.SharedExperimentDefinition).isInExperienceUIVREnabled

return function(): boolean
	if VRService.VREnabled then
		return not isInExperienceUIVREnabled
	end

	local localPlayer = Players.LocalPlayer
	while not localPlayer do
		Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
		localPlayer = Players.LocalPlayer
	end

	local newInGameMenuForcedUserIds = game:GetFastString("NewInGameMenuForcedUserIds")
	for match in newInGameMenuForcedUserIds:gmatch("%d+") do
		if tonumber(match) == localPlayer.UserId then
			return true
		end
	end

	local newInGameMenuPercentRollout3 = game:GetFastInt("NewInGameMenuPercentRollout3")
	local remainder = localPlayer.UserId % 100

	return newInGameMenuPercentRollout3 > remainder
end