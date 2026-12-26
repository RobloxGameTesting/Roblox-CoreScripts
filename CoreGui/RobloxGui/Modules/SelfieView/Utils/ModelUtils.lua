local CollectionService = game:GetService("CollectionService")

local byClassName = {
	Accessory = "Accessory",
	CharacterMesh = "CharacterMesh",
	Decal = "Decal",
	MeshPart = "MeshPart",
	Pants = "Pants",
	Part = "Part",
	Shirt = "Shirt",
	ShirtGraphic = "ShirtGraphic",
	SpecialMesh = "SpecialMesh",
	SurfaceAppearance = "SurfaceAppearance",
}

local function getFaceControls(instance) -- 2 equivalent calls inferred from this helper
	if instance == nil then
		return
	end
	return (instance:FindFirstChildWhichIsA("FaceControls", true))
end

local function getNeck(instance, p)
	if instance == nil or p == nil then
		return nil
	end

	local descendants = instance:GetDescendants()
	for _, motor6D in descendants do
		if motor6D:IsA("Motor6D") and (motor6D.Part1 == p or motor6D.Name == "Neck") then
			return motor6D
		end
	end

	for _, animationConstraint in descendants do
		if
			animationConstraint:IsA("AnimationConstraint")
			and animationConstraint.Parent == p
			and (
				animationConstraint.Attachment0 ~= nil and animationConstraint.Attachment0.Name == "NeckRigAttachment"
				or animationConstraint.Name == "Neck"
			)
		then
			return animationConstraint
		end
	end

	return nil
end

local function findObjectOfNameAndTypeName(name: string, className: string, instance)
	if instance == nil then
		return nil
	end
	local descendants = instance:GetDescendants()
	for _, descendant in descendants do
		if descendant:IsA(className) and descendant.Name == name then
			return descendant
		end
	end
	return nil
end

local function getHead(instance)
	if not instance then
		return nil
	end

	local v
	local faceControls = getFaceControls(instance) -- inferred equivalent call
	if
		faceControls ~= nil
		and faceControls.Parent
		and (faceControls.Parent.ClassName == "MeshPart" or faceControls.Parent.ClassName == "Part")
	then
		v = faceControls.Parent
	end

	if not v then
		v = findObjectOfNameAndTypeName("Head", "MeshPart", instance)
	end

	if not v then
		v = findObjectOfNameAndTypeName("Head", "Part", instance)
	end

	return v
end

local function getAnimator(instance, timeout: number)
	local animator

	local humanoid

	if timeout > 0 then
		local humanoid2 = instance:WaitForChild("Humanoid", timeout)
		if humanoid2 then
			if humanoid2:IsA("Humanoid") then
				humanoid = humanoid2
			else
				humanoid = instance:FindFirstChildWhichIsA("Humanoid")
			end
		else
			humanoid = instance:FindFirstChildWhichIsA("Humanoid")
		end
	else
		humanoid = instance:FindFirstChildWhichIsA("Humanoid")
	end

	if humanoid ~= nil then
		if timeout > 0 then
			animator = humanoid:WaitForChild("Animator", timeout)
		else
			animator = humanoid:FindFirstChild("Animator")
		end
	end

	if animator == nil then
		animator = instance:FindFirstChildWhichIsA("Animator", true)
	end

	return animator
end

local list = {
	"Head",
	"UpperTorso",
	"LowerTorso",
	"Torso",
	"LeftFoot",
	"LeftLowerLeg",
	"LeftUpperLeg",
	"RightFoot",
	"RightLowerLeg",
	"RightUpperLeg",
	"LeftHand",
	"LeftLowerArm",
	"LeftUpperArm",
	"RightHand",
	"RightLowerArm",
	"RightUpperArm",
}

local function updateTransparency(instance, list2)
	for _, descendant in ipairs(instance:GetDescendants()) do
		if descendant:IsA("Decal") then
			descendant.Transparency = 0
		elseif descendant:IsA("MeshPart") then
			if descendant.Parent and descendant.Parent:IsA("Accessory") or table.find(list, descendant.Name) then
				if table.find(list2, descendant.MeshId) then
					descendant.Transparency = list2[descendant.MeshId]
				else
					list2[descendant.MeshId] = descendant.Transparency
				end
			end
		elseif descendant:IsA("Part") then
			if descendant.Parent and descendant.Parent:IsA("Accessory") or table.find(list, descendant.Name) then
				descendant.Transparency = 0
			end
			if CollectionService:HasTag(descendant, "__RBX__LOCKED_TRANSPARENT") then
				descendant.Transparency = 1
			end
		end
	end
end

local function shouldMarkCloneDirtyForDescendant(instance): boolean
	if instance:IsA("MeshPart") or instance:IsA("Part") or instance:IsA("Decal") then
		if instance.Transparency < 1 then
			return true
		end
	elseif byClassName[instance.ClassName] then
		return true
	end
	return false
end
local function resetPartOrientation(instance)
	for _, motor6D in ipairs(instance:GetDescendants()) do
		if motor6D:IsA("Motor6D") then
			motor6D.C0 = CFrame.new(motor6D.C0.Position)
			motor6D.C1 = CFrame.new(motor6D.C1.Position)
		end
	end
end

local function removeChild(parent, childName: string) -- 2 equivalent calls inferred from this helper
	local child = parent:FindFirstChild(childName)
	if child then
		child:Destroy()
	end
end
local function removeScripts(instance)
	removeChild(instance, "Animate") -- inferred equivalent call
	removeChild(instance, "Health") -- inferred equivalent call

	for _, baseScript in pairs(instance:GetDescendants()) do
		if baseScript:IsA("BaseScript") then
			baseScript:Destroy()
		end
	end
end

local function removeTags(instance)
	local tags = CollectionService:GetTags(instance)
	for _, tag in ipairs(tags) do
		if tag ~= "NoFace" then
			CollectionService:RemoveTag(instance, tag)
		end
	end

	for _, instance2 in ipairs(instance:GetDescendants()) do
		local collectionServiceTags = CollectionService:GetTags(instance2)
		for _, tag in ipairs(collectionServiceTags) do
			if tag ~= "NoFace" then
				CollectionService:RemoveTag(instance2, tag)
			end
		end
	end

	local _tags = CollectionService:GetTags(instance)
end

local byClassName2 = {
	Accessory = "Accessory",
	Animator = "Animator",
	Attachment = "Attachment",
	AnimationConstraint = "AnimationConstraint",
	BallSocketConstraint = "BallSocketConstraint",
	BodyColors = "BodyColors",
	Bone = "Bone",
	CharacterMesh = "CharacterMesh",
	Decal = "Decal",
	DigitsRigDescription = "DigitsRigDescription",
	FaceControls = "FaceControls",
	Humanoid = "Humanoid",
	HumanoidDescription = "HumanoidDescription",
	HumanoidRigDescription = "HumanoidRigDescription",
	MeshPart = "MeshPart",
	Motor6D = "Motor6D",
	NumberValue = "NumberValue",
	Pants = "Pants",
	Part = "Part",
	Shirt = "Shirt",
	ShirtGraphic = "ShirtGraphic",
	SpecialMesh = "SpecialMesh",
	StringValue = "StringValue",
	SurfaceAppearance = "SurfaceAppearance",
	Vector3Value = "Vector3Value",
	WrapTarget = "WrapTarget",
	Weld = "Weld",
	WrapLayer = "WrapLayer",
	WeldConstraint = "WeldConstraint",
	AccessoryWeld = "AccessoryWeld",

	PackageLink = "PackageLink",
	Folder = "Folder",

	RigidConstraint = "RigidConstraint",
	WrapTextureTransfer = "WrapTextureTransfer",
}
local function disableScripts(Script)
	for _, Script2 in Script:GetChildren() do
		if Script2:IsA("Script") then
			Script2.Disabled = true
			Script2.Parent = nil
		end

		disableScripts(Script2)
	end
end
local function removeUI(child)
	for _, child2 in child:GetChildren() do
		if
			child2:IsA("GuiObject")
			or child2:IsA("ScreenGui")
			or child2:IsA("BillboardGui")
			or child2:IsA("AdGui")
			or child2:IsA("SurfaceGui")
		then
			child2.Parent = nil
		end

		removeUI(child2)
	end
end
local function removeInstancesStrict(instance)
	for _, child in instance:GetChildren() do
		if not byClassName2[child.ClassName] then
			child.Parent = nil
		end

		removeInstancesStrict(child)
	end
end
local function sanitizeCharacter(instance)
	if not instance then
		return
	end

	removeInstancesStrict(instance)
end

local function isValidAvatar(instance): boolean
	local animator = getAnimator(instance, 10)
	if not animator then
		return false
	end

	local head = getHead(instance)
	if not head then
		return false
	end

	return true
end

local function hasDynamicHead(instance): boolean
	return getFaceControls(instance) ~= nil -- inferred equivalent call
end

return {
	getFaceControls = getFaceControls,
	getNeck = getNeck,
	getHead = getHead,
	getAnimator = getAnimator,
	updateTransparency = updateTransparency,
	shouldMarkCloneDirtyForDescendant = shouldMarkCloneDirtyForDescendant,
	resetPartOrientation = resetPartOrientation,
	removeScripts = removeScripts,
	removeTags = removeTags,
	sanitizeCharacter = sanitizeCharacter,
	isValidAvatar = isValidAvatar,
	hasDynamicHead = hasDynamicHead,
}