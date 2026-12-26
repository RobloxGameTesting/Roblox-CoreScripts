local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")

local PlayerHelper = {}
PlayerHelper.initStarted = false
PlayerHelper.TestModel = nil
PlayerHelper.hrp = nil
PlayerHelper.humanoid = nil
PlayerHelper.player = nil

function PlayerHelper.Init()
	if PlayerHelper.initStarted then
		return
	end

	PlayerHelper.initStarted = true

	local player = PlayerHelper.WaitForExpression(function()
		return Players.LocalPlayer
	end, 10, "Players.LocalPlayer not found")
	PlayerHelper.player = player

	if player.Character == nil and RunService:IsServer() then
		player:LoadCharacterAsync()
	end

	PlayerHelper.WaitForExpression(function()
		return player.Character
	end, 10, "LocalPlayer.Character not found")

	PlayerHelper.hrp = player.Character:WaitForChild("HumanoidRootPart")
	PlayerHelper.humanoid = player.Character:WaitForChild("Humanoid")

	if PlayerHelper.TestModel == nil then
		PlayerHelper.TestModel = Instance.new("Model")
		PlayerHelper.TestModel.Name = "_TestContainer"
		PlayerHelper.TestModel.Parent = workspace
	end

	PlayerHelper.PlayerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
end

function PlayerHelper.AddInstance(className)
	local instance = Instance.new(className)
	instance.Parent = PlayerHelper.TestModel
	return instance
end

function PlayerHelper.CleanUpAfterTest()
	PlayerHelper.TestModel:ClearAllChildren()
end

function PlayerHelper.SetCameraFOV(fieldOfView)
	workspace.CurrentCamera.FieldOfView = fieldOfView
end

function PlayerHelper.IsPartOnscreen(part)
	local currentCamera = workspace.CurrentCamera
	local _, onScreen = currentCamera:WorldToViewportPoint(part.Position)
	return onScreen
end

function PlayerHelper.GetPartViewportPixelPosition(adornee): Vector2
	local currentCamera = workspace.CurrentCamera
	local viewportPoint = currentCamera:WorldToViewportPoint(adornee.Position)
	return Vector2.new(viewportPoint.x, viewportPoint.y)
end

function PlayerHelper.MovePlayerToPosition(x)
	if PlayerHelper.hrp ~= nil then
		local cframe = CFrame.new() + x + Vector3.new(0, 1 + PlayerHelper.humanoid.HipHeight, 0)
		PlayerHelper.hrp.CFrame = cframe
	end
end

function PlayerHelper.SetPlayerCamera(player, playerCamera)
	local player2 = PlayerHelper.player
	local head = player2.Character:WaitForChild("Head", 10)
	local cframe = CFrame.new(Vector3.new(), player) + head.Position - playerCamera * player.Unit

	local currentCamera = workspace.CurrentCamera
	currentCamera.CameraType = Enum.CameraType.Scriptable
	currentCamera.CFrame = cframe
end

function PlayerHelper.WaitNFrames(count)
	for _ = 1, count do
		RunService.RenderStepped:Wait()
	end
end

function PlayerHelper.WaitWallTime(duration)
	local startTime = tick()

	if duration > 2 then
		warn("Requested wait time too long, waiting 2s")
		duration = 2
	end

	while true do
		local elapsed = tick() - startTime
		if elapsed > duration then
			return
		end
		PlayerHelper.WaitNFrames(1)
	end
end

function PlayerHelper.WaitGameTime(x)
	local time = RunService.Stepped:Wait()
	local time2 = time
	while x > time2 - time do
		time2 = RunService.Stepped:Wait()
	end
end

function PlayerHelper.WaitForExpression(callback, duration, message)
	local startTime = tick()
	local result = callback()
	while not result and tick() - startTime < duration do
		PlayerHelper.WaitNFrames(1)
		result = callback()
	end

	if not result then
		error(message)
	end

	return result
end

function PlayerHelper.GetCornersOfBillboardGui(billboardGui)
	local partViewportPixelPosition = PlayerHelper.GetPartViewportPixelPosition(billboardGui.Adornee)
	local vector2 = Vector2.new(
		billboardGui.SizeOffset.x * billboardGui.AbsoluteSize.x,
		billboardGui.SizeOffset.y * billboardGui.AbsoluteSize.y
	)
	local guiInset = GuiService:GetGuiInset()

	local center = partViewportPixelPosition - guiInset + vector2
	local absoluteSize = billboardGui.AbsoluteSize

	local topLeft = center - absoluteSize / 2 + Vector2.new(1, 1)
	local topRight = center + Vector2.new(absoluteSize.x / 2 - 1, -absoluteSize.y / 2 + 1)
	local bottomRight = center + Vector2.new(absoluteSize.x / 2 - 1, absoluteSize.y / 2 - 1)
	local bottomLeft = center + Vector2.new(-absoluteSize.x / 2 + 1, absoluteSize.y / 2 - 1)
	return {
		center = center, topLeft = topLeft,
		topRight = topRight, bottomRight = bottomRight, bottomLeft = bottomLeft,
	}
end

return PlayerHelper