local parent = script.Parent.Parent
local CurveAnimationHierarchyUtils = require(parent.util.CurveAnimationHierarchyUtils)

local function hasFloatCurveKeys(instance): boolean
	for _, floatCurve in instance:GetChildren() do
		if floatCurve:IsA("FloatCurve") and #floatCurve:GetKeys() > 0 then
			return true
		end
	end
	return false
end

local function rotationCurveHasKeys(instance) -- 1 equivalent call inferred from this helper
	if instance:IsA("EulerRotationCurve") then
		return hasFloatCurveKeys(instance)
	elseif instance:IsA("RotationCurve") then
		return instance:GetNumberOfKeys() > 0
	end
	return false
end

local function folderHasTracks(folder)
	local position = folder:FindFirstChild("Position")
	local rotation = folder:FindFirstChild("Rotation")
	return position ~= nil and position:IsA("Vector3Curve") and hasFloatCurveKeys(position)
		or rotation ~= nil and rotationCurveHasKeys(rotation) -- inferred equivalent call
end

local function subtreeHasTracks(folder): boolean
	if folderHasTracks(folder) then
		return true
	end
	for _, folder2 in folder:GetDescendants() do
		if folder2:IsA("Folder") and folderHasTracks(folder2) then
			return true
		end
	end
	return false
end

local function getFolderRoot(instance) -- 1 equivalent call inferred from this helper
	for _, folder in instance:GetChildren() do
		if folder:IsA("Folder") then
			return folder
		end
	end
	return nil
end

local function getAnimLength(folderRoot)
	local time = 0
	for _, descendant in folderRoot:GetDescendants() do
		if descendant:IsA("FloatCurve") then
			for _, key in descendant:GetKeys() do
				if time < key.Time then
					time = key.Time
				end
			end
		elseif descendant:IsA("RotationCurve") then
			local numberOfKeys = descendant:GetNumberOfKeys()
			if numberOfKeys > 0 then
				local keyAtIndex = descendant:GetKeyAtIndex(numberOfKeys)
				if time < keyAtIndex.Time then
					time = keyAtIndex.Time
				end
			end
		end
	end
	return time
end

local function samplePosition(folderRoot, time: number)
	local position = folderRoot:FindFirstChild("Position")
	if not position or not position:IsA("Vector3Curve") then
		return Vector3.zero
	end
	local x = position:FindFirstChild("X")
	local y = position:FindFirstChild("Y")
	local z = position:FindFirstChild("Z")
	return Vector3.new(
		if x and x:IsA("FloatCurve") then x:GetValueAtTime(time) else 0,
		if y and y:IsA("FloatCurve") then y:GetValueAtTime(time) else 0,
		if z and z:IsA("FloatCurve") then z:GetValueAtTime(time) else 0
	)
end

local function sampleRotation(folderRoot, time: number)
	local rotation = folderRoot:FindFirstChild("Rotation")
	if not rotation then
		return CFrame.new()
	end
	if rotation:IsA("EulerRotationCurve") then
		return rotation:GetRotationAtTime(time)
	elseif rotation:IsA("RotationCurve") then
		return rotation:GetRotationAtTime(time)
	end
	return CFrame.new()
end

local function buildPoseAtTime(folderRoot, time: number, byName)
	local pose = Instance.new("Pose")
	pose.Name = folderRoot.Name
	pose.Weight = 1

	local position = samplePosition(folderRoot, time)
	local rotation = sampleRotation(folderRoot, time)
	pose.CFrame = rotation + position

	local nameSet = {}
	for _, folder in folderRoot:GetChildren() do
		if
			folder:IsA("Folder")
			and not byName[folder.Name]
			and (
				CurveAnimationHierarchyUtils.isBodyPartFolderNameValid(folder.Name)
				or folder.Name == CurveAnimationHierarchyUtils.humanoidRootPartName
				or subtreeHasTracks(folder)
			)
		then
			byName[folder.Name] = true
			local poseAtTime = buildPoseAtTime(folder, time, byName)
			poseAtTime.Parent = pose
			nameSet[folder.Name] = true
		end
	end

	for _, acceptableChildBodyPartFolder in CurveAnimationHierarchyUtils.calculateAcceptableChildBodyPartFolders(folderRoot.Name) do
		local name = acceptableChildBodyPartFolder.Name
		if name and not nameSet[name] and not byName[name] then
			byName[name] = true
			local pose2 = Instance.new("Pose")
			pose2.Name = name
			pose2.CFrame = CFrame.new()
			pose2.Weight = 1
			pose2.Parent = pose
			nameSet[name] = true
		end
	end

	return pose
end

local function buildEmoteKeyframeSequenceFromCurveAnim(instance, value: number?)
	local v = value or 1 / 24
	local folderRoot = getFolderRoot(instance) -- inferred equivalent call
	if not folderRoot then
		warn("[buildEmoteKeyframeSequenceFromCurveAnim]: no folder root found in CurveAnimation")
		return Instance.new("KeyframeSequence")
	end

	local animLength = getAnimLength(folderRoot)
	if animLength <= 0 then
		warn("[buildEmoteKeyframeSequenceFromCurveAnim]: animation has no keyframes")
		return Instance.new("KeyframeSequence")
	end

	local emoteAnimation = Instance.new("KeyframeSequence")
	emoteAnimation.Name = "EmoteAnimation"

	local sum = 0
	while sum <= animLength + v * 0.5 do
		local time = math.min(sum, animLength)
		local keyframe = Instance.new("Keyframe")
		keyframe.Time = time

		local v2 = { [folderRoot.Name] = true }
		local poseAtTime = buildPoseAtTime(folderRoot, time, v2)
		poseAtTime.Parent = keyframe
		keyframe.Parent = emoteAnimation

		sum += v
	end

	return emoteAnimation
end

return buildEmoteKeyframeSequenceFromCurveAnim