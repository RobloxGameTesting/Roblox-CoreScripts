local MannequinUtility = {}

local InsertService = game:GetService("InsertService")

local nameSet = {
	R6 = true,
	R15 = true,
	R15ArtistIntent = true,
}

MannequinUtility.CharacterPartNames = {
	R6 = {
		HumanoidRootPart = true,

		Head = true,
		Torso = true,

		["Left Arm"] = true,
		["Left Leg"] = true,
		["Right Arm"] = true,
		["Right Leg"] = true,
		CharacterMesh = true,
	},

	R15 = {
		HumanoidRootPart = true,
		Head = true,
		UpperTorso = true,
		LowerTorso = true,
		LeftUpperLeg = true,
		LeftLowerLeg = true,
		LeftFoot = true,
		RightUpperLeg = true,
		RightLowerLeg = true,
		RightFoot = true,
		LeftUpperArm = true,
		LeftLowerArm = true,
		LeftHand = true,
		RightUpperArm = true,
		RightLowerArm = true,
		RightHand = true,
	},
}

MannequinUtility.R15PartNameToEnum = {
	Head = Enum.BodyPartR15.Head,
	UpperTorso = Enum.BodyPartR15.UpperTorso,
	LowerTorso = Enum.BodyPartR15.LowerTorso,

	LeftUpperLeg = Enum.BodyPartR15.LeftUpperLeg,
	LeftLowerLeg = Enum.BodyPartR15.LeftLowerLeg,
	LeftFoot = Enum.BodyPartR15.LeftFoot,

	RightUpperLeg = Enum.BodyPartR15.RightUpperLeg,
	RightLowerLeg = Enum.BodyPartR15.RightLowerLeg,
	RightFoot = Enum.BodyPartR15.RightFoot,

	LeftUpperArm = Enum.BodyPartR15.LeftUpperArm,
	LeftLowerArm = Enum.BodyPartR15.LeftLowerArm,
	LeftHand = Enum.BodyPartR15.LeftHand,

	RightUpperArm = Enum.BodyPartR15.RightUpperArm,
	RightLowerArm = Enum.BodyPartR15.RightLowerArm,
	RightHand = Enum.BodyPartR15.RightHand,
}

MannequinUtility.CharacterPartNames.All = {}

for k, _ in pairs(MannequinUtility.CharacterPartNames.R6) do
	MannequinUtility.CharacterPartNames.All[k] = true
end

for k, _ in pairs(MannequinUtility.CharacterPartNames.R15) do
	MannequinUtility.CharacterPartNames.All[k] = true
end

local function loadMannequin(p, flag: boolean?) -- 5 equivalent calls inferred from this helper
	if flag == nil then
		flag = true
	end

	local localAsset = InsertService:LoadLocalAsset(p)
	local humanoid = localAsset:FindFirstChild("Humanoid")
	assert(humanoid, "Assert Humanoid is not nil to silence type checker")
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None

	if flag then
		localAsset.Parent = workspace
	end

	return localAsset
end

function MannequinUtility.LoadR15Mannequin(flag: boolean?)
	return loadMannequin("rbxasset://models/Thumbnails/Mannequins/R15.rbxm", flag) -- inferred equivalent call
end

function MannequinUtility.LoadR6Mannequin(flag: boolean?)
	return loadMannequin("rbxasset://models/Thumbnails/Mannequins/R6.rbxm", flag) -- inferred equivalent call
end

function MannequinUtility.LoadRthroMannequin(flag: boolean?)
	return loadMannequin("rbxasset://models/Thumbnails/Mannequins/Rthro.rbxm", flag) -- inferred equivalent call
end

function MannequinUtility.LoadR15PlusMannequin(flag: boolean?)
	if game:GetEngineFeature("R15PlusMannequinContent") then
		return loadMannequin("rbxasset://models/Thumbnails/Mannequins/R15-plus.rbxm", flag) -- inferred equivalent call
	end

	return loadMannequin("rbxasset://models/Thumbnails/Mannequins/R15.rbxm", flag) -- inferred equivalent call
end

function MannequinUtility.LoadMannequinForScaleType(value, flag: boolean?)
	if value == "Classic" then
		return MannequinUtility.LoadR15Mannequin(flag)
	end
	return MannequinUtility.LoadRthroMannequin(flag)
end

function MannequinUtility.AssertObjectsFormat(folders)
	local flag = false
	for _, folder in folders do
		assert(folder:IsA("Folder"), "object should always be a Folder")
		if nameSet[folder.Name] then
			flag = true
			for _, child in folder:GetChildren() do
				assert(
					MannequinUtility.CharacterPartNames.All[child.Name],
					string.format("Name of %s of Folder %s does not exist in CharacterParts", child.Name, folder.Name)
				)
			end
		end
	end

	assert(flag, "objects does not have at least one of R15ArtistIntent, R15, and R6 folders")
end

function MannequinUtility.CreateBodyPartMannequin(instances, flag: boolean?)
	local flag2 = false
	local found = false
	local value = "Classic"

	MannequinUtility.AssertObjectsFormat(instances)
	for _, instance in instances do
		if instance.Name == "R15" or instance.Name == "R15ArtistIntent" then
			flag2 = true

			local avatarPartScaleType = instance:FindFirstChild("AvatarPartScaleType", true)
			if not avatarPartScaleType then
				break
			end
			value = avatarPartScaleType.Value
			break
		end
	end

	for _, instance in instances do
		if instance.Name == "R15ArtistIntent" then
			found = true
			break
		end
	end

	local instance
	if flag2 then
		instance = MannequinUtility.LoadMannequinForScaleType(value, flag)
	else
		instance = MannequinUtility.LoadR6Mannequin(flag)
	end

	local humanoid = instance:FindFirstChildOfClass("Humanoid")

	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	local bodyTypeScale = humanoid:FindFirstChild("BodyTypeScale")

	if bodyTypeScale == nil then
		bodyTypeScale = Instance.new("NumberValue")
		bodyTypeScale.Name = "BodyTypeScale"
		bodyTypeScale.Value = 0
		bodyTypeScale.Parent = humanoid
	end

	local bodyProportionScale = humanoid:FindFirstChild("BodyProportionScale")
	if bodyProportionScale == nil then
		bodyProportionScale = Instance.new("NumberValue")
		bodyProportionScale.Name = "BodyProportionScale"
		bodyProportionScale.Value = 0
		bodyProportionScale.Parent = humanoid
	end

	if value == "ProportionsNormal" then
		bodyTypeScale.Value = 1
		bodyProportionScale.Value = 0
	elseif value == "ProportionsSlender" then
		bodyTypeScale.Value = 1
		bodyProportionScale.Value = 1
	end

	return flag2, found, instance
end

function MannequinUtility.SetupBodyPartMannequin(flag: boolean, flag2: boolean, parent, items, p: string?)
	MannequinUtility.AssertObjectsFormat(items)
	local flag3 = false

	if p then
		local objects = game:GetObjects(p)
		objects[1].Parent = parent
	end

	local function addFolderChildren(instance, list, list2)
		for _, part in pairs(instance:GetChildren()) do
			assert(part:IsA("BasePart"), "Only BaseParts should be in Folders")

			if string.find(part.Name, "Right") then
				flag3 = true
			end
			local humanoid = parent:FindFirstChild("Humanoid")
			humanoid:ReplaceBodyPartR15(MannequinUtility.R15PartNameToEnum[part.Name], part)
			table.insert(list, part.Name)
			table.insert(list2, part)
		end
	end

	local name = "R15"
	if flag and flag2 then
		name = "R15ArtistIntent"
	end

	local list = {}
	local list2 = {}

	for _, item in pairs(items) do
		if flag and item.Name == name or not flag and item.Name == "R6" then
			addFolderChildren(item, list2, list)
		elseif not string.find(item.Name, "R15") then
			item.Parent = parent
		end
	end

	if flag then
		local humanoidRootPart = parent:FindFirstChild("HumanoidRootPart")
		parent.PrimaryPart = humanoidRootPart
		humanoidRootPart.CFrame = CFrame.new(Vector3.new(0, 5, 0)) * CFrame.Angles(0, math.pi, 0)
		humanoidRootPart.Anchored = true
		local humanoid = parent:FindFirstChildOfClass("Humanoid")
		humanoid:BuildRigFromAttachments()
	end
	return flag3, list2
end

function MannequinUtility.CreateHeadModel(instance)
	local model = Instance.new("Model")

	instance.Name = "Head"
	instance.Parent = model

	local humanoid = Instance.new("Humanoid")
	humanoid.RigType = Enum.HumanoidRigType.R15
	humanoid.Parent = model

	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None

	return model
end

return MannequinUtility