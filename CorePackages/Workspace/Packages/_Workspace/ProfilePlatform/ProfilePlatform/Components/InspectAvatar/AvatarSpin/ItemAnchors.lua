local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local AvatarExperienceInspectAndBuy = require(parent.AvatarExperienceInspectAndBuy)
local Types = require(ProfilePlatform.Common.Types)

local function facing(normal: Vector3?, fullDegrees: number, zeroDegrees: number, weight: number?) -- 9 equivalent calls inferred from this helper
	return { normal = normal, fullDegrees = fullDegrees, zeroDegrees = zeroDegrees, weight = weight or 1 }
end

local facing2 = facing(Vector3.new(0, 0, -1), 55, 86) -- inferred equivalent call
local facing3 = facing(Vector3.zAxis, 55, 86) -- inferred equivalent call
local facing4 = facing(nil, 0, 180) -- inferred equivalent call
local byName = {
	FaceFrontAttachment = { facing2 },
	FaceCenterAttachment = { facing2 },
	NeckAttachment = { facing2 },
	BodyFrontAttachment = { facing2 },
	WaistFrontAttachment = { facing2 },
	LeftCollarAttachment = { facing2 },
	RightCollarAttachment = { facing2 },

	BodyBackAttachment = { facing(Vector3.zAxis, 65, 100) }, -- inferred equivalent call
	WaistBackAttachment = { facing(Vector3.zAxis, 65, 100) }, -- inferred equivalent call

	LeftShoulderAttachment = { facing(Vector3.new(-1, 0, 0), 65, 100), facing(Vector3.new(0, 0, -1), 35, 75, 0.85) }, -- inferred equivalent call
	RightShoulderAttachment = { facing(Vector3.xAxis, 65, 100), facing(Vector3.new(0, 0, -1), 35, 75, 0.85) }, -- inferred equivalent call
}

local config = {
	TShirt = Enum.AvatarAssetType.TShirt.Value,
	Shirt = Enum.AvatarAssetType.Shirt.Value,
	Pants = Enum.AvatarAssetType.Pants.Value,
	Head = Enum.AvatarAssetType.Head.Value,
	Face = Enum.AvatarAssetType.Face.Value,
	DynamicHead = Enum.AvatarAssetType.DynamicHead.Value,
	Gear = Enum.AvatarAssetType.Gear.Value,
}

local byAssetType = {
	[config.TShirt] = "GraphicTShirt",
	[config.Shirt] = "Shirt",
	[config.Pants] = "Pants",
	[config.Head] = "Head",
	[config.DynamicHead] = "Head",
	[config.Face] = "Face",
}

local dict = {
	head = { "Head" },
	torso = { "UpperTorso", "Torso" },
	legs = { "LeftUpperLeg", "Left Leg" },
	leftFoot = { "LeftFoot", "Left Leg" },
	rightFoot = { "RightFoot", "Right Leg" },
}

local dict2 = {
	torso = {
		UpperTorso = true,
		LowerTorso = true,
		LeftUpperArm = true,
		LeftLowerArm = true,
		LeftHand = true,
		RightUpperArm = true,
		RightLowerArm = true,
		RightHand = true,
		Torso = true,
		["Left Arm"] = true,
		["Right Arm"] = true,
	},
	legs = {
		LowerTorso = true,
		LeftUpperLeg = true,
		LeftLowerLeg = true,
		LeftFoot = true,
		RightUpperLeg = true,
		RightLowerLeg = true,
		RightFoot = true,
		["Left Leg"] = true,
		["Right Leg"] = true,
	},
}

local options = { UpperTorso = true, Torso = true }

local v = {
	UpperTorso = true,
	LowerTorso = true,
	LeftUpperArm = true,
	RightUpperArm = true,
}

local function markFrontOnly(items) -- 3 equivalent calls inferred from this helper
	for _, item in items do
		item.frontOnly = true
	end
	return items
end

local function findBodyPart(instance, key: string): Instance?
	for _, childName in dict[key] do
		local part = instance:FindFirstChild(childName)
		if part and part:IsA("BasePart") then
			return part
		end
	end
	return nil
end

local function surfaceAnchors(part, items, target, covers)
	local result = {}
	for _, item in items do
		local normal = item.normal
		local z = part.Size.Z / 2 + 0.05
		table.insert(result, {
			part = part,
			offset = Vector3.new(0, 0, normal.Z * z),
			normal = normal,
			fullDegrees = item.fullDegrees,
			zeroDegrees = item.zeroDegrees,
			weight = item.weight,
			target = target,
			covers = covers,
		})
	end
	return result
end

local function regionAnchors(instance, key: string, items, p, p2) -- 7 equivalent calls inferred from this helper
	local bodyPart = findBodyPart(instance, key)
	if not bodyPart then
		return {}
	end
	return surfaceAnchors(bodyPart, items, p or bodyPart, p2 or dict2[key])
end

local dict3 = {
	[Enum.AccessoryType.Jacket] = "torso",
	[Enum.AccessoryType.Sweater] = "torso",
	[Enum.AccessoryType.TShirt] = "torso",
	[Enum.AccessoryType.Shirt] = "torso",
	[Enum.AccessoryType.Pants] = "legs",
	[Enum.AccessoryType.Shorts] = "legs",
	[Enum.AccessoryType.DressSkirt] = "legs",
	[Enum.AccessoryType.LeftShoe] = "leftFoot",
	[Enum.AccessoryType.RightShoe] = "rightFoot",
	[Enum.AccessoryType.Eyebrow] = "head",
	[Enum.AccessoryType.Eyelash] = "head",
}

local dict4 = { [Enum.AccessoryType.TShirt] = v }

local function accessoryAnchors(instance, accessory)
	local handle = accessory:FindFirstChild("Handle")
	if not handle or not handle:IsA("BasePart") then
		return {}
	elseif handle:FindFirstChildWhichIsA("WrapLayer") and accessory:IsA("Accessory") then
		local entry = dict3[accessory.AccessoryType]
		if entry then
			if entry == "head" then
				local items = regionAnchors(instance, entry, { facing2 }, accessory) -- inferred equivalent call
				markFrontOnly(items) -- inferred equivalent call
				return items
			end

			return regionAnchors(instance, entry, { facing2, facing3 }, accessory, dict4[accessory.AccessoryType]) -- inferred equivalent call
		end
	end

	local attachment = handle:FindFirstChildWhichIsA("Attachment")
	local v = if attachment then byName[attachment.Name] else nil
	local v2 = v or { facing4 }

	local specialMesh = handle:FindFirstChildWhichIsA("SpecialMesh")
	local offset = if specialMesh then specialMesh.Offset else Vector3.zero
	local result = {}
	for _, v3 in v2 do
		table.insert(result, {
			part = handle,
			offset = offset,
			normal = v3.normal,
			fullDegrees = v3.fullDegrees,
			zeroDegrees = v3.zeroDegrees,
			weight = v3.weight,
			target = accessory,
		})
	end
	return result
end

local ItemAnchors = {}

function ItemAnchors.findAppliedAccessory(instance, assetId: number)
	local humanoid = instance:FindFirstChildOfClass("Humanoid")
	local humanoidDescription = humanoid and humanoid:FindFirstChildOfClass("HumanoidDescription")
	if not humanoidDescription then
		return nil
	end
	for _, accessoryDescription in humanoidDescription:GetChildren() do
		if accessoryDescription:IsA("AccessoryDescription") and accessoryDescription.AssetId == assetId then
			local success, result = pcall(function()
				return accessoryDescription:GetAppliedInstance()
			end)
			if success and result then
				return result
			end
		end
	end
	return nil
end

local function anchorsForAsset(instance, p: number, kind: number?, callback)
	local accessory = callback(p)
	if accessory then
		return accessoryAnchors(instance, accessory)
	end
	if kind == config.Shirt then
		return regionAnchors(instance, "torso", { facing2, facing3 }) -- inferred equivalent call
	elseif kind == config.TShirt then
		local items = regionAnchors(instance, "torso", { facing2 }, nil, options) -- inferred equivalent call
		markFrontOnly(items) -- inferred equivalent call
		return items
	elseif kind == config.Pants then
		return regionAnchors(instance, "legs", { facing2, facing3 }) -- inferred equivalent call
	elseif kind == config.Face then
		local items = regionAnchors(instance, "head", { facing2 }) -- inferred equivalent call
		markFrontOnly(items) -- inferred equivalent call
		return items
	elseif kind == config.Head or kind == config.DynamicHead then
		return regionAnchors(instance, "head", { facing2 }) -- inferred equivalent call
	elseif kind == config.Gear then
		local tool = instance:FindFirstChildOfClass("Tool")
		local handle = tool and tool:FindFirstChild("Handle")
		if tool and handle and handle:IsA("BasePart") then
			return {
				{
					part = handle,
					offset = Vector3.zero,
					normal = nil,
					fullDegrees = facing4.fullDegrees,
					zeroDegrees = facing4.zeroDegrees,
					weight = 1,
					target = tool,
				},
			}
		end
	end
	return {}
end

local function isBundlePartWorn(instance, id: number, assetType: number?): boolean -- 1 equivalent call inferred from this helper
	local key = if assetType then byAssetType[assetType] else nil
	if not key then
		return true
	end
	local humanoid = instance:FindFirstChildOfClass("Humanoid")
	local humanoidDescription = humanoid and humanoid:FindFirstChildOfClass("HumanoidDescription")
	return humanoidDescription ~= nil and humanoidDescription[key] == id
end

function ItemAnchors.resolve(instance, items, callback)
	local callback2 = callback or function(assetId: number)
		return ItemAnchors.findAppliedAccessory(instance, assetId)
	end

	local result = {}
	for _, item in items do
		local id = item.id
		local number = tonumber(id)
		if not id or not number then
			continue
		end

		local anchors = {}
		if item.itemType == "Bundle" then
			local assetsInBundle = item.assetsInBundle or {}
			for _, v in assetsInBundle do
				local id2 = tonumber(v.id)
				local assetType = tonumber(v.assetType)
				if id2 and isBundlePartWorn(instance, id2, assetType) then -- inferred equivalent call
					for _, anchor in anchorsForAsset(instance, id2, assetType, callback2) do
						table.insert(anchors, anchor)
					end
				end
			end
		else
			anchors = anchorsForAsset(instance, number, tonumber(item.itemSubType), callback2)
		end

		if #anchors > 0 then
			table.insert(result, { itemId = id, anchors = anchors })
		end
	end
	return result
end

return ItemAnchors