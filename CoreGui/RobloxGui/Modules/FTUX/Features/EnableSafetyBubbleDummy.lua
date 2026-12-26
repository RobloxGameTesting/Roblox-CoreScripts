local RunService = game:GetService("RunService")
local VRService = game:GetService("VRService")
local UserGameSettings = UserSettings():GetService("UserGameSettings")
local CorePackages = game:GetService("CorePackages")

local Workspace = game:GetService("Workspace")

local GenerateDummy = require(script.Parent.Parent.Utility.GenerateDummy)
local CurrentCamera = workspace.CurrentCamera

local FIntSafetyBubbleRadius = require(CorePackages.Workspace.Packages.VrCommon).FIntSafetyBubbleRadius
local v = require(CorePackages.Workspace.Packages.VrCommon).FIntSafetyBubbleTransparencyPercent * 0.01

local flag = true

local clamped = math.max(FIntSafetyBubbleRadius * CurrentCamera.HeadScale, 0.1)

local dummy
function initDummy()
	dummy = GenerateDummy(Vector3.new(0, 8.8, -50.5), Vector3.new(0, 180, 0))
	dummy.Parent = Workspace
end

local function calculateTransparency(_, flag): number
	if not flag then
		return 0
	end

	local userCFrame = VRService:GetUserCFrame(Enum.UserCFrame.Head)
	local cframe = CurrentCamera.CFrame * userCFrame
	local distance = (cframe.Position - dummy.HumanoidRootPart.Position).Magnitude

	local maxDistance = clamped * 0.75
	local value
	if distance < maxDistance then
		value = v
	else
		value = (1 - (distance - maxDistance) / (clamped - maxDistance)) * v
	end

	return math.clamp(value, 0, 1)
end

function EnableSafetyBubbleDummy()
	initDummy()

	local function onStep()
		local children = dummy:GetChildren()

		flag = UserGameSettings.VRSafetyBubbleMode ~= Enum.VRSafetyBubbleMode.Anyone

		for _, player in ipairs(game:GetService("Players"):GetPlayers()) do
			if player.Character then
				local transparency = calculateTransparency(player, flag)

				dummy.Head.Face.Transparency = transparency

				for i = 1, #children do
					if children[i]:IsA("Part") then
						children[i].Transparency = transparency
					end
				end
			end
		end
	end

	RunService.Stepped:Connect(onStep)
end

return EnableSafetyBubbleDummy