local EditProfileBackground = script:FindFirstAncestor("EditProfileBackground")
local parent = EditProfileBackground.Parent
local Promise = require(parent.Promise)

local Players = game:GetService("Players")

local color = Color3.fromRGB(163, 162, 165)

local currentPromise

local function greyOut(humanoidModelFromDescriptionAsync)
	for _, descendant in humanoidModelFromDescriptionAsync:GetDescendants() do
		if descendant:IsA("Decal") or descendant:IsA("SurfaceAppearance") then
			descendant:Destroy()
		elseif descendant:IsA("CharacterMesh") then
			descendant.BaseTextureId = 0
			descendant.OverlayTextureId = 0
		elseif descendant:IsA("SpecialMesh") then
			descendant.TextureId = ""
		elseif descendant:IsA("BasePart") then
			descendant.Material = Enum.Material.SmoothPlastic
			descendant.Color = color

			if descendant:IsA("MeshPart") then
				pcall(function()
					descendant.TextureID = ""
				end)
			end
		end
	end
	humanoidModelFromDescriptionAsync.Name = "StandIn"
end

local function buildModel(humanoidDescription, r15) -- 1 equivalent call inferred from this helper
	local humanoidModelFromDescriptionAsync = Players:CreateHumanoidModelFromDescriptionAsync(humanoidDescription, r15)
	humanoidDescription:Destroy()
	greyOut(humanoidModelFromDescriptionAsync)
	return humanoidModelFromDescriptionAsync
end

local function buildStandIn()
	return buildModel(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15) -- inferred equivalent call
end

local function applyBodyPart(humanoidDescription, id: number, id2: number): boolean
	if id == Enum.AvatarAssetType.Head.Value or id == Enum.AvatarAssetType.DynamicHead.Value then
		humanoidDescription.Head = id2
	elseif id == Enum.AvatarAssetType.Torso.Value then
		humanoidDescription.Torso = id2
	elseif id == Enum.AvatarAssetType.LeftArm.Value then
		humanoidDescription.LeftArm = id2
	elseif id == Enum.AvatarAssetType.RightArm.Value then
		humanoidDescription.RightArm = id2
	elseif id == Enum.AvatarAssetType.LeftLeg.Value then
		humanoidDescription.LeftLeg = id2
	elseif id == Enum.AvatarAssetType.RightLeg.Value then
		humanoidDescription.RightLeg = id2
	else
		return false
	end
	return true
end

local function pickScale(scale: number, p: number?): (number?, boolean) -- 6 equivalent calls inferred from this helper
	if p == nil or math.abs(scale - p) < 0.001 then
		return scale, false
	end
	return p, true
end

local function describeBodyShape(data)
	local humanoidRigType = if data.playerAvatarType == "R6" then Enum.HumanoidRigType.R6 else Enum.HumanoidRigType.R15
	local humanoidDescription = Instance.new("HumanoidDescription")
	local isHumanoidRigTypeR6 = humanoidRigType == Enum.HumanoidRigType.R6

	if data.assets then
		for _, asset in data.assets do
			if applyBodyPart(humanoidDescription, asset.assetType.id, asset.id) then
				isHumanoidRigTypeR6 = true
			end
		end
	end

	local scales = data.scales or {}
	local list = table.create(6, false)
	humanoidDescription.HeightScale, list[1] = pickScale(humanoidDescription.HeightScale, scales.height) -- inferred equivalent call
	humanoidDescription.WidthScale, list[2] = pickScale(humanoidDescription.WidthScale, scales.width) -- inferred equivalent call
	humanoidDescription.HeadScale, list[3] = pickScale(humanoidDescription.HeadScale, scales.head) -- inferred equivalent call
	humanoidDescription.DepthScale, list[4] = pickScale(humanoidDescription.DepthScale, scales.depth) -- inferred equivalent call
	humanoidDescription.ProportionScale, list[5] = pickScale(humanoidDescription.ProportionScale, scales.proportion) -- inferred equivalent call
	humanoidDescription.BodyTypeScale, list[6] = pickScale(humanoidDescription.BodyTypeScale, scales.bodyType) -- inferred equivalent call
	if table.find(list, true) then
		isHumanoidRigTypeR6 = true
	end

	if not isHumanoidRigTypeR6 then
		humanoidDescription:Destroy()
		return nil, humanoidRigType
	end
	return humanoidDescription, humanoidRigType
end

local StandInAvatar = {}

local function getOrCreateTemplate()
	if currentPromise then
		return currentPromise
	end

	local promise = Promise.new(function(resolve, reject)
		local success, result = pcall(buildStandIn)
		if success and result then
			resolve(result)
		else
			reject("StandInCreationFailed")
		end
	end)
	currentPromise = promise
	promise:catch(function()
		if currentPromise == promise then
			currentPromise = nil
		end
	end)
	return promise
end

function StandInAvatar.prefetch()
	getOrCreateTemplate()
end

function StandInAvatar.get()
	return getOrCreateTemplate():andThen(function(instance)
		return instance:Clone()
	end)
end

function StandInAvatar.fromAppearance(data)
	return Promise.new(function(resolve, reject)
		local humanoidDescription, humanoidRigType = describeBodyShape(data)
		if humanoidDescription == nil then
			resolve(nil)
			return
		end
		local success, result = pcall(buildModel, humanoidDescription, humanoidRigType)
		if success and result then
			resolve(result)
		else
			reject("BodyShapeCreationFailed")
		end
	end)
end

function StandInAvatar._resetForTesting()
	currentPromise = nil
end

return StandInAvatar