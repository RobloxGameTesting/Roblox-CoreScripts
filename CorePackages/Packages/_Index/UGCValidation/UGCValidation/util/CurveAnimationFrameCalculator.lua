local Package = script.Parent.Parent

local Constants = require(Package.Constants)
local AssetCalculator = require(Package.util.AssetCalculator)
local CurveAnimationHierarchyUtils = require(Package.util.CurveAnimationHierarchyUtils)
local RigBuilder = require(Package.util.RigBuilder)

local flags = Package.flags
local getFIntUGCValidateMaxAnimationFPS = require(flags.getFIntUGCValidateMaxAnimationFPS)

local CurveAnimationFrameCalculator = {}

local FaceControlsName = CurveAnimationHierarchyUtils.FaceControlsName

local function hasFloatCurveKeys(curve): boolean
	local x = curve:FindFirstChild("X")
	local y = curve:FindFirstChild("Y")
	local z = curve:FindFirstChild("Z")

	return (if x then x:IsA("FloatCurve") and #x:GetKeys() > 0 else false)
		or (if y then y:IsA("FloatCurve") and #y:GetKeys() > 0 else false)
		or (if z then z:IsA("FloatCurve") and #z:GetKeys() > 0 else false)
end

local function hasPositionKeys(vector3Curve) -- 1 equivalent call inferred from this helper
	if not vector3Curve then
		return false
	end

	if not vector3Curve:IsA("Vector3Curve") then
		return false
	end
	return hasFloatCurveKeys(vector3Curve)
end

local function hasRotationKeys(eulerRotationCurve) -- 1 equivalent call inferred from this helper
	if not eulerRotationCurve then
		return false
	end

	if not eulerRotationCurve:IsA("EulerRotationCurve") then
		return false
	end
	return hasFloatCurveKeys(eulerRotationCurve)
end

function CurveAnimationFrameCalculator.calculateAnimFramesAtOrigin(count)
	local interval = 1 / getFIntUGCValidateMaxAnimationFPS()

	local function getCurveTracks()
		local curveTracks = {}

		local bodyPartFolderRoot = CurveAnimationHierarchyUtils.getBodyPartFolderRoot(count)
		assert(
			bodyPartFolderRoot,
			"CurveAnimation must have one and only one body part Folder child or HumanoidRootPart child."
		)

		local descendants = bodyPartFolderRoot:GetDescendants()
		table.insert(descendants, bodyPartFolderRoot)
		for _, folder in descendants do
			if folder:IsA("Folder") and CurveAnimationHierarchyUtils.getBodyPartToParentMap()[folder.Name] then
				local position = folder:FindFirstChild("Position")
				local rotation = folder:FindFirstChild("Rotation")
				curveTracks[folder.Name] = {
					pos = if hasPositionKeys(position) then position else nil, -- inferred equivalent call
					rot = if hasRotationKeys(rotation) then rotation else nil, -- inferred equivalent call
					faceControls = if folder.Name == Constants.NAMED_R15_BODY_PARTS.Head
						then folder:FindFirstChild(FaceControlsName)
						else nil,
				}
			end
		end

		return curveTracks
	end

	local function calculateCurveAnimLength(curveTracks)
		local maxTime = -1

		local function getMaxTimeFromFloatCurveChildren(instance)
			if not instance then
				return
			end

			for _, floatCurve in instance:GetChildren() do
				if not floatCurve:IsA("FloatCurve") then
					continue
				end
				for _, key in floatCurve:GetKeys() do
					maxTime = math.max(maxTime, key.Time)
				end
			end
		end

		for _, curveTrack in curveTracks do
			getMaxTimeFromFloatCurveChildren(curveTrack.pos)
			getMaxTimeFromFloatCurveChildren(curveTrack.rot)
			getMaxTimeFromFloatCurveChildren(curveTrack.faceControls)
		end
		return maxTime
	end

	local function calculateTransformsAtTime(p: number, curveTracks)
		local transformsAtTime = {}
		for k, curveTrack in curveTracks do
			local vector3
			if curveTrack.pos then
				vector3 = Vector3.new(unpack(curveTrack.pos:GetValueAtTime(p)))
			else
				vector3 = Vector3.zero
			end
			local v = if curveTrack.rot then curveTrack.rot:GetRotationAtTime(p) else CFrame.new()
			transformsAtTime[k] = v + vector3
		end
		return transformsAtTime
	end

	local function calculatePositionMagnitudeResultsAtTime(p: number, curveTracks)
		local magnitudes = {}
		for k, curveTrack in curveTracks do
			if curveTrack.pos then
				magnitudes[k] = Vector3.new(unpack(curveTrack.pos:GetValueAtTime(p))).Magnitude
			end
		end
		return magnitudes
	end

	local defaultCharacter = RigBuilder.createDefaultCharacter(false)
	local childrenByName = {}
	for _, child in defaultCharacter:GetChildren() do
		if CurveAnimationHierarchyUtils.isBodyPartFolderNameValid(child.Name) then
			childrenByName[child.Name] = child
		end
	end

	local curveTracks = getCurveTracks()
	local curveAnimLength = calculateCurveAnimLength(curveTracks)

	local allTransformsForFullBodies = {}
	local positionMagnitudeResultsAtTimes = {}

	local function addData(p: number) -- 2 equivalent calls inferred from this helper
		local transformsAtTime = calculateTransformsAtTime(p, curveTracks)

		local allTransformsForFullBody = AssetCalculator.calculateAllTransformsForFullBody(
			childrenByName,
			transformsAtTime
		)
		table.insert(allTransformsForFullBodies, allTransformsForFullBody)

		table.insert(positionMagnitudeResultsAtTimes, calculatePositionMagnitudeResultsAtTime(p, curveTracks))
	end

	local sum = 0
	while sum <= curveAnimLength do
		addData(sum) -- inferred equivalent call
		sum += interval
	end
	if curveAnimLength >= 0 then
		addData(curveAnimLength) -- inferred equivalent call
	end

	defaultCharacter:Destroy()
	return allTransformsForFullBodies, curveAnimLength, positionMagnitudeResultsAtTimes, curveTracks
end

return CurveAnimationFrameCalculator