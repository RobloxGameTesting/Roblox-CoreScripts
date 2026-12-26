local parent = script.Parent.Parent

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local selectSnapshotSources = require(script.Parent.selectSnapshotSources)

local CaptureService = require(parent.Services.CaptureService)

local function snapToVoxelGrid(position: Vector3): Vector3 -- 1 equivalent call inferred from this helper
	return Vector3.new(
		math.floor(position.X / 4) * 4,
		math.floor(position.Y / 4) * 4,
		math.floor(position.Z / 4) * 4
	)
end

local function getAppliedDescription(character) -- 1 equivalent call inferred from this helper
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid == nil then
		return nil
	end
	local success, result = pcall(function()
		return humanoid:GetAppliedDescription()
	end)
	return if success then result else nil
end

local function freeze(instance)
	if instance:IsA("Sound") or instance:IsA("AudioPlayer") or instance:IsA("Explosion") then
		instance:Destroy()
	elseif instance:IsA("BasePart") then
		instance.Anchored = true
	elseif instance:IsA("VideoFrame") then
		instance.Playing = false
	end
end

local function captureSnapshotTree(options)
	local options2 = options or {}
	local camera = options2.camera or Workspace.CurrentCamera
	if camera == nil then
		return nil
	end
	local localPlayer = Players.LocalPlayer
	local localCharacter = options2.localCharacter or (if localPlayer ~= nil then localPlayer.Character else nil)

	local maxDepth = options2.maxDepth or 800
	local fovMargin = options2.fovMargin or 25
	local cframe = camera.CFrame
	local fieldOfView = camera.FieldOfView
	local ratio = camera.ViewportSize.X / math.max(camera.ViewportSize.Y, 1)

	local snapshotSources = selectSnapshotSources({
		root = options2.sceneRoot or Workspace,
		cameraCFrame = cframe,
		fieldOfView = fieldOfView,
		aspect = ratio,
		maxDepth = maxDepth,
		fovMargin = fovMargin,
		nearRadius = 30,
		localCharacter = localCharacter,
	})
	if #snapshotSources.looseParts == 0 and #snapshotSources.characters == 0 then
		return nil
	end

	local snapshotHeader = Instance.new("Configuration")
	snapshotHeader.Name = "SnapshotHeader"
	snapshotHeader:SetAttribute("PresentationOrigin", snapToVoxelGrid(cframe.Position)) -- inferred equivalent call
	snapshotHeader:SetAttribute("SelectionCameraCFrame", cframe)
	snapshotHeader:SetAttribute("SelectionFovDeg", fieldOfView)
	snapshotHeader:SetAttribute("SelectionAspect", ratio)
	snapshotHeader:SetAttribute("SelectionFovMarginDeg", fovMargin)
	snapshotHeader:SetAttribute("SelectionMaxDepth", maxDepth)
	snapshotHeader:SetAttribute("SelectionNearRadius", 30)

	local clone = table.clone(snapshotSources.looseParts)
	local v = #clone + 1
	for _, character in snapshotSources.characters do
		table.insert(clone, character)
	end
	table.insert(clone, snapshotHeader)

	local success, result = pcall(function()
		return CaptureService:CloneForSnapshot(clone, true)
	end)
	snapshotHeader:Destroy()
	if not success then
		warn("CloneForSnapshot failed with error:", result)
		return nil
	end

	local roots = result:GetRoots()
	for _, root in roots do
		for _, descendant in root:GetDescendants() do
			freeze(descendant)
		end
		freeze(root)
	end

	for i, character in snapshotSources.characters do
		local root = roots[v + i - 1]
		if root ~= nil and root.ClassName == character.ClassName and root.Name == character.Name then
			local scene3DInspectDescription = getAppliedDescription(character) -- inferred equivalent call
			if scene3DInspectDescription ~= nil then
				scene3DInspectDescription.Name = "Scene3DInspectDescription"
				scene3DInspectDescription.Parent = root
			end
		end
	end

	return result
end

return {
	captureSnapshotTree = captureSnapshotTree,
	HEADER_NAME = "SnapshotHeader",
	AVATAR_DESCRIPTION_NAME = "Scene3DInspectDescription",
}