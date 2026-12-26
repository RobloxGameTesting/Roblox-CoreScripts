local Types = require(script.Parent.Parent.Types)
local cameraPath = require(script.Parent._Utils.cameraPath)
local createPlayhead = require(script.Parent._Utils.createPlayhead)
local hideHumanoidNames = require(script.Parent._Utils.hideHumanoidNames)
local loadSnapshot = require(script.loadSnapshot)
local restoreFaceExpressions = require(script.restoreFaceExpressions)
local snapshotHeader = require(script.snapshotHeader)

local resolved = cameraPath.resolve("subtle")

local function isCharacter(model): boolean -- 1 equivalent call inferred from this helper
	return model:IsA("Model") and model:FindFirstChildOfClass("Humanoid") ~= nil
end

local function orbitDistanceFor(cframe: CFrame, instances): number
	local maxValue = -math.huge
	local foundDot
	for _, instance in instances do
		if not isCharacter(instance) then -- inferred equivalent call
			continue
		end
		local offset = instance:GetPivot().Position - cframe.Position
		local dot = offset:Dot(cframe.LookVector)
		if dot >= 2 then
			local ratio = dot / offset.Magnitude
			if ratio > maxValue then
				maxValue = ratio
				foundDot = dot
			end
		end
	end

	if foundDot == nil then
		return 14
	end
	return math.min(foundDot, 40)
end

local function destroyAll(roots) -- 2 equivalent calls inferred from this helper
	for _, root in roots do
		root:Destroy()
	end
end

local function readRoots(pvInstances)
	local result
	local pvInstances2 = {}
	for _, pvInstance in pvInstances do
		if snapshotHeader.isHeader(pvInstance) then
			if result ~= nil then
				error(`Snapshot3D: snapshot has more than one {snapshotHeader.HEADER_NAME}`)
			end
			result = snapshotHeader.read(pvInstance)
		elseif pvInstance:IsA("PVInstance") then
			table.insert(pvInstances2, pvInstance)
		else
			warn(`Snapshot3D: skipping snapshot root {pvInstance.Name}, a {pvInstance.ClassName} with no position`)
		end
	end
	if result == nil then
		error(`Snapshot3D: snapshot has no {snapshotHeader.HEADER_NAME}`)
	end
	return result, pvInstances2
end

local function buildSnapshot3D(p)
	local capturePath = if p ~= nil then p.capturePath else nil
	if typeof(capturePath) ~= "string" or capturePath == "" then
		error("Snapshot3D: args.capturePath (the saved screenshot's file path) is required")
	end

	local snapshot = loadSnapshot(capturePath)
	local roots = snapshot.Snapshot:GetRoots()

	destroyAll(snapshot.ExtraRoots) -- inferred equivalent call

	local success, result, instances = pcall(readRoots, roots)
	if not success then
		destroyAll(roots) -- inferred equivalent call
		error(result, 0)
	end

	local snapshot3D = Instance.new("Model")
	snapshot3D.Name = "Snapshot3D"

	local presentationOrigin = result.presentationOrigin
	for _, instance in instances do
		instance:PivotTo(instance:GetPivot() - presentationOrigin)
		instance.Parent = snapshot3D
	end

	for _, root in roots do
		if root.Parent ~= snapshot3D then
			root:Destroy()
		end
	end

	snapshot3D.WorldPivot = CFrame.new()
	hideHumanoidNames(snapshot3D)

	restoreFaceExpressions(snapshot3D)

	local difference = result.cameraCFrame - presentationOrigin
	local orbitDistance = orbitDistanceFor(difference, instances)

	local sceneCamera = Instance.new("Camera")
	sceneCamera.Name = "SceneCamera"
	sceneCamera.CameraType = Enum.CameraType.Scriptable
	sceneCamera.FieldOfView = result.fieldOfView
	sceneCamera.Focus = CFrame.new(difference.Position + difference.LookVector * orbitDistance)
	sceneCamera.Parent = snapshot3D

	local playhead = createPlayhead({
		root = snapshot3D,
		getDuration = function(): number
			return 12
		end,
		syncVisuals = function(x: number)
			local v = x % 12 / 12
			sceneCamera.CFrame = cameraPath.evalAroundCamera(difference, orbitDistance, resolved, v)
		end,
	})

	return {
		root = snapshot3D,
		camera = sceneCamera,
		playhead = playhead,
		capabilities = {
			canUserToggle = true,
			hasDuration = true,
		},
		dispose = playhead.dispose,
	}
end

return buildSnapshot3D