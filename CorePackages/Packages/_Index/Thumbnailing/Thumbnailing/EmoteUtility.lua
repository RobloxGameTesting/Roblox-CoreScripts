local AnimationClipProvider = game:GetService("AnimationClipProvider")
local InsertService = game:GetService("InsertService")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")

local fallbackKeyframeSequenceAssetId = game:DefineFastString(
	"EmoteUtilityFallbackKeyframeSequenceAssetId",
	"10921261056"
)
local defineFastFlag = game:DefineFastFlag("EmoteUtilityDefaultMoodFromCharacter", false)
local defineFastFlag2 = game:DefineFastFlag("EmoteUtilityUseIdleAnimationFallback", false)

local defineFastFlag3 = game:DefineFastFlag("EmoteUtilityReportPoseAnimationDownloadFailure", false)
local defineFastFlag4 = game:DefineFastFlag("EmoteUtilityRetargetPoses", false)

local defineFastString = game:DefineFastString("EmoteUtilityCanonicalR15RigUri", "rbxasset://avatar/characterR15.rbxm")
local defineFastFlag5 = game:DefineFastFlag("EmoteUtilityCurveRotationOnlyJoints", false)
local defineFastFlag6 = game:DefineFastFlag("EmoteUtilityMoodOverride", false)

local EmoteUtility = {}

EmoteUtility.FallbackKeyframeSequenceAssetId = fallbackKeyframeSequenceAssetId
EmoteUtility.debugLoadAssetsFromFiles = false
EmoteUtility.mapAssetIdToFileName = nil

EmoteUtility.EmoteUtilitySupportAJU = true

EmoteUtility.FALLBACK_KEYFRAME_SEQUENCE_ASSET_URL = "http://www.roblox.com/asset/?id="
	.. fallbackKeyframeSequenceAssetId

local jointBetweenSet = {}

local function clearJointBlacklist() -- 4 equivalent calls inferred from this helper
	jointBetweenSet = {}
end

local function blacklistJoint(jointBetween) -- 1 equivalent call inferred from this helper
	jointBetweenSet[jointBetween] = true
end

local function jointIsBlacklisted(jointBetween): boolean -- 1 equivalent call inferred from this helper
	if not jointBetweenSet[jointBetween] then
		return false
	end
	return true
end

local function getCameraOffset(degrees: number, extentsSize: Vector3): number -- 1 equivalent call inferred from this helper
	local x, y, z = extentsSize.X, extentsSize.Y, extentsSize.Z

	local length = math.sqrt(x ^ 2 + y ^ 2 + z ^ 2)
	local v = 1 / math.tan(math.rad(degrees) / 2)

	return length / 2 * v
end

local function isOnRCC() -- 5 equivalent calls inferred from this helper
	local success, result = pcall(function(): boolean
		local getService = game.GetService

		return getService(game, "ThumbnailGenerator") ~= nil
	end)
	return success and result
end

local function getAnalyticsTarget(): string -- 3 equivalent calls inferred from this helper
	if isOnRCC() then -- inferred equivalent call
		return "RCC"
	end
	return "Client"
end

local function reportCounter(p: string, flag: boolean) -- 3 equivalent calls inferred from this helper
	local analyticsTarget = getAnalyticsTarget() -- inferred equivalent call
	local text = flag and "Success" or "Failure"
	local text2 = analyticsTarget .. "_" .. p .. "_" .. text

	RbxAnalyticsService:ReportCounter(text2)
end

local function getAnimationAndIsIdle(animationAssetIdOrUrl)
	assert(
		typeof(animationAssetIdOrUrl) == "number" or typeof(animationAssetIdOrUrl) == "string",
		"getAnimationAndIsIdle expects animationAssetIdOrUrl to be a number or string"
	)

	local instance
	local v, text

	if typeof(animationAssetIdOrUrl) == "number" then
		local result
		v, result = EmoteUtility.LoadAsset(animationAssetIdOrUrl)
		if v and result then
			instance = result:GetChildren()[1]
		end
		text = "EmoteUtility_LoadAsset"
	else
		local result
		v, result = pcall(function()
			return game:GetObjects(animationAssetIdOrUrl)[1]
		end)
		if v and result then
			instance = result
		end
		text = "EmoteUtility_GetObjects"
	end
	reportCounter(text, v) -- inferred equivalent call

	if not v or not instance then
		RbxAnalyticsService:SendEventDeferred(getAnalyticsTarget(), "EmoteUtility_getPoseAsset", text .. "_Failed", { -- inferred equivalent call
			animationAssetIdOrUrl = animationAssetIdOrUrl,
		})

		return nil, nil
	end

	assert(instance, "animation is non-nil. Silence type checker.")
	local flag = false
	if instance.ClassName == "Folder" then
		flag = true
		local instance2 = instance:FindFirstChild("Pose", true) or instance:FindFirstChild("pose", true)
		if instance2 == nil then
			instance2 = instance:FindFirstChild("Idle", true) or instance:FindFirstChild("idle", true)
		end
		if instance2 then
			instance = instance2:FindFirstChildWhichIsA("Animation", true)
		else
			instance = instance:FindFirstChildWhichIsA("Animation", true)
		end
	end

	return instance, flag
end

local function getAnimationClipByAssetId(keyframeSequenceId: string)
	local v
	local result
	if EmoteUtility.debugLoadAssetsFromFiles then
		local foundMatch
		for match in string.gmatch(keyframeSequenceId, ".*id=([0-9]+)") do
			foundMatch = match
		end
		assert(foundMatch, "assetId should be non-nil")
		local number = tonumber(foundMatch)
		assert(number, "assetIdAsNumber should be non-nil")

		local result2
		v, result2 = EmoteUtility.LoadAsset(number)
		if v and result2 then
			result = result2
		end
	else
		v, result = pcall(function()
			return AnimationClipProvider:GetAnimationClipAsync(keyframeSequenceId)
		end)
	end
	reportCounter("EmoteUtility_GetAnimationClipAsync", v) -- inferred equivalent call

	if not v then
		RbxAnalyticsService:SendEventDeferred(
			getAnalyticsTarget(), -- inferred equivalent call
			"EmoteUtility_GetAnimationClip",
			"EmoteUtility_GetAnimationClip_GetAnimationClipAsyncFailed",
			{ keyframeSequenceId = keyframeSequenceId }
		)
		return nil
	end

	return result
end

local function getControlNames(mainThumbnailKeyframe)
	local nameSet = {}
	for _, numberPose in mainThumbnailKeyframe:GetDescendants() do
		if numberPose:IsA("NumberPose") and numberPose.Parent and numberPose.Parent:IsA("Folder") then
			nameSet[numberPose.Name] = true
		end
	end
	return nameSet
end

local function getThumbnailKeyframeFromAnimationOrUrl(value, degrees: number, p: number?)
	local v = p
	local numberValue
	local animationClip

	if typeof(value) == "string" then
		animationClip = getAnimationClipByAssetId(value)
	else
		v = EmoteUtility.GetNumberValueWithDefault(value, "ThumbnailKeyframe", p)
		numberValue = EmoteUtility.GetNumberValueWithDefault(value, "ThumbnailTime", nil)
		animationClip = EmoteUtility.GetAnimationClip(value)
	end
	if not animationClip then
		return nil
	end

	local animationRigData = animationClip:FindFirstChildOfClass("AnimationRigData")
	if animationClip:IsA("KeyframeSequence") then
		return EmoteUtility.GetThumbnailKeyframe(v, animationClip, degrees), animationRigData
	elseif animationClip:IsA("CurveAnimation") then
		return EmoteUtility.GetThumbnailKeyframeFromCurve(numberValue, animationClip, degrees), animationRigData
	end

	error("Unsupported Animation type:" .. animationClip.ClassName)
	return nil
end

local function trySetProperty(child, name: string, value) -- 1 equivalent call inferred from this helper
	pcall(function()
		child[name] = value
	end)
end

local function applyControlsFolder(instance, p, instance2, byName)
	if not p then
		return
	end
	assert(p, "parentPose is non-nil. Silence type checker.")

	local child = instance:FindFirstChild(p.Name)
	if not child then
		return
	end

	local child2 = child:FindFirstChild(instance2.Name)
	if not child2 then
		return
	end

	for _, numberPose in instance2:GetChildren() do
		if numberPose:IsA("NumberPose") and (not defineFastFlag6 or not byName or not byName[numberPose.Name]) then
			trySetProperty(child2, numberPose.Name, numberPose.Value) -- inferred equivalent call
		end
	end
end

local function applyKeyframeControls(playerCharacterNeutralPose, moodKeyframe, moodSkippedControls)
	local function recurApplyControls(p, folder)
		if folder:IsA("Folder") then
			applyControlsFolder(
				playerCharacterNeutralPose,
				p,
				folder,
				if defineFastFlag6 then moodSkippedControls else nil
			)
		else
			for _, child in folder:GetChildren() do
				recurApplyControls(folder, child)
			end
		end
	end

	if moodKeyframe then
		for _, pose in moodKeyframe:GetPoses() do
			recurApplyControls(nil, pose)
		end
	end
end

local function applyKeyframeInner(instance, keyframe, p)
	local function recurApplyPoses(folder, instance2)
		if folder and instance2:IsA("Pose") then
			local child = instance:FindFirstChild(folder.Name)
			local child2 = instance:FindFirstChild(instance2.Name)
			local jointBetween = EmoteUtility.GetJointBetween(child, child2)

			if jointBetween and not jointIsBlacklisted(jointBetween) then -- inferred equivalent call
				assert(jointBetween, "joint is non-nil. Silence type checker.")

				jointBetween.Transform = instance2.CFrame
				blacklistJoint(jointBetween) -- inferred equivalent call
			end
		end

		if instance2:IsA("Folder") then
			applyControlsFolder(
				instance,
				folder,
				instance2,
				if defineFastFlag6 then p else nil
			)
		else
			for _, child in instance2:GetChildren() do
				recurApplyPoses(instance2, child)
			end
		end
	end

	if keyframe then
		for _, folder in pairs(keyframe:GetPoses()) do
			if folder:IsA("Folder") then
				continue
			end

			for _, child in folder:GetChildren() do
				recurApplyPoses(folder, child)
			end
		end
	end
end

local function getRotatedKeyframe(keyframe, degrees: number?)
	if not degrees or degrees == 0 then
		return keyframe
	end
	assert(degrees, "rotationDegrees is non-nil. Silence type checker.")

	local clone = keyframe:Clone()

	local pose = clone:GetPoses()[1]
	if pose then
		local subPose = pose:GetSubPoses()[1]
		if subPose then
			subPose.CFrame *= CFrame.Angles(0, math.rad(degrees), 0)
		end
	end

	return clone
end

local function getRotationCFrame(instance, time: number)
	if instance:IsA("EulerRotationCurve") then
		return instance:GetRotationAtTime(time)
	elseif instance:IsA("RotationCurve") then
		return instance:GetValueAtTime(time)
	end
	error("Unsupported rotation type:" .. instance.ClassName)
	return nil
end

local function findAttachmentsRecur(instance, byName)
	for _, child in pairs(instance:GetChildren()) do
		if child:IsA("Attachment") then
			byName[child.Name] = child
		elseif not child:IsA("Tool") and not child:IsA("Accoutrement") then
			findAttachmentsRecur(child, byName)
		end
	end
end

local function findAttachmentsInTool(instance) -- 1 equivalent call inferred from this helper
	local attachmentsInTool = {}
	findAttachmentsRecur(instance, attachmentsInTool)
	return attachmentsInTool
end

local function findAttachmentsInCharacter(instance) -- 1 equivalent call inferred from this helper
	local attachmentsInCharacter = {}
	findAttachmentsRecur(instance, attachmentsInCharacter)
	return attachmentsInCharacter
end

local function weldAttachments(instance, instance2) -- 1 equivalent call inferred from this helper
	local weld = Instance.new("Weld")
	weld.Part0 = instance.Parent
	weld.Part1 = instance2.Parent
	weld.C0 = instance.CFrame
	weld.C1 = instance2.CFrame
	weld.Parent = instance.Parent
	return weld
end

local function attachToolToCharacter(parent, humanoid, tool)
	local attachmentsInCharacter = findAttachmentsInCharacter(parent) -- inferred equivalent call
	local attachmentsInTool = findAttachmentsInTool(tool) -- inferred equivalent call
	local flag = false
	for _, instance in pairs(attachmentsInTool) do
		local instance2 = attachmentsInCharacter[instance.Name]
		if instance2 then
			flag = true
			weldAttachments(instance2, instance) -- inferred equivalent call
		end
	end
	if flag then
		tool.Parent = parent
	else
		tool.Parent = nil
		local handle = tool:FindFirstChild("Handle")
		local grip = tool.Grip
		if handle and grip then
			local rightGripAttachment = attachmentsInCharacter.RightGripAttachment
			if rightGripAttachment then
				local parent2 = rightGripAttachment.Parent
				handle.CFrame = parent2.CFrame * rightGripAttachment.CFrame * grip:Inverse()
			end
		end
		humanoid:EquipTool(tool)
	end
end

local function getToolBodyLayersInPriorityOrder(data)
	local toolBodyLayersInPriorityOrder = {}
	local function addLayer(keyframe, sourceRig) -- 4 equivalent calls inferred from this helper
		if keyframe then
			table.insert(toolBodyLayersInPriorityOrder, { keyframe = keyframe, sourceRig = sourceRig })
		end
	end
	if data.suggestedKeyframeFromTool then
		addLayer(data.suggestedKeyframeFromTool, data.suggestedToolSourceRig) -- inferred equivalent call

		addLayer(data.poseKeyframe, data.poseSourceRig) -- inferred equivalent call
	else
		addLayer(data.defaultToolKeyframe, data.defaultToolSourceRig) -- inferred equivalent call

		if data.originalAnimationAssetId ~= nil then
			addLayer(data.poseKeyframe, data.poseSourceRig) -- inferred equivalent call
		end
	end
	return toolBodyLayersInPriorityOrder
end

local function applyR15KeyframeWithTool(playerCharacterNeutralPose, humanoid, tool, keyframesForPose)
	for _, v in getToolBodyLayersInPriorityOrder(keyframesForPose) do
		applyKeyframeInner(playerCharacterNeutralPose, v.keyframe)
	end

	attachToolToCharacter(playerCharacterNeutralPose, humanoid, tool)
end

local function rotationBetween(vector: Vector3, localVector: Vector3): CFrame
	local cross = vector:Cross(localVector)
	if cross.Magnitude < 1e-6 then
		return CFrame.new()
	end
	return CFrame.fromAxisAngle(cross.Unit, math.atan2(cross.Magnitude, vector:Dot(localVector)))
end

local function asAnimatableJoint(instance) -- 2 equivalent calls inferred from this helper
	if instance and instance:IsA("Motor6D") then
		return instance
	end
	if instance and instance:IsA("AnimationConstraint") and instance.Attachment0 and instance.Attachment1 then
		return instance
	end

	return nil
end

local function findJointInPart(instance, childName: string, childName2: string) -- 3 equivalent calls inferred from this helper
	local child = instance:FindFirstChild(childName)
	return asAnimatableJoint(child and child:FindFirstChild(childName2)) -- inferred equivalent call
end

local function findBodyJoint(instance, childName: string): Instance?
	for _, part in instance:GetChildren() do
		if part:IsA("BasePart") then
			local bone = part:FindFirstChild(childName, true)
			if bone and (bone:IsA("Bone") or asAnimatableJoint(bone)) then -- inferred equivalent call
				return bone
			end
		end
	end
	return nil
end

local function getJointLocalFrames(motor6D) -- 3 equivalent calls inferred from this helper
	if motor6D:IsA("Motor6D") then
		return motor6D.C0, motor6D.C1
	end
	local function inPart(attachment)
		local cframe = attachment.CFrame
		local parent = attachment.Parent
		while parent and parent:IsA("Bone") do
			cframe = parent.CFrame * cframe
			parent = parent.Parent
		end
		return cframe
	end

	return inPart(motor6D.Attachment0), inPart(motor6D.Attachment1)
end

local function getArmRestGeometry(instance, p: string)
	local jointInPart = findJointInPart(instance, p .. "UpperArm", p .. "Shoulder") -- inferred equivalent call
	local jointInPart2 = findJointInPart(instance, p .. "LowerArm", p .. "Elbow") -- inferred equivalent call
	local jointInPart3 = findJointInPart(instance, p .. "Hand", p .. "Wrist") -- inferred equivalent call
	if not jointInPart or not jointInPart2 or not jointInPart3 then
		return nil
	end
	local jointLocalFrames, cframe = getJointLocalFrames(jointInPart) -- inferred equivalent call
	local jointLocalFrames2, cframe2 = getJointLocalFrames(jointInPart2) -- inferred equivalent call
	local jointLocalFrames3 = getJointLocalFrames(jointInPart3) -- inferred equivalent call
	local product = jointLocalFrames * cframe:Inverse()
	local elbowFrame = product * jointLocalFrames2
	local product2 = elbowFrame * cframe2:Inverse()
	local product3 = product2 * jointLocalFrames3
	return {
		shoulderFrame = jointLocalFrames,
		elbowFrame = elbowFrame,
		upperDirection = (elbowFrame.Position - product.Position).Unit,
		lowerDirection = (product3.Position - product2.Position).Unit,
	}
end

local function ensureRigDescription(parent): boolean
	if parent:FindFirstChildWhichIsA("HumanoidRigDescription", true) then
		return false
	end

	local humanoidRigDescription = Instance.new("HumanoidRigDescription")

	local jointNames = humanoidRigDescription:GetJointNames()
	for _, enumItem in Enum.RigLabel:GetEnumItems() do
		if table.find(jointNames, enumItem.Name) then
			local bodyJoint = findBodyJoint(parent, enumItem.Name)
			if bodyJoint then
				humanoidRigDescription:SetJoint(enumItem, bodyJoint)
			end
		end
	end

	local list = {
		{
			name = "Right",
			outward = Vector3.xAxis,
			shoulder = Enum.RigLabel.RightShoulder,
			elbow = Enum.RigLabel.RightElbow,
		},
		{
			name = "Left",
			outward = -Vector3.xAxis,
			shoulder = Enum.RigLabel.LeftShoulder,
			elbow = Enum.RigLabel.LeftElbow,
		},
	}
	for _, item in list do
		local armRestGeometry = getArmRestGeometry(parent, item.name)
		if armRestGeometry then
			humanoidRigDescription:SetTposeAdjustment(
				item.shoulder,
				rotationBetween(
					armRestGeometry.shoulderFrame:VectorToObjectSpace(armRestGeometry.upperDirection),
					armRestGeometry.shoulderFrame:VectorToObjectSpace(item.outward)
				)
			)
			humanoidRigDescription:SetTposeAdjustment(
				item.elbow,
				rotationBetween(
					armRestGeometry.elbowFrame:VectorToObjectSpace(armRestGeometry.lowerDirection),
					armRestGeometry.elbowFrame:VectorToObjectSpace(armRestGeometry.upperDirection)
				)
			)
		end
	end

	humanoidRigDescription.Parent = parent
	return true
end

local function restsArmsDown(playerCharacterNeutralPose): boolean
	for _, v in { "Right", "Left" } do
		local armRestGeometry = getArmRestGeometry(playerCharacterNeutralPose, v)
		if
			armRestGeometry
			and math.deg(math.acos(math.clamp(armRestGeometry.upperDirection:Dot(-Vector3.yAxis), -1, 1))) > 30
		then
			return false
		end
	end

	return true
end

EmoteUtility.RestsArmsDown = restsArmsDown
EmoteUtility.EnsureRigDescription = ensureRigDescription

local v

local function loadCanonicalR15Rig()
	if v then
		return
	end
	local success, result = pcall(function()
		return game:GetObjects(defineFastString)[1]
	end)
	local v2
	if success and result and result:IsA("Model") then
		ensureRigDescription(result)
		local animationRigData = Instance.new("AnimationRigData")
		if animationRigData:LoadFromModel(result) then
			v2 = animationRigData
		end
	end
	reportCounter("EmoteUtility_GetCanonicalR15Rig", v2 ~= nil) -- inferred equivalent call
	v = v2
end

local priorities = {
	Enum.AnimationPriority.Action4,
	Enum.AnimationPriority.Action3,
	Enum.AnimationPriority.Action2,
	Enum.AnimationPriority.Action,
	Enum.AnimationPriority.Movement,
	Enum.AnimationPriority.Idle,
}

local object = setmetatable({}, { __mode = "k" })

local function stopRetargetedTracks(playerCharacterNeutralPose)
	local instances = object[playerCharacterNeutralPose]
	if not instances then
		return
	end
	for _, instance in instances do
		instance:Stop(0)
		instance:Destroy()
	end
	object[playerCharacterNeutralPose] = nil
end

local function applyKeyframesRetargeted(playerCharacterNeutralPose, parent, toolBodyLayersInPriorityOrder): boolean
	local sourceRigs = {}
	for k, item in toolBodyLayersInPriorityOrder do
		local sourceRig = item.sourceRig or v
		if not sourceRig then
			return false
		end
		sourceRigs[k] = sourceRig
	end

	for _, animationConstraint in playerCharacterNeutralPose:GetDescendants() do
		if animationConstraint:IsA("AnimationConstraint") then
			animationConstraint.Enabled = true
		end
	end

	local animator = parent:FindFirstChildOfClass("Animator")
	if ensureRigDescription(playerCharacterNeutralPose) and animator then
		animator:Destroy()
		animator = nil
	end
	if not animator then
		local animator2 = Instance.new("Animator")
		animator2.Parent = parent
		animator = animator2
	end
	assert(animator, "animator is non-nil. Silence type checker.")

	stopRetargetedTracks(playerCharacterNeutralPose)
	local tracks = {}
	object[playerCharacterNeutralPose] = tracks
	local count = 1

	for k, item in toolBodyLayersInPriorityOrder do
		local keyframeSequence = Instance.new("KeyframeSequence")
		for _, time in { 0, 1 } do
			local keyframeClone = item.keyframe:Clone()
			keyframeClone.Time = time
			keyframeClone.Parent = keyframeSequence
		end
		sourceRigs[k]:Clone().Parent = keyframeSequence

		local animation = Instance.new("Animation")
		animation.AnimationId = AnimationClipProvider:RegisterActiveAnimationClip(keyframeSequence)
		local track = animator:LoadAnimation(animation)
		track.Priority = priorities[math.min(count, #priorities)]
		track:Play(0)
		table.insert(tracks, track)
		count += 1
	end
	animator:StepAnimations(1 / 30)
	return true
end

local function getMainThumbnailKeyframe(instance, originalAnimationAssetId, flag: boolean, flag2: boolean?)
	local thumbnailKeyframe
	local v
	local flag3 = false
	local v2

	if originalAnimationAssetId then
		v2 = originalAnimationAssetId
		local animationAndIsIdle, v3 = getAnimationAndIsIdle(originalAnimationAssetId)

		if animationAndIsIdle == nil then
			return nil, flag3, v2
		end
		assert(animationAndIsIdle, "animation is non-nil. Silence type checker.")

		if not v3 then
			flag3 = true
		end

		local numberValue = 0
		if flag then
			numberValue = EmoteUtility.GetNumberValueWithDefault(animationAndIsIdle, "ThumbnailCharacterRotation", 0)
		end

		thumbnailKeyframe, v = getThumbnailKeyframeFromAnimationOrUrl(animationAndIsIdle, numberValue)
	elseif flag2 then
		local animation = EmoteUtility.FALLBACK_KEYFRAME_SEQUENCE_ASSET_URL
		local animate = instance:FindFirstChild("Animate")
		if animate then
			local instance2 = animate:FindFirstChild("Pose") or animate:FindFirstChild("pose")
			if not instance2 and defineFastFlag2 then
				instance2 = animate:FindFirstChild("Idle") or animate:FindFirstChild("idle")
			end

			local animation2 = if instance2 then instance2:FindFirstChildOfClass("Animation") else nil

			if animation2 then
				animation = animation2
			end
		end

		thumbnailKeyframe, v = getThumbnailKeyframeFromAnimationOrUrl(animation, 0, 1)
		if typeof(animation) == "string" then
			v2 = animation
		else
			v2 = animation.AnimationId
		end
	end

	return thumbnailKeyframe, flag3, v2, v
end

local function getMoodThumbnailKeyframe(animationAssetIdOrUrl) -- 3 equivalent calls inferred from this helper
	if not animationAssetIdOrUrl then
		return nil
	end
	assert(animationAssetIdOrUrl, "moodAssetId is non-nil. Silence type checker.")

	local animationAndIsIdle = getAnimationAndIsIdle(animationAssetIdOrUrl)

	if animationAndIsIdle == nil then
		return nil
	end
	assert(animationAndIsIdle, "animation is non-nil. Silence type checker.")

	return getThumbnailKeyframeFromAnimationOrUrl(animationAndIsIdle, 0)
end

local function getToolKeyframes(instance, flag: boolean)
	local thumbnailPose
	local thumbnailKeyframe
	local animationRigData
	local animationRigData2
	local tool = instance:FindFirstChildOfClass("Tool")
	if not tool then
		return nil, nil
	end
	assert(tool, "tool is non-nil. Silence type checker.")

	local flag2 = false
	if not flag then
		thumbnailPose = tool:FindFirstChild("ThumbnailPose")
		if thumbnailPose and thumbnailPose:IsA("Keyframe") then
			flag2 = true

			animationRigData = thumbnailPose:FindFirstChildOfClass("AnimationRigData")
		end
	end

	if not flag2 then
		thumbnailPose = nil
		local animate = instance:FindFirstChild("Animate")
		if not animate then
			return nil, nil
		end
		assert(animate, "animateScript is non-nil. Silence type checker.")
		local toolnone = animate:FindFirstChild("toolnone")
		if not toolnone then
			return nil, nil
		end
		assert(toolnone, "toolNoneStringValue is non-nil. Silence type checker.")
		local toolNoneAnim = toolnone:FindFirstChild("ToolNoneAnim")
		if toolNoneAnim then
			local animationClip = EmoteUtility.GetAnimationClip(toolNoneAnim)
			if not animationClip then
				return nil, nil
			end

			assert(animationClip, "toolAnimationClip is non-nil. Silence type checker.")
			assert(animationClip:IsA("KeyframeSequence"), "ToolNoneAnim must be a KeyframeSequence")

			thumbnailKeyframe = EmoteUtility.GetThumbnailKeyframe(nil, animationClip, 0)
			animationRigData2 = animationClip:FindFirstChildOfClass("AnimationRigData")

			if not tool:IsDescendantOf(instance) then
				return nil, nil
			end
		end
	end

	return thumbnailPose, thumbnailKeyframe, animationRigData, animationRigData2
end

local function getAttachmentCFrame(attachment)
	local attachmentCFrame = attachment.CFrame
	local parent = attachment.Parent

	while parent and parent:IsA("Bone") do
		if defineFastFlag4 then
			attachmentCFrame = parent.CFrame * parent.Transform * attachmentCFrame
		else
			attachmentCFrame = parent.CFrame * attachmentCFrame
		end

		parent = parent.Parent
	end
	return attachmentCFrame
end

local function getJointParts(instance)
	if instance:IsA("JointInstance") then
		return instance.Part0, instance.Part1
	elseif instance:IsA("Constraint") then
		local attachment0 = instance.Attachment0
		local attachment1 = instance.Attachment1
		return
			attachment0 and attachment0:FindFirstAncestorWhichIsA("BasePart"),
			attachment1 and attachment1:FindFirstAncestorWhichIsA("BasePart")
	end

	return nil, nil
end

local function applyCFrame(part0, part1, instance, jointPose: CFrame)
	if instance:IsA("AnimationConstraint") then
		local attachment0 = instance.Attachment0
		local attachment1 = instance.Attachment1
		part1.CFrame = part0.CFrame
			* getAttachmentCFrame(attachment0)
			* jointPose
			* getAttachmentCFrame(attachment1):Inverse()
	elseif instance:IsA("Motor6D") then
		local c0 = instance.C0
		local c1 = instance.C1
		part1.Anchored = true
		part1.CFrame = part0.CFrame * c0 * jointPose * c1:Inverse()
	end
end

local function getJointPose(instance)
	if instance:IsA("AnimationConstraint") then
		return instance.Transform
	elseif instance:IsA("Motor6D") then
		local transform = instance.Transform
		if instance.CurrentAngle ~= 0 then
			transform *= CFrame.Angles(0, 0, instance.CurrentAngle)
		end
		return transform
	end
	error("Unsupported joint type:" .. instance.ClassName)
	return CFrame.new()
end

function EmoteUtility.ForceAnimationToStep(instance)
	local parts = { (instance:FindFirstChild("HumanoidRootPart")) }
	local part0Set = {}
	local list = {}

	while #parts > 0 do
		local part0 = table.remove(parts, 1)
		if part0Set[part0] then
			continue
		end
		part0Set[part0] = true

		for _, joint in part0:GetJoints() do
			if not joint:IsA("Motor6D") and not joint:IsA("AnimationConstraint") then
				continue
			end

			local jointParts, part1 = getJointParts(joint)
			if jointParts == part0 and part1 and not part0Set[part1] then
				table.insert(list, { part0 = part0, part1 = part1, joint = joint })
				table.insert(parts, part1)
			end
		end
	end

	for _, animationConstraint in instance:GetDescendants() do
		if animationConstraint:IsA("AnimationConstraint") then
			animationConstraint.Enabled = false
		end
	end

	for _, item in list do
		local joint = item.joint
		if joint:IsA("Motor6D") or joint:IsA("AnimationConstraint") then
			local jointPose = getJointPose(joint)
			applyCFrame(item.part0, item.part1, joint, jointPose)
		end
	end
end

function EmoteUtility.LoadAsset(p: number)
	local success, result = pcall(function()
		if EmoteUtility.debugLoadAssetsFromFiles and EmoteUtility.mapAssetIdToFileName then
			local mappedAssetId = EmoteUtility.mapAssetIdToFileName(p)
			return InsertService:LoadLocalAsset("rbxasset://" .. mappedAssetId)
		end
		return InsertService:LoadAsset(p)
	end)

	return success, result
end

function EmoteUtility.SetDebugLoadAssetsFromFiles(debugLoadAssetsFromFiles: boolean, mapAssetIdToFileName)
	EmoteUtility.debugLoadAssetsFromFiles = debugLoadAssetsFromFiles
	EmoteUtility.mapAssetIdToFileName = mapAssetIdToFileName
end

function EmoteUtility.GetJointBetween(child, child2)
	if not child or not child2 then
		return nil
	end
	assert(child, "part0 is non-nil. Silence type checker.")
	assert(child2, "part1 is non-nil. Silence type checker.")

	for _, child3 in child2:GetChildren() do
		if child3:IsA("Motor6D") and child3.Part0 == child then
			return child3
		elseif child3:IsA("AnimationConstraint") and child3.Part0 == child then
			return child3
		end
	end

	return nil
end

EmoteUtility.GetMotor6DBetween = EmoteUtility.GetJointBetween

function EmoteUtility.PoseKeyframeHasFaceAnimation(mainThumbnailKeyframe): boolean
	if not mainThumbnailKeyframe then
		return false
	end
	assert(mainThumbnailKeyframe, "poseKeyframe is non-nil. Silence type checker.")

	local function recurHasFaceAnimation(folder): boolean
		if folder:IsA("Folder") then
			return true
		end
		for _, child in folder:GetChildren() do
			if recurHasFaceAnimation(child) then
				return true
			end
		end

		return false
	end

	for _, pose in pairs(mainThumbnailKeyframe:GetPoses()) do
		if recurHasFaceAnimation(pose) then
			return true
		end
	end
	return false
end

function EmoteUtility.ApplyKeyframe(instance, moodThumbnailKeyframe)
	clearJointBlacklist() -- inferred equivalent call
	applyKeyframeInner(instance, moodThumbnailKeyframe)
	clearJointBlacklist() -- inferred equivalent call
	if isOnRCC() then -- inferred equivalent call
		EmoteUtility.ForceAnimationToStep(instance)
	end
end

function EmoteUtility.GetNumberValueWithDefault(instance, childName: string, p: number?)
	local numberValue = p
	local numberValue2 = instance:FindFirstChild(childName)
	if numberValue2 and numberValue2:IsA("NumberValue") then
		numberValue = numberValue2.Value
	end
	return numberValue
end

function EmoteUtility.GetAnimationClip(instance)
	if instance:IsA("KeyframeSequence") then
		return instance
	elseif instance:IsA("CurveAnimation") then
		return instance
	elseif instance:IsA("Animation") then
		return getAnimationClipByAssetId(instance.AnimationId)
	end
	error("Cannot get AnimationClip from type:" .. instance.ClassName)
	return nil
end

function EmoteUtility.GetThumbnailKeyframe(key: number?, animationClip, degrees: number)
	local keyframes = animationClip:GetKeyframes()

	local keyframe
	if key and key > 0 and key <= #keyframes then
		keyframe = keyframes[key]
	else
		keyframe = keyframes[math.ceil(#keyframes / 2)]
	end

	return getRotatedKeyframe(keyframe, degrees)
end

function EmoteUtility.GetCurveAnimationTimeLength(animationClip)
	local maxTime = 0

	for _, floatCurve in animationClip:GetDescendants() do
		if not floatCurve:IsA("FloatCurve") or floatCurve.Length == 0 then
			continue
		end

		local time = floatCurve:GetKeyAtIndex(floatCurve.Length).Time
		maxTime = math.max(maxTime, time)
	end

	return maxTime
end

function EmoteUtility.GetThumbnailKeyframeFromCurve(time: number?, animationClip, degrees: number)
	local curveAnimationTimeLength = EmoteUtility.GetCurveAnimationTimeLength(animationClip)

	if not time or time < 0 or time > curveAnimationTimeLength then
		time = curveAnimationTimeLength / 2
	end

	assert(time, "thumbnailTime should be non-nil. Silence type checker")

	local childSet = {
		Position = true,
		Rotation = true,
	}

	local function hasSubFolders(folder): boolean -- 1 equivalent call inferred from this helper
		for _, folder2 in folder:GetChildren() do
			if folder2:IsA("Folder") then
				return true
			end
		end
		return false
	end

	local function recurGenerateKeyframe(parent, folder)
		local parent2

		local position = folder:FindFirstChild("Position")
		local rotation = folder:FindFirstChild("Rotation")

		local v = if defineFastFlag5 then position or rotation else position and rotation
		if v then
			local cframe = if rotation then getRotationCFrame(rotation, time) else CFrame.new()
			if not cframe and defineFastFlag5 then
				cframe = CFrame.new()
			end

			if cframe then
				if position then
					cframe += Vector3.new(table.unpack(position:GetValueAtTime(time)))
				end

				local pose = Instance.new("Pose")
				pose.CFrame = cframe
				pose.Name = folder.Name
				pose.Parent = parent
				parent2 = pose
			end
		elseif hasSubFolders(folder) then -- inferred equivalent call
			local cframe = CFrame.new()

			local pose = Instance.new("Pose")
			pose.CFrame = cframe
			pose.Name = folder.Name
			pose.Parent = parent
			parent2 = pose
		else
			local folder2 = Instance.new("Folder")
			folder2.Name = folder.Name
			folder2.Parent = parent
			parent2 = folder2
		end

		for _, child in folder:GetChildren() do
			if child:IsA("FloatCurve") and not childSet[child] then
				local numberPose = Instance.new("NumberPose")
				numberPose.Name = child.Name
				local valueAtTime = child:GetValueAtTime(time) or 0

				assert(valueAtTime, "valueAtTime should be non-nil. Silence type checker.")
				numberPose.Value = valueAtTime
				numberPose.Parent = parent2
			elseif child:IsA("Folder") then
				recurGenerateKeyframe(parent2, child)
			end
		end
	end

	local keyframe = Instance.new("Keyframe")
	keyframe.Name = animationClip.Name
	keyframe.Time = time
	for _, folder in animationClip:GetChildren() do
		if folder:IsA("Folder") then
			recurGenerateKeyframe(keyframe, folder)
		end
	end

	return getRotatedKeyframe(keyframe, degrees)
end

function EmoteUtility.ClearPlayerCharacterFace(instance)
	local faceControls = instance:FindFirstChildWhichIsA("FaceControls", true)
	if faceControls then
		local parent = faceControls.Parent
		local children = faceControls:GetChildren()
		local faceControls2 = Instance.new("FaceControls")
		faceControls2.Parent = parent
		for _, child in children do
			child.Parent = faceControls2
		end
		faceControls:Destroy()
	end
end

function EmoteUtility.AdjustArmOnR6ForTool(playerCharacterNeutralPose)
	local tool = playerCharacterNeutralPose:FindFirstChildOfClass("Tool")
	local torso = playerCharacterNeutralPose:FindFirstChild("Torso")
	if torso then
		local rightShoulder = torso:FindFirstChild("Right Shoulder")
		if rightShoulder then
			if tool then
				rightShoulder.CurrentAngle = math.rad(90)
				rightShoulder.DesiredAngle = math.rad(90)
			else
				rightShoulder.CurrentAngle = 0
				rightShoulder.DesiredAngle = 0
			end
		end
	end
end

function EmoteUtility.SetPlayerCharacterFace(instance, value)
	if not value then
		return
	end
	if value == "" then
		return
	end
	if value == 0 then
		return
	end

	assert(
		typeof(value) == "number" or typeof(value) == "string",
		"EmoteUtility.SetPlayerCharacterFace expects animationAssetIdOrUrl to be a number or string"
	)

	local humanoid = instance:FindFirstChildOfClass("Humanoid")

	if not humanoid then
		return
	end
	local moodThumbnailKeyframe = getMoodThumbnailKeyframe(value) -- inferred equivalent call
	if not moodThumbnailKeyframe then
		return
	end

	EmoteUtility.ClearPlayerCharacterFace(instance)
	EmoteUtility.ApplyKeyframe(instance, moodThumbnailKeyframe)
end

function EmoteUtility.SetPlayerCharacterNeutralPose(playerCharacterNeutralPose)
	local humanoid = playerCharacterNeutralPose:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end
	assert(humanoid, "humanoid should be non-nil. Silence type checker.")

	humanoid:BuildRigFromAttachments()

	if humanoid.RigType ~= Enum.HumanoidRigType.R15 then
		return
	end

	EmoteUtility.ClearPlayerCharacterFace(playerCharacterNeutralPose)

	local function recurResetJoint(instance)
		if
			instance:IsA("Motor6D")
			or instance:IsA("AnimationConstraint")
			or defineFastFlag4 and instance:IsA("Bone")
		then
			instance.Transform = CFrame.new()
		end

		local children = instance:GetChildren()
		for _, child in children do
			recurResetJoint(child)
		end
	end

	recurResetJoint(playerCharacterNeutralPose)
end

function EmoteUtility.FindDefaultMoodAnimationId(instance)
	local animate = instance:FindFirstChild("Animate")
	if not animate then
		return nil
	end

	local mood = animate:FindFirstChild("mood")
	if not mood then
		return nil
	end

	local animation = mood:FindFirstChildOfClass("Animation")
	if not animation or animation.AnimationId == "" then
		return nil
	end

	return animation.AnimationId
end

local function loadKeyframesForPoseR15(
	instance,
	originalAnimationAssetId: number?,
	value: number?,
	flag: boolean?,
	flag2: boolean?
)
	local keyframesForPoseR15 = {}
	keyframesForPoseR15.originalAnimationAssetId = originalAnimationAssetId
	local flag3 = not flag2

	if defineFastFlag4 and isOnRCC() then -- inferred equivalent call
		loadCanonicalR15Rig()
	end

	local mainThumbnailKeyframe, v, finalAnimationAssetIdOrUrl, poseSourceRig = getMainThumbnailKeyframe(
		instance,
		originalAnimationAssetId,
		not flag,
		flag3
	)

	local toolKeyframes, defaultToolKeyframe, suggestedToolSourceRig, defaultToolSourceRig

	if not flag2 and mainThumbnailKeyframe then
		toolKeyframes, defaultToolKeyframe, suggestedToolSourceRig, defaultToolSourceRig = getToolKeyframes(instance, v)
	end

	local thumbnailKeyframe, moodSourceRig

	local flag4 = false
	if defineFastFlag or value and value ~= 0 then
		if defineFastFlag6 then
			flag4 = true
			if v and mainThumbnailKeyframe then
				keyframesForPoseR15.moodSkippedControls = getControlNames(mainThumbnailKeyframe)
			else
				keyframesForPoseR15.moodSkippedControls = nil
			end
		elseif
			originalAnimationAssetId == nil
			or not EmoteUtility.PoseKeyframeHasFaceAnimation(mainThumbnailKeyframe)
		then
			flag4 = true
		end
	end

	if flag4 then
		if defineFastFlag then
			if value and value ~= 0 then
				thumbnailKeyframe, moodSourceRig = getMoodThumbnailKeyframe(value) -- inferred equivalent call
			end

			if not thumbnailKeyframe then
				local defaultMoodAnimationId = EmoteUtility.FindDefaultMoodAnimationId(instance)
				if defaultMoodAnimationId then
					local animationClip = getAnimationClipByAssetId(defaultMoodAnimationId)
					if animationClip and animationClip:IsA("KeyframeSequence") then
						thumbnailKeyframe = EmoteUtility.GetThumbnailKeyframe(nil, animationClip, 0)
						moodSourceRig = animationClip:FindFirstChildOfClass("AnimationRigData")
					end
				end
			end
		else
			thumbnailKeyframe, moodSourceRig = getMoodThumbnailKeyframe(value) -- inferred equivalent call
		end
	end

	keyframesForPoseR15.poseKeyframe = mainThumbnailKeyframe
	keyframesForPoseR15.moodKeyframe = thumbnailKeyframe
	keyframesForPoseR15.defaultToolKeyframe = defaultToolKeyframe
	keyframesForPoseR15.suggestedKeyframeFromTool = toolKeyframes
	keyframesForPoseR15.finalAnimationAssetIdOrUrl = finalAnimationAssetIdOrUrl
	keyframesForPoseR15.poseSourceRig = poseSourceRig
	keyframesForPoseR15.moodSourceRig = moodSourceRig
	keyframesForPoseR15.defaultToolSourceRig = defaultToolSourceRig
	keyframesForPoseR15.suggestedToolSourceRig = suggestedToolSourceRig

	return keyframesForPoseR15
end

function EmoteUtility.LoadKeyframesForPose(
	instance,
	originalAnimationAssetId: number?,
	value: number?,
	flag: boolean?,
	flag2: boolean?
)
	assert(instance, "character should be non-nil")
	if originalAnimationAssetId ~= nil then
		assert(
			typeof(originalAnimationAssetId) == "number",
			"EmoteUtility.LoadKeyframesForPose expects animationAssetId to be a number or nil"
		)

		assert(
			originalAnimationAssetId > 0,
			"EmoteUtility.LoadKeyframesForPose expects animationAssetId to be a real asset ID (positive number)"
		)
	end

	if value ~= nil then
		assert(typeof(value) == "number", "EmoteUtility.LoadKeyframesForPose expects moodAssetId to be a number or nil")
	end

	local humanoid = instance:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return nil
	end
	assert(humanoid, "humanoid should be non-nil. Silence type checker.")

	if humanoid.RigType == Enum.HumanoidRigType.R15 then
		return loadKeyframesForPoseR15(instance, originalAnimationAssetId, value, flag, flag2)
	end

	return { originalAnimationAssetId = originalAnimationAssetId }
end

function EmoteUtility.ApplyKeyframesForPose(playerCharacterNeutralPose, keyframesForPose)
	assert(playerCharacterNeutralPose, "character should be non-nil")
	if not keyframesForPose then
		return
	end
	assert(keyframesForPose, "keyframesForPose should be non-nil. Silence type checker.")

	local humanoid = playerCharacterNeutralPose:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end
	assert(humanoid, "humanoid should be non-nil. Silence type checker.")

	EmoteUtility.SetPlayerCharacterNeutralPose(playerCharacterNeutralPose)
	clearJointBlacklist() -- inferred equivalent call

	local tool = playerCharacterNeutralPose:FindFirstChildOfClass("Tool")
	local result = false

	local v = defineFastFlag4
		and humanoid.RigType == Enum.HumanoidRigType.R15
		and isOnRCC() -- inferred equivalent call
		and (
			not restsArmsDown(playerCharacterNeutralPose)
			or tool ~= nil
				and keyframesForPose.suggestedKeyframeFromTool ~= nil
				and keyframesForPose.suggestedToolSourceRig ~= nil
		)

	if v then
		local toolBodyLayersInPriorityOrder = if tool then getToolBodyLayersInPriorityOrder(keyframesForPose) else {}
		if not tool and keyframesForPose.poseKeyframe then
			table.insert(toolBodyLayersInPriorityOrder, {
				keyframe = keyframesForPose.poseKeyframe,
				sourceRig = keyframesForPose.poseSourceRig,
			})
		end

		if keyframesForPose.moodKeyframe then
			table.insert(toolBodyLayersInPriorityOrder, {
				keyframe = keyframesForPose.moodKeyframe,
				sourceRig = keyframesForPose.moodSourceRig,
			})
		end

		result = applyKeyframesRetargeted(playerCharacterNeutralPose, humanoid, toolBodyLayersInPriorityOrder)
		if result and tool then
			attachToolToCharacter(playerCharacterNeutralPose, humanoid, tool)
		end
	end

	if humanoid.RigType == Enum.HumanoidRigType.R15 and not result then
		if tool then
			applyR15KeyframeWithTool(playerCharacterNeutralPose, humanoid, tool, keyframesForPose)
		else
			applyKeyframeInner(playerCharacterNeutralPose, keyframesForPose.poseKeyframe)
		end
	elseif humanoid.RigType ~= Enum.HumanoidRigType.R15 then
		EmoteUtility.AdjustArmOnR6ForTool(playerCharacterNeutralPose)
	end

	if humanoid.RigType == Enum.HumanoidRigType.R15 then
		if result then
			applyKeyframeControls(
				playerCharacterNeutralPose,
				keyframesForPose.moodKeyframe,
				keyframesForPose.moodSkippedControls
			)
		else
			applyKeyframeInner(
				playerCharacterNeutralPose,
				keyframesForPose.moodKeyframe,
				keyframesForPose.moodSkippedControls
			)
		end
	end

	clearJointBlacklist() -- inferred equivalent call
	if isOnRCC() then -- inferred equivalent call
		EmoteUtility.ForceAnimationToStep(playerCharacterNeutralPose)
	end
end

function EmoteUtility.SetPlayerCharacterPoseWithMoodFallback(
	instance,
	originalAnimationAssetId: number?,
	value: number?,
	flag: boolean?,
	flag2: boolean?
)
	local humanoid = instance:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end

	assert(humanoid, "humanoid should be non-nil.  Silence type checker.")

	local keyframesForPose = EmoteUtility.LoadKeyframesForPose(instance, originalAnimationAssetId, value, flag, flag2)
	EmoteUtility.ApplyKeyframesForPose(instance, keyframesForPose)

	if not defineFastFlag3 or not keyframesForPose then
		return nil
	end

	if
		humanoid.RigType == Enum.HumanoidRigType.R15
		and originalAnimationAssetId ~= nil
		and keyframesForPose.poseKeyframe == nil
	then
		return "Failed to download requested pose animation"
	end
	return nil
end

function EmoteUtility.ThumbnailZoomExtents(instance, degrees: number, x: number, p: number, p2: number)
	local modelCFrame = instance:GetModelCFrame()
	local lookVector = modelCFrame.LookVector

	local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")
	if humanoidRootPart then
		lookVector = humanoidRootPart.CFrame.LookVector
	end

	local cframe = CFrame.new(modelCFrame.Position + lookVector * 5, modelCFrame.Position)

	local position = modelCFrame.Position
	position += Vector3.new(x, -p, 0)

	local extentsSize = instance:GetExtentsSize()
	local cameraOffset = getCameraOffset(degrees, extentsSize) -- inferred equivalent call

	cameraOffset *= 1 / p2

	local difference = cframe - cframe.Position
	return difference + position + lookVector * cameraOffset
end

return EmoteUtility