local AssetService = game:GetService("AssetService")
local CorePackages = game:GetService("CorePackages")
local Players = game:GetService("Players")

local Thumbnailing = require(CorePackages.Packages.Thumbnailing)
local FFlagSharedMakeupThumbnailCamera = Thumbnailing.FFlagSharedMakeupThumbnailCamera

local parent = script.Parent
local Constants = require(parent.Constants)

local brickColor = BrickColor.new(194)

local function makeCameraCFrame(position: Vector3, vector3: Vector3): CFrame
	return CFrame.lookAt(position, position + vector3)
end

local cframe = CFrame.lookAt(Vector3.new(0, 0.0936213, -15.755899), Vector3.new(0, 0.0936213, -14.755899))
local cframes = {
	[Enum.AvatarAssetType.FaceMakeup] = cframe,
	[Enum.AvatarAssetType.LipMakeup] = CFrame.lookAt(
		Vector3.new(0, -0.2991416, -6.4134803),
		Vector3.new(0, -0.2991416, -5.4134803)
	),

	[Enum.AvatarAssetType.EyeMakeup] = CFrame.lookAt(
		Vector3.new(0, 0.10852961, -9.357428),
		Vector3.new(0, 0.10852961, -8.357428)
	),

	[Enum.AvatarAssetType.EyebrowAccessory] = CFrame.lookAt(
		Vector3.new(4.5928926, 0.37917417, -7.374273),
		Vector3.new(4.0461125, 0.35952252, -6.537227)
	),

	[Enum.AvatarAssetType.EyelashAccessory] = CFrame.lookAt(
		Vector3.new(4.593966, 0.2791934, -7.375918),
		Vector3.new(4.047186, 0.25954175, -6.5388722)
	),
}

local MakeupPreviewUtils = {}

function MakeupPreviewUtils.getHeadPreviewCameraData(instance)
	local head = instance:FindFirstChild("Head")
	if head and head:IsA("MeshPart") and not instance:FindFirstChild("HumanoidRootPart") then
		return head.CFrame, head.Size
	end

	return nil, nil
end

function MakeupPreviewUtils.setupMakeupThumbnailCamera(instance, state, p): boolean
	local head = instance:FindFirstChild("Head")
	if not head or not head:IsA("MeshPart") then
		return false
	end

	if FFlagSharedMakeupThumbnailCamera then
		Thumbnailing.MakeupCameraUtility.SetupCamera(state, head.CFrame, if p then p.Value else nil)
		return true
	end

	local cframe2 = cframe
	if p then
		cframe2 = cframes[p] or cframe2
	end
	state.CFrame = head.CFrame * cframe2
	state.Focus = head.CFrame
	state.FieldOfView = 5
	return true
end

function MakeupPreviewUtils.isMakeupAssetType(key): boolean
	return Constants.MakeupAssetTypes[key] == true
end

local dict = {
	[Enum.AvatarAssetType.FaceMakeup] = Enum.MakeupType.Face,
	[Enum.AvatarAssetType.LipMakeup] = Enum.MakeupType.Lip,
	[Enum.AvatarAssetType.EyeMakeup] = Enum.MakeupType.Eye,
}

local dict2 = {
	[Enum.AvatarAssetType.EyebrowAccessory] = Enum.AccessoryType.Eyebrow,
	[Enum.AvatarAssetType.EyelashAccessory] = Enum.AccessoryType.Eyelash,
}

local set = {
	[Enum.AccessoryType.Hat] = true,
	[Enum.AccessoryType.Hair] = true,
	[Enum.AccessoryType.Face] = true,
	[Enum.AccessoryType.Eyebrow] = true,
	[Enum.AccessoryType.Eyelash] = true,
}

local function removeMatchingChildren(instance, callback)
	for _, child in ipairs(instance:GetChildren()) do
		if callback(child) then
			child:Destroy()
		end
	end
end

local function addAssetToDescription(parent, instance, key)
	local makeupType = key and dict[key]
	local accessoryType = key and dict2[key]

	if makeupType then
		removeMatchingChildren(parent, function(makeupDescription)
			return makeupDescription:IsA("MakeupDescription")
		end)
		local makeupDescription = Instance.new("MakeupDescription")
		makeupDescription.MakeupType = makeupType
		makeupDescription.Instance = instance
		makeupDescription.Parent = parent
	elseif accessoryType then
		removeMatchingChildren(parent, function(accessoryDescription)
			return accessoryDescription:IsA("AccessoryDescription")
				and accessoryDescription.AccessoryType == accessoryType
		end)
		local accessoryDescription = Instance.new("AccessoryDescription")
		accessoryDescription.AccessoryType = accessoryType
		accessoryDescription.Instance = instance
		accessoryDescription.IsLayered = true
		accessoryDescription.Parent = parent
	end
end

function MakeupPreviewUtils.stripToHead(humanoidModelFromDescriptionAsync)
	local head = humanoidModelFromDescriptionAsync:FindFirstChild("Head")
	if not head then
		return
	end

	for _, child in ipairs(humanoidModelFromDescriptionAsync:GetChildren()) do
		if child:IsA("BasePart") then
			if child ~= head then
				child:Destroy()
			end
		elseif child:IsA("Accessory") and not set[child.AccessoryType] then
			child:Destroy()
		end
	end
end

function MakeupPreviewUtils.anchorRigidPreviewParts(humanoidModelFromDescriptionAsync)
	for _, part in ipairs(humanoidModelFromDescriptionAsync:GetDescendants()) do
		if part:IsA("BasePart") then
			local accessory = part:FindFirstAncestorWhichIsA("Accessory")
			local hasWrapLayer = accessory and accessory:FindFirstChildWhichIsA("WrapLayer", true) ~= nil

			if not hasWrapLayer then
				part.Anchored = true
			end
		end
	end
end

function MakeupPreviewUtils.getFolderAccessories(instance, dict)
	local folderAccessories = {}
	for i, accessory in ipairs(instance:GetChildren()) do
		if accessory:IsA("Accessory") then
			local assetType = if dict and dict[i] then dict[i].assetType else nil
			table.insert(folderAccessories, { asset = accessory, assetType = assetType })
		end
	end
	return folderAccessories
end

local function createHeadWithAsset(parent, instance, p, list) -- 1 equivalent call inferred from this helper
	if instance then
		addAssetToDescription(parent, instance, p)
	end

	if list then
		for _, item in ipairs(list) do
			addAssetToDescription(parent, item.asset, item.assetType)
		end
	end

	local humanoidModelFromDescriptionAsync
	local success = pcall(function()
		humanoidModelFromDescriptionAsync = Players:CreateHumanoidModelFromDescriptionAsync(
			parent,
			Enum.HumanoidRigType.R15
		)
	end)

	if not success or not humanoidModelFromDescriptionAsync then
		return nil
	end

	humanoidModelFromDescriptionAsync.Parent = workspace
	humanoidModelFromDescriptionAsync:GetBoundingBox()
	humanoidModelFromDescriptionAsync.Parent = nil

	MakeupPreviewUtils.stripToHead(humanoidModelFromDescriptionAsync)

	MakeupPreviewUtils.anchorRigidPreviewParts(humanoidModelFromDescriptionAsync)

	return humanoidModelFromDescriptionAsync
end

function MakeupPreviewUtils.createMakeupHeadPreview(instance, p, list)
	local v
	local localPlayer = Players.LocalPlayer
	if localPlayer then
		local success, result = pcall(function()
			return Players:GetHumanoidDescriptionFromUserIdAsync(localPlayer.UserId)
		end)
		if success and result then
			v = result
		end
	end
	if not v then
		v = Instance.new("HumanoidDescription")
	end

	return createHeadWithAsset(v, instance, p, list)
end

function MakeupPreviewUtils.createMakeupThumbnailPreview(instance, p)
	local humanoidDescription = Instance.new("HumanoidDescription")
	humanoidDescription.Head = 103273511207307
	local headWithAsset = createHeadWithAsset(humanoidDescription, instance, p) -- inferred equivalent call
	if not headWithAsset then
		return nil
	end

	local bodyColors = headWithAsset:FindFirstChildOfClass("BodyColors")
	if bodyColors then
		bodyColors.HeadColor = brickColor
	end
	local head = headWithAsset:FindFirstChild("Head")
	if head then
		head.Color = brickColor.Color
	end

	return headWithAsset
end

function MakeupPreviewUtils.compositeMakeupFolder(instance, byName): Instance?
	local decals = {}
	for _, decal in ipairs(instance:GetChildren()) do
		if decal:IsA("Decal") then
			table.insert(decals, decal)
		end
	end

	if #decals == 0 then
		return nil
	end

	local object = decals[1].TextureContent and decals[1].TextureContent.Object
	if not object then
		return nil
	end

	if byName then
		table.sort(decals, function(a, b)
			return (byName[a.Name] or 0) < (byName[b.Name] or 0)
		end)
	end

	local size = object.Size
	local vector2 = Vector2.new(size.X, size.Y)

	local list = { "TextureContent", "RoughnessMapContent", "MetalnessMapContent", "NormalMapContent" }

	local decal = Instance.new("Decal")

	for _, item in ipairs(list) do
		local found = false
		for _, decal2 in ipairs(decals) do
			local entry = decal2[item]
			if entry and (entry.Object or entry.Uri) then
				found = true
				break
			end
		end

		if found then
			local editableImage = AssetService:CreateEditableImage({ Size = vector2 })
			local flag = false

			for _, decal2 in ipairs(decals) do
				local entry = decal2[item]
				if not entry then
					continue
				end

				local v = entry.Object
				if not v and entry.Uri and entry.Uri ~= "" then
					local success, result = pcall(function()
						return AssetService:CreateEditableImageAsync(entry)
					end)
					if success then
						v = result
					end
				end

				if v then
					local v2
					if not flag then
						v2 = Enum.ImageCombineType.Overwrite
					else
						v2 = Enum.ImageCombineType.AlphaBlend
					end
					editableImage:DrawImage(Vector2.new(0, 0), v, v2)
					flag = true
				end
			end

			decal[item] = Content.fromObject(editableImage)
		end
	end

	local wrapTextureTransfer = decals[1]:FindFirstChildWhichIsA("WrapTextureTransfer")
	if wrapTextureTransfer then
		wrapTextureTransfer:Clone().Parent = decal
	end

	return decal
end

return MakeupPreviewUtils