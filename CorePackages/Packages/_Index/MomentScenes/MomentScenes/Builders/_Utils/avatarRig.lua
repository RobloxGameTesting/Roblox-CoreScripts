local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local loadAsset = require(script.Parent.loadAsset)

local cframe = CFrame.new(0, -1, 0) * CFrame.Angles(math.rad(-90), 0, 0)

local function staged(p, parent, callback)
	local parent2 = p.Parent
	local momentScenesStaging = Instance.new("Folder")
	momentScenesStaging.Name = "MomentScenesStaging"
	momentScenesStaging.Parent = parent
	p.Parent = momentScenesStaging

	local success, result = pcall(function()
		callback()
		return nil
	end)
	p.Parent = parent2
	momentScenesStaging:Destroy()
	if not success then
		error(result)
	end
end

local function solveJoints(instance) -- 1 equivalent call inferred from this helper
	staged(instance, Workspace, function()
		for _, part in instance:GetDescendants() do
			if part:IsA("BasePart") then
				local _cframe = part.CFrame
			end
		end
	end)
end

local function createAvatar(a, b)
	local success, result = pcall(function()
		return Players:CreateHumanoidModelFromDescriptionAsync(a, b)
	end)
	if not success or result == nil then
		error(`avatarRig.createAvatar: CreateHumanoidModelFromDescriptionAsync failed: {result}`)
	end
	local humanoidRootPart = result:FindFirstChild("HumanoidRootPart")
	if humanoidRootPart ~= nil and humanoidRootPart:IsA("BasePart") then
		humanoidRootPart.Anchored = true
		result.PrimaryPart = humanoidRootPart
	end
	solveJoints(result) -- inferred equivalent call

	return result
end

local function emoteAnimationId(p: number)
	local text = `rbxassetid://{p}`
	local success, result = pcall(loadAsset.loadAsset, p)
	if not success or result == nil or typeof(result) ~= "Instance" then
		return text
	end
	local animation = result:FindFirstChildWhichIsA("Animation")
	local v = if animation ~= nil and animation.AnimationId ~= "" then animation.AnimationId else text
	result:Destroy()
	return v
end

local function playAnimation(parent, name: string, animationId: string)
	local humanoid = parent:FindFirstChildOfClass("Humanoid")
	if humanoid == nil then
		return nil
	end
	local animator = humanoid:FindFirstChildOfClass("Animator")
	local animator2

	if animator ~= nil then
		animator2 = animator
	else
		animator2 = Instance.new("Animator")
		animator2.Parent = humanoid
	end
	local animation = Instance.new("Animation")
	animation.Name = name
	animation.AnimationId = animationId
	animation.Parent = parent

	local v

	staged(parent, ReplicatedStorage, function()
		local success, result = pcall(function()
			return animator2:LoadAnimation(animation)
		end)
		if not success or result == nil then
			return
		end
		result.Looped = true
		result:Play(0)
		local startTime = os.clock()
		while result.Length == 0 do
			if RunService:IsRunning() then
				task.wait()
			else
				wait(0)
			end
			if os.clock() - startTime > 2 then
				break
			end
		end
		result:AdjustSpeed(0)
		v = result
	end)
	return v
end

local function playEmote(instance, transitionTime: number)
	if instance:FindFirstChildOfClass("Humanoid") == nil then
		return nil
	end
	return playAnimation(instance, "Live3DEmote", emoteAnimationId(transitionTime))
end

local function equippedAnimationId(humanoidRigType): number -- 1 equivalent call inferred from this helper
	if humanoidRigType == Enum.HumanoidRigType.R6 then
		return 182393478
	end
	return 507768375
end

local function applyGearGrip(instance, tool, part1, humanoidRigType)
	local childName = humanoidRigType == Enum.HumanoidRigType.R6 and "Right Arm" or "RightHand"
	local part = instance:FindFirstChild(childName)
	if part == nil or not part:IsA("BasePart") then
		return
	end
	local jointInstance = part:FindFirstChild("RightGrip")
	if jointInstance == nil then
		local rightGripAttachment = part:FindFirstChild("RightGripAttachment")
		if rightGripAttachment == nil or not rightGripAttachment:IsA("Attachment") then
			return
		end
		local rightGrip = Instance.new("Weld")
		rightGrip.Name = "RightGrip"
		rightGrip.Part0 = part
		rightGrip.C0 = if humanoidRigType == Enum.HumanoidRigType.R6 then cframe else rightGripAttachment.CFrame
		rightGrip.Parent = part
		jointInstance = rightGrip
	end
	if jointInstance ~= nil and jointInstance:IsA("JointInstance") then
		if humanoidRigType == Enum.HumanoidRigType.R6 then
			jointInstance.C0 = cframe
		end
		jointInstance.Part1 = part1
		jointInstance.C1 = tool.Grip
	end
end

local function equipGear(parent, p: number, humanoidRigType)
	local success, result = pcall(loadAsset.loadAsset, p)
	if not success then
		warn(`avatarRig.equipGear: Gear {p} failed to load ({result})`)
		return nil
	end
	if typeof(result) ~= "Instance" then
		warn(`avatarRig.equipGear: Gear {p} loaded a {typeof(result)}, expected an Instance`)
		return nil
	end

	local tool = result:FindFirstChildWhichIsA("Tool", true)
	if tool == nil then
		result:Destroy()
		return nil
	end
	local handle = tool:FindFirstChild("Handle")
	if handle == nil or not handle:IsA("BasePart") then
		result:Destroy()
		return nil
	end
	for _, luaSourceContainer in tool:GetDescendants() do
		if luaSourceContainer:IsA("LuaSourceContainer") then
			luaSourceContainer:Destroy()
		end
	end
	tool.Parent = parent
	applyGearGrip(parent, tool, handle, humanoidRigType)
	result:Destroy()
	local equippedAnimationId2 = equippedAnimationId(humanoidRigType) -- inferred equivalent call
	return playAnimation(parent, "Live3DGearEquipped", `rbxassetid://{equippedAnimationId2}`)
end

return {
	createAvatar = createAvatar,
	solveJoints = solveJoints,
	playEmote = playEmote,
	emoteAnimationId = emoteAnimationId,
	equipGear = equipGear,
	equippedAnimationId = equippedAnimationId,
}