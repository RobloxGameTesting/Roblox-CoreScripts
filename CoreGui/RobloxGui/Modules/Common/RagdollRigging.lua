local RunService = game:GetService("RunService")

local avatarJointUpgradeFeature = game:GetEngineFeature("AvatarJointUpgradeFeature")

local RagdollRigging = {}

local v = {
	UpperAngle = 45,
	TwistLowerAngle = -40,
	TwistUpperAngle = 40,
	FrictionTorque = 400,
	StrengthTorque = 400,
	ReferenceMass = 1.0249234437943,
}

local v2 = {
	UpperAngle = 20,
	TwistLowerAngle = -40,
	TwistUpperAngle = 20,
	FrictionTorque = 750,
	StrengthTorque = 5000,
	ReferenceMass = 2.861558675766,
}

local v3 = {
	UpperAngle = 10,
	TwistLowerAngle = -10,
	TwistUpperAngle = 10,
	StrengthTorque = 400,
	ReferenceMass = 0.43671694397926,
}

local v4 = {
	UpperAngle = 20,
	TwistLowerAngle = 5,
	TwistUpperAngle = 120,
	StrengthTorque = 1200,
	ReferenceMass = 0.70196455717087,
}

local v5 = {
	UpperAngle = 30,
	TwistLowerAngle = -10,
	TwistUpperAngle = 10,
	StrengthTorque = 400,
	ReferenceMass = 0.69132566452026,
}

local v6 = {
	UpperAngle = 5,
	TwistLowerAngle = -120,
	TwistUpperAngle = -5,
	StrengthTorque = 2000,
	ReferenceMass = 0.65389388799667,
}

local v7 = {
	UpperAngle = 110,
	TwistLowerAngle = -85,
	TwistUpperAngle = 85,
	FrictionTorque = 600,
	StrengthTorque = 4000,
	ReferenceMass = 0.90918225049973,
}

local v8 = {
	UpperAngle = 40,
	TwistLowerAngle = -5,
	TwistUpperAngle = 80,
	FrictionTorque = 600,
	StrengthTorque = 4000,
	ReferenceMass = 1.9175016880035,
}

local v9 = {
	UpperAngle = 30,
	TwistLowerAngle = -40,
	TwistUpperAngle = 40,
}

local v10 = {
	UpperAngle = 110,
	TwistLowerAngle = -85,
	TwistUpperAngle = 85,
}

local v11 = {
	UpperAngle = 40,
	TwistLowerAngle = -5,
	TwistUpperAngle = 80,
}

local vector3 = Vector3.new()

local list = {
	{
		"UpperTorso",
		"RightShoulderRagdollAttachment",
		CFrame.fromMatrix(vector3, Vector3.xAxis, Vector3.yAxis),
		"RightShoulderRigAttachment",
	},
	{
		"RightUpperArm",
		"RightShoulderRagdollAttachment",
		CFrame.fromMatrix(vector3, Vector3.new(0, -1, 0), Vector3.xAxis),
		"RightShoulderRigAttachment",
	},
	{
		"UpperTorso",
		"LeftShoulderRagdollAttachment",
		CFrame.fromMatrix(vector3, Vector3.new(-1, 0, 0), Vector3.yAxis),
		"LeftShoulderRigAttachment",
	},
	{
		"LeftUpperArm",
		"LeftShoulderRagdollAttachment",
		CFrame.fromMatrix(vector3, Vector3.new(0, -1, 0), Vector3.new(-1, 0, 0)),
		"LeftShoulderRigAttachment",
	},
}

local list2 = {
	{ "UpperTorso", "Head", "NeckRigAttachment", v },

	{ "LowerTorso", "UpperTorso", "WaistRigAttachment", v2 },

	{ "UpperTorso", "LeftUpperArm", "LeftShoulderRagdollAttachment", v7 },
	{ "LeftUpperArm", "LeftLowerArm", "LeftElbowRigAttachment", v4 },
	{ "LeftLowerArm", "LeftHand", "LeftWristRigAttachment", v5 },

	{ "UpperTorso", "RightUpperArm", "RightShoulderRagdollAttachment", v7 },
	{ "RightUpperArm", "RightLowerArm", "RightElbowRigAttachment", v4 },
	{ "RightLowerArm", "RightHand", "RightWristRigAttachment", v5 },

	{ "LowerTorso", "LeftUpperLeg", "LeftHipRigAttachment", v8 },
	{ "LeftUpperLeg", "LeftLowerLeg", "LeftKneeRigAttachment", v6 },
	{ "LeftLowerLeg", "LeftFoot", "LeftAnkleRigAttachment", v3 },

	{ "LowerTorso", "RightUpperLeg", "RightHipRigAttachment", v8 },
	{ "RightUpperLeg", "RightLowerLeg", "RightKneeRigAttachment", v6 },
	{ "RightLowerLeg", "RightFoot", "RightAnkleRigAttachment", v3 },
}

local list3 = {
	{ "LowerTorso", "LeftUpperArm" },
	{ "LeftUpperArm", "LeftHand" },

	{ "LowerTorso", "RightUpperArm" },
	{ "RightUpperArm", "RightHand" },

	{ "LeftUpperLeg", "RightUpperLeg" },

	{ "UpperTorso", "RightUpperLeg" },
	{ "RightUpperLeg", "RightFoot" },

	{ "UpperTorso", "LeftUpperLeg" },
	{ "LeftUpperLeg", "LeftFoot" },

	{ "UpperTorso", "LeftLowerLeg" },
	{ "UpperTorso", "RightLowerLeg" },
	{ "LowerTorso", "LeftLowerLeg" },
	{ "LowerTorso", "RightLowerLeg" },

	{ "UpperTorso", "LeftLowerArm" },
	{ "UpperTorso", "RightLowerArm" },

	{ "Head", "LeftUpperArm" },
	{ "Head", "RightUpperArm" },
}

local list4 = {
	{ "Waist", "UpperTorso" },

	{ "Neck", "Head" },

	{ "LeftShoulder", "LeftUpperArm" },
	{ "LeftElbow", "LeftLowerArm" },
	{ "LeftWrist", "LeftHand" },

	{ "RightShoulder", "RightUpperArm" },
	{ "RightElbow", "RightLowerArm" },
	{ "RightWrist", "RightHand" },

	{ "LeftHip", "LeftUpperLeg" },
	{ "LeftKnee", "LeftLowerLeg" },
	{ "LeftAnkle", "LeftFoot" },

	{ "RightHip", "RightUpperLeg" },
	{ "RightKnee", "RightLowerLeg" },
	{ "RightAnkle", "RightFoot" },
}

local list5 = {
	{ "Head", "NeckAttachment", CFrame.new(0, -0.5, 0) },

	{
		"Torso",
		"RightShoulderRagdollAttachment",
		CFrame.fromMatrix(Vector3.new(1, 0.5, 0), Vector3.xAxis, Vector3.yAxis),
	},
	{
		"Right Arm",
		"RightShoulderRagdollAttachment",
		CFrame.fromMatrix(Vector3.new(-0.5, 0.5, 0), Vector3.new(0, -1, 0), Vector3.xAxis),
	},

	{
		"Torso",
		"LeftShoulderRagdollAttachment",
		CFrame.fromMatrix(Vector3.new(-1, 0.5, 0), Vector3.new(-1, 0, 0), Vector3.yAxis),
	},
	{
		"Left Arm",
		"LeftShoulderRagdollAttachment",
		CFrame.fromMatrix(Vector3.new(0.5, 0.5, 0), Vector3.new(0, -1, 0), Vector3.new(-1, 0, 0)),
	},

	{ "Torso", "RightHipAttachment", CFrame.new(0.5, -1, 0) },
	{ "Right Leg", "RightHipAttachment", CFrame.new(0, 1, 0) },

	{ "Torso", "LeftHipAttachment", CFrame.new(-0.5, -1, 0) },
	{ "Left Leg", "LeftHipAttachment", CFrame.new(0, 1, 0) },
}

local list6 = {
	{ "Torso", "Head", "NeckAttachment", v9 },

	{ "Torso", "Left Leg", "LeftHipAttachment", v11 },
	{ "Torso", "Right Leg", "RightHipAttachment", v11 },

	{ "Torso", "Left Arm", "LeftShoulderRagdollAttachment", v10 },
	{ "Torso", "Right Arm", "RightShoulderRagdollAttachment", v10 },
}
local list7 = {
	{ "Left Leg", "Right Leg" },
	{ "Head", "Right Arm" },
	{ "Head", "Left Arm" },
}
local list8 = {
	{ "Neck", "Torso" },
	{ "Left Shoulder", "Torso" },
	{ "Right Shoulder", "Torso" },
	{ "Left Hip", "Torso" },
	{ "Right Hip", "Torso" },
}

local function indexParts(instance)
	local partsByName = {}
	for _, part in ipairs(instance:GetChildren()) do
		if part:IsA("BasePart") then
			local name = part.name

			if not partsByName[name] then
				partsByName[name] = part
			end
		end
	end
	return partsByName
end

local function createRigJoints(character, list, flag)
	if flag then
		local root = Instance.new("AnimationConstraint")
		root.Name = "Root"
		root.Attachment0 = character.HumanoidRootPart.RootRigAttachment
		root.Attachment1 = character.LowerTorso.RootRigAttachment
		root.IsKinematic = true
		character.LowerTorso.Root:Destroy()
		root.Parent = character.LowerTorso
	end

	for _, list9 in ipairs(list) do
		local key, key2, childName, v = unpack(list9)
		local instance = character[key]
		local instance2 = character[key2]
		if not instance or not instance2 then
			continue
		end
		local attachment = instance:FindFirstChild(childName)
		local attachment2 = instance2:FindFirstChild(childName)
		if not (attachment and attachment2 and attachment:IsA("Attachment") and attachment2:IsA("Attachment")) then
			continue
		end
		local ragdollBallSocket = instance2:FindFirstChild("RagdollBallSocket")
		if not ragdollBallSocket then
			ragdollBallSocket = Instance.new("BallSocketConstraint")
			ragdollBallSocket.Name = "RagdollBallSocket"
		end
		ragdollBallSocket.Attachment0 = attachment
		ragdollBallSocket.Attachment1 = attachment2
		ragdollBallSocket.LimitsEnabled = true
		ragdollBallSocket.UpperAngle = v.UpperAngle
		ragdollBallSocket.TwistLimitsEnabled = true
		ragdollBallSocket.TwistLowerAngle = v.TwistLowerAngle
		ragdollBallSocket.TwistUpperAngle = v.TwistUpperAngle

		local v12 = workspace.Gravity / 196.2
		if flag then
			v12 = math.max(v12, 0.2)
		end
		local referenceMass = v.ReferenceMass
		local v13 = referenceMass and instance2:GetMass() / referenceMass or 1
		local frictionTorque = v.FrictionTorque or 500
		ragdollBallSocket.MaxFrictionTorque = frictionTorque * v13 * v12
		if flag then
			ragdollBallSocket.MaxFrictionTorque /= 100
		end
		ragdollBallSocket.Parent = instance2

		if flag then
			local motor6D = instance2:FindFirstChildWhichIsA("Motor6D")
			assert(motor6D)

			local animationConstraint = Instance.new("AnimationConstraint")
			animationConstraint.Name = motor6D.Name
			animationConstraint.Attachment0 = motor6D.Part0:FindFirstChild(motor6D.Name .. "RigAttachment")
			animationConstraint.Attachment1 = motor6D.Part1:FindFirstChild(motor6D.Name .. "RigAttachment")
			animationConstraint.IsKinematic = true
			local strengthTorque = v.StrengthTorque or 500
			animationConstraint.MaxTorque = strengthTorque * v13 * v12
			animationConstraint.MaxForce = 0
			animationConstraint.Parent = motor6D.parent
			motor6D:Destroy()
		end
	end
end

local function createAdditionalAttachments(instances, list)
	for _, list9 in ipairs(list) do
		local key, name, cframe, childName = unpack(list9)
		local instance = instances[key]
		if instance then
			local attachment = instance:FindFirstChild(name)

			if not attachment or attachment:IsA("Attachment") then
				if childName then
					local attachment2 = instance:FindFirstChild(childName)
					if attachment2 and attachment2:IsA("Attachment") then
						cframe = attachment2.CFrame * cframe
					end
				end

				if attachment then
					attachment.CFrame = cframe
				else
					local attachment2 = Instance.new("Attachment")
					attachment2.Name = name
					attachment2.CFrame = cframe
					attachment2.Parent = instance
				end
			end
		end
	end
end

local function createNoCollides(result, list)
	local valuesByKey = {}

	for _, list9 in ipairs(list) do
		local key, key2 = unpack(list9)
		local key3, key4 = result[key], result[key2]
		if not key3 or not key4 then
			continue
		end
		local value = valuesByKey[key4]
		if not value then
			value = {}
			valuesByKey[key4] = value
		end
		value[key3] = true
	end

	local noCollisionConstraints = {}
	for instance, value in pairs(valuesByKey) do
		local noCollisionConstraints2 = {}
		for _, noCollisionConstraint in ipairs(instance:GetChildren()) do
			if
				noCollisionConstraint:IsA("NoCollisionConstraint")
				and noCollisionConstraint.Name == "RagdollNoCollision"
			then
				local part0 = noCollisionConstraint.Part0
				local part1 = noCollisionConstraint.Part1
				if part1 == instance and value[part0] then
					value[part0] = nil
				else
					table.insert(noCollisionConstraints2, noCollisionConstraint)
				end
			end
		end
		noCollisionConstraints[instance] = noCollisionConstraints2
	end

	for part1, value in pairs(valuesByKey) do
		local noCollisionConstraint = noCollisionConstraints[part1]
		for part0, _ in pairs(value) do
			local ragdollNoCollision = table.remove(noCollisionConstraint) or Instance.new("NoCollisionConstraint")

			ragdollNoCollision.Name = "RagdollNoCollision"
			ragdollNoCollision.Part0 = part0
			ragdollNoCollision.Part1 = part1
			ragdollNoCollision.Parent = part1
		end
	end
end

local function isAttachmetInPart(attachment, parent) -- 4 equivalent calls inferred from this helper
	return attachment and attachment.Parent == parent or false
end

local function checkValidAttachment(parent, instance, attachment0, attachment1): boolean -- 1 equivalent call inferred from this helper
	if isAttachmetInPart(attachment0, parent) and isAttachmetInPart(attachment1, instance) then -- inferred equivalent call
		return true
	elseif isAttachmetInPart(attachment0, instance) and isAttachmetInPart(attachment1, parent) then -- inferred equivalent call
		return true
	end

	return false
end

local function hasValidConstraint(parent, instance): boolean
	for _, ballSocketConstraint in ipairs(instance:GetChildren()) do
		if
			ballSocketConstraint:IsA("BallSocketConstraint")
			and checkValidAttachment( -- inferred equivalent call
				parent,
				instance,
				ballSocketConstraint.Attachment0,
				ballSocketConstraint.Attachment1
			)
		then
			return true
		end
	end

	return false
end

local function hasRagdollJoint(instance): boolean
	if avatarJointUpgradeFeature and not instance:IsA("Motor6D") and not instance:IsA("AnimationConstraint") then
		return false
	end
	local v
	local v12
	if instance:IsA("Motor6D") then
		v = instance.Part0
		v12 = instance.Part1
	elseif avatarJointUpgradeFeature and instance:IsA("AnimationConstraint") then
		local attachment0 = instance.Attachment0
		local attachment1 = instance.Attachment1
		v = attachment0 and attachment0.Parent
		v12 = attachment1 and attachment1.Parent
	end

	if not v or not v12 then
		return false
	end

	if hasValidConstraint(v, v12) then
		return true
	end

	if hasValidConstraint(v12, v) then
		return true
	end

	return false
end

local function disableMotorSet(model, list)
	local motor6Ds = {}

	for _, item in ipairs(list) do
		local child = model:FindFirstChild(item[2])
		if child then
			local motor6D = child:FindFirstChild(item[1])
			if motor6D and (avatarJointUpgradeFeature or motor6D:IsA("Motor6D")) and hasRagdollJoint(motor6D) then
				table.insert(motor6Ds, motor6D)
				motor6D.Enabled = false
			end
		end
	end
	return motor6Ds
end

function RagdollRigging.createRagdollJoints(instance, humanoidRigType, p)
	local partsByName = indexParts(instance)
	if humanoidRigType == Enum.HumanoidRigType.R6 then
		createAdditionalAttachments(partsByName, list5)
		createRigJoints(partsByName, list6, false)
		createNoCollides(partsByName, list7)
	elseif humanoidRigType == Enum.HumanoidRigType.R15 then
		createAdditionalAttachments(partsByName, list)
		createRigJoints(partsByName, list2, p)
		createNoCollides(partsByName, list3)
	else
		error("unknown rig type", 2)
	end
end

function RagdollRigging.disableMotors(model, humanoidRigType)
	local result
	if humanoidRigType == Enum.HumanoidRigType.R6 then
		result = disableMotorSet(model, list8)
	elseif humanoidRigType == Enum.HumanoidRigType.R15 then
		result = disableMotorSet(model, list4)
	else
		error("unknown rig type", 2)
	end

	local primaryPart = model.PrimaryPart or model:FindFirstChild("HumanoidRootPart")
	if primaryPart and primaryPart:IsA("BasePart") then
		primaryPart.CanCollide = false
	end

	local head = model:FindFirstChild("Head")
	if head and head:IsA("BasePart") then
		head.CanCollide = true
	end

	return result
end

function RagdollRigging.disableParticleEmittersAndFadeOut(instance, duration)
	if RunService:IsServer() then
		error("disableParticleEmittersAndFadeOut should not be called on the server.", 2)
	end

	local descendants = instance:GetDescendants()
	local transparencies = {}
	for _, descendant in pairs(descendants) do
		if descendant:IsA("BasePart") or descendant:IsA("Decal") then
			transparencies[descendant] = descendant.Transparency
		elseif descendant:IsA("ParticleEmitter") then
			descendant.Enabled = false
		end
	end
	local elapsed = 0
	while elapsed < duration do
		local dt = RunService.Heartbeat:Wait()
		elapsed += dt
		local progress = math.min(elapsed / duration, 1)
		for k, transparency in pairs(transparencies) do
			k.Transparency = (1 - progress) * transparency + progress
		end
	end
end

function RagdollRigging.easeNongraphicJointFriction(instance, p)
	local descendants = instance:GetDescendants()

	local dict = {}
	for _, ballSocketConstraint in pairs(descendants) do
		if ballSocketConstraint:IsA("BallSocketConstraint") and ballSocketConstraint.Name == "RagdollBallSocket" then
			ballSocketConstraint.MaxFrictionTorque *= 100
			local maxFrictionTorque = ballSocketConstraint.MaxFrictionTorque

			local name = ballSocketConstraint.Parent.Name
			local v = if name == "UpperTorso" or name == "Head" then 0.5 else 0.05
			dict[ballSocketConstraint] = { ballSocketConstraint, maxFrictionTorque, maxFrictionTorque * v }
		end
	end
	local sum = 0
	while sum < p do
		local _, v = RunService.Stepped:Wait()
		sum += v
		local clamped = math.min(sum / p, 1)
		for _, list in pairs(dict) do
			local v12, v13, v14 = unpack(list)
			v12.MaxFrictionTorque = (1 - clamped) * v13 + clamped * v14
		end
	end
end

function RagdollRigging.easeJointFriction_OLD(instance, p)
	local descendants = instance:GetDescendants()

	local dict = {}
	for _, ballSocketConstraint in pairs(descendants) do
		if ballSocketConstraint:IsA("BallSocketConstraint") and ballSocketConstraint.Name == "RagdollBallSocket" then
			local maxFrictionTorque = ballSocketConstraint.MaxFrictionTorque

			local name = ballSocketConstraint.Parent.Name
			local v = if name == "UpperTorso" or name == "Head" then 0.5 else 0.05
			dict[ballSocketConstraint] = { ballSocketConstraint, maxFrictionTorque, maxFrictionTorque * v }
		end
	end
	local sum = 0
	while sum < p do
		local _, v = RunService.Stepped:Wait()
		sum += v
		local clamped = math.min(sum / p, 1)
		for _, list in pairs(dict) do
			local v12, v13, v14 = unpack(list)
			v12.MaxFrictionTorque = (1 - clamped) * v13 + clamped * v14
		end
	end
end

return RagdollRigging