local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local AvatarInventory = require(parent.DataHydration.AvatarInventory)
local AvatarAssetTypeMappings = require(AvatarWorkshop.Constants.AvatarAssetTypeMappings)

local assetTypeToAccessoryType = AvatarAssetTypeMappings.assetTypeToAccessoryType
local layeredClothingOrder = AvatarAssetTypeMappings.layeredClothingOrder
local assetTypeToMakeupType = AvatarAssetTypeMappings.assetTypeToMakeupType
local layeredMakeupOrder = AvatarAssetTypeMappings.layeredMakeupOrder
local spawnEffectAssetType = AvatarAssetTypeMappings.spawnEffectAssetType

local avatarAssetTypes = {
	Enum.AvatarAssetType.Shirt,
	Enum.AvatarAssetType.Pants,
	Enum.AvatarAssetType.TShirt,
	Enum.AvatarAssetType.Face,
	Enum.AvatarAssetType.Head,
	Enum.AvatarAssetType.Torso,
	Enum.AvatarAssetType.LeftArm,
	Enum.AvatarAssetType.RightArm,
	Enum.AvatarAssetType.LeftLeg,
	Enum.AvatarAssetType.RightLeg,
	Enum.AvatarAssetType.IdleAnimation,
	Enum.AvatarAssetType.WalkAnimation,
	Enum.AvatarAssetType.RunAnimation,
	Enum.AvatarAssetType.JumpAnimation,
	Enum.AvatarAssetType.FallAnimation,
	Enum.AvatarAssetType.ClimbAnimation,
	Enum.AvatarAssetType.SwimAnimation,
	Enum.AvatarAssetType.MoodAnimation,
}

local function getPropertyAsset(data, avatarAssetType)
	if avatarAssetType == Enum.AvatarAssetType.Shirt then
		return data.Shirt
	elseif avatarAssetType == Enum.AvatarAssetType.Pants then
		return data.Pants
	elseif avatarAssetType == Enum.AvatarAssetType.TShirt then
		return data.GraphicTShirt
	elseif avatarAssetType == Enum.AvatarAssetType.Face then
		return data.Face
	elseif avatarAssetType == Enum.AvatarAssetType.Head or avatarAssetType == Enum.AvatarAssetType.DynamicHead then
		return data.Head
	elseif avatarAssetType == Enum.AvatarAssetType.Torso then
		return data.Torso
	elseif avatarAssetType == Enum.AvatarAssetType.LeftArm then
		return data.LeftArm
	elseif avatarAssetType == Enum.AvatarAssetType.RightArm then
		return data.RightArm
	elseif avatarAssetType == Enum.AvatarAssetType.LeftLeg then
		return data.LeftLeg
	elseif avatarAssetType == Enum.AvatarAssetType.RightLeg then
		return data.RightLeg
	elseif avatarAssetType == Enum.AvatarAssetType.IdleAnimation then
		return data.IdleAnimation
	elseif avatarAssetType == Enum.AvatarAssetType.WalkAnimation then
		return data.WalkAnimation
	elseif avatarAssetType == Enum.AvatarAssetType.RunAnimation then
		return data.RunAnimation
	elseif avatarAssetType == Enum.AvatarAssetType.JumpAnimation then
		return data.JumpAnimation
	elseif avatarAssetType == Enum.AvatarAssetType.FallAnimation then
		return data.FallAnimation
	elseif avatarAssetType == Enum.AvatarAssetType.ClimbAnimation then
		return data.ClimbAnimation
	elseif avatarAssetType == Enum.AvatarAssetType.SwimAnimation then
		return data.SwimAnimation
	elseif avatarAssetType == Enum.AvatarAssetType.MoodAnimation then
		return data.MoodAnimation
	end
	return nil
end

local function setPropertyAsset(state, avatarAssetType, value: number): boolean
	if avatarAssetType == Enum.AvatarAssetType.Shirt then
		state.Shirt = value
	elseif avatarAssetType == Enum.AvatarAssetType.Pants then
		state.Pants = value
	elseif avatarAssetType == Enum.AvatarAssetType.TShirt then
		state.GraphicTShirt = value
	elseif avatarAssetType == Enum.AvatarAssetType.Face then
		state.Face = value
	elseif avatarAssetType == Enum.AvatarAssetType.Head or avatarAssetType == Enum.AvatarAssetType.DynamicHead then
		state.Head = value
	elseif avatarAssetType == Enum.AvatarAssetType.Torso then
		state.Torso = value
	elseif avatarAssetType == Enum.AvatarAssetType.LeftArm then
		state.LeftArm = value
	elseif avatarAssetType == Enum.AvatarAssetType.RightArm then
		state.RightArm = value
	elseif avatarAssetType == Enum.AvatarAssetType.LeftLeg then
		state.LeftLeg = value
	elseif avatarAssetType == Enum.AvatarAssetType.RightLeg then
		state.RightLeg = value
	elseif avatarAssetType == Enum.AvatarAssetType.IdleAnimation then
		state.IdleAnimation = value
	elseif avatarAssetType == Enum.AvatarAssetType.WalkAnimation then
		state.WalkAnimation = value
	elseif avatarAssetType == Enum.AvatarAssetType.RunAnimation then
		state.RunAnimation = value
	elseif avatarAssetType == Enum.AvatarAssetType.JumpAnimation then
		state.JumpAnimation = value
	elseif avatarAssetType == Enum.AvatarAssetType.FallAnimation then
		state.FallAnimation = value
	elseif avatarAssetType == Enum.AvatarAssetType.ClimbAnimation then
		state.ClimbAnimation = value
	elseif avatarAssetType == Enum.AvatarAssetType.SwimAnimation then
		state.SwimAnimation = value
	elseif avatarAssetType == Enum.AvatarAssetType.MoodAnimation then
		state.MoodAnimation = value
	else
		return false
	end
	return true
end

local function createAccessoryInfo(assetId: number, avatarAssetType, p: number?) -- 1 equivalent call inferred from this helper
	local accessoryType = assetTypeToAccessoryType[avatarAssetType]
	if accessoryType == nil then
		return nil
	end
	local order = p or layeredClothingOrder[avatarAssetType]
	return {
		AssetId = assetId,
		AccessoryType = accessoryType,
		IsLayered = order ~= nil,
		Order = order,
	}
end

local function addChildAsset(parent, avatarAssetType, assetId: number, order: number?): boolean
	local makeupType = assetTypeToMakeupType[avatarAssetType]
	if makeupType then
		local makeupDescription = Instance.new("MakeupDescription")
		makeupDescription.MakeupType = makeupType
		makeupDescription.AssetId = assetId
		makeupDescription.Order = order or layeredMakeupOrder[avatarAssetType]
		makeupDescription.Parent = parent
	elseif spawnEffectAssetType ~= nil and avatarAssetType == spawnEffectAssetType then
		local avatarEffectDescription = Instance.new("AvatarEffectDescription")
		avatarEffectDescription.AssetId = assetId
		avatarEffectDescription.EffectType = Enum.AvatarEffectType.Spawn
		avatarEffectDescription.Parent = parent
	else
		return false
	end
	return true
end

local function isChildAssetType(key): boolean -- 3 equivalent calls inferred from this helper
	return assetTypeToMakeupType[key] ~= nil or spawnEffectAssetType ~= nil and key == spawnEffectAssetType
end

local function getChildAssetIdOfType(instance, key)
	if instance:IsA("MakeupDescription") then
		return if instance.MakeupType == assetTypeToMakeupType[key] then instance.AssetId else nil
	elseif instance:IsA("AvatarEffectDescription") then
		if key == spawnEffectAssetType and instance.EffectType == Enum.AvatarEffectType.Spawn then
			return instance.AssetId
		end
		return nil
	end
	return nil
end

local function setEquippedEmotes(object, items)
	local emotes = {}
	local equippedEmotes = {}
	for _, item in items do
		local assetId = tostring(item.assetId)
		emotes[assetId] = { item.assetId }
		table.insert(equippedEmotes, { Name = assetId, Slot = item.position })
	end
	object:SetEmotes(emotes)
	object:SetEquippedEmotes(equippedEmotes)
end

local function getEquippedEmotes(object)
	local emotes = object:GetEmotes()
	local equippedEmotes = {}
	for _, equippedEmote in object:GetEquippedEmotes() do
		local emote = emotes[equippedEmote.Name]
		if emote and emote[1] then
			equippedEmotes[equippedEmote.Slot] = emote[1]
		end
	end
	return equippedEmotes
end

local function setEquippedEmotesBySlot(object, equippedEmotes)
	local positions = {}
	for position in equippedEmotes do
		table.insert(positions, position)
	end
	table.sort(positions)
	local list = {}
	for _, position in positions do
		table.insert(list, { assetId = equippedEmotes[position], position = position })
	end
	setEquippedEmotes(object, list)
end

local function setEmoteSlot(object, key: number, equippedEmote: number): boolean
	local equippedEmotes = getEquippedEmotes(object)
	if equippedEmotes[key] == equippedEmote then
		return false
	end
	equippedEmotes[key] = equippedEmote
	setEquippedEmotesBySlot(object, equippedEmotes)
	return true
end

local function clearEmoteSlot(object, key: number): boolean
	local equippedEmotes = getEquippedEmotes(object)
	if equippedEmotes[key] == nil then
		return false
	end
	equippedEmotes[key] = nil
	setEquippedEmotesBySlot(object, equippedEmotes)
	return true
end

local function getAccessories(object) -- 5 equivalent calls inferred from this helper
	return object:GetAccessories(true)
end

local function getSpawnEffect(instance)
	for _, avatarEffectDescription in instance:GetChildren() do
		if
			avatarEffectDescription:IsA("AvatarEffectDescription")
			and avatarEffectDescription.EffectType == Enum.AvatarEffectType.Spawn
		then
			return avatarEffectDescription
		end
	end
	return nil
end

local function getHeadPartDescription(instance)
	for _, bodyPartDescription in instance:GetChildren() do
		if bodyPartDescription:IsA("BodyPartDescription") and bodyPartDescription.BodyPart == Enum.BodyPart.Head then
			return bodyPartDescription
		end
	end
	return nil
end

local function getEquippedAssetIds(instance)
	local equippedAssetIds = {}
	for _, accessory in getAccessories(instance) do -- inferred equivalent call
		table.insert(equippedAssetIds, accessory.AssetId)
	end
	for _, avatarAssetType in avatarAssetTypes do
		local propertyAsset = getPropertyAsset(instance, avatarAssetType)
		if propertyAsset and propertyAsset ~= 0 then
			table.insert(equippedAssetIds, propertyAsset)
		end
	end
	for _, child in instance:GetChildren() do
		if child:IsA("MakeupDescription") or child:IsA("AvatarEffectDescription") then
			table.insert(equippedAssetIds, child.AssetId)
		end
	end

	return equippedAssetIds
end

local function unequipAssetIds(instance, dict)
	local v = false
	local accessories = getAccessories(instance) -- inferred equivalent call
	local accessories2 = {}
	for _, accessory in accessories do
		if not dict[accessory.AssetId] then
			table.insert(accessories2, accessory)
		end
	end
	if #accessories2 ~= #accessories then
		instance:SetAccessories(accessories2, true)
		v = true
	end

	for _, avatarAssetType in avatarAssetTypes do
		local propertyAsset = getPropertyAsset(instance, avatarAssetType)
		if propertyAsset and propertyAsset ~= 0 and dict[propertyAsset] then
			v = setPropertyAsset(instance, avatarAssetType, 0) or v
		end
	end

	for _, child in instance:GetChildren() do
		if (child:IsA("MakeupDescription") or child:IsA("AvatarEffectDescription")) and dict[child.AssetId] then
			child:Destroy()
			v = true
		end
	end

	return v
end

local function keepOneMakeupPerOtherType(instance, avatarAssetType)
	for k, order in layeredMakeupOrder do
		if k ~= avatarAssetType then
			local makeupType = assetTypeToMakeupType[k]
			local foundMakeupDescription
			for _, makeupDescription in instance:GetChildren() do
				if makeupDescription:IsA("MakeupDescription") and makeupDescription.MakeupType == makeupType then
					if foundMakeupDescription == nil then
						foundMakeupDescription = makeupDescription
					elseif
						makeupDescription.Order > foundMakeupDescription.Order
						or makeupDescription.Order == foundMakeupDescription.Order
							and makeupDescription.AssetId < foundMakeupDescription.AssetId
					then
						foundMakeupDescription:Destroy()
						foundMakeupDescription = makeupDescription
					else
						makeupDescription:Destroy()
					end
				end
			end
			if foundMakeupDescription then
				foundMakeupDescription.Order = order
			end
		end
	end
end

local function equipAsset(instance, assetId: number, avatarAssetType)
	if isChildAssetType(avatarAssetType) then -- inferred equivalent call
		local children = {}
		for _, child in instance:GetChildren() do
			local childAssetIdOfType = getChildAssetIdOfType(child, avatarAssetType)
			if childAssetIdOfType == assetId then
				return false
			elseif childAssetIdOfType then
				table.insert(children, child)
			end
		end
		for _, child in children do
			child:Destroy()
		end
		if assetTypeToMakeupType[avatarAssetType] then
			keepOneMakeupPerOtherType(instance, avatarAssetType)
		end
		return addChildAsset(instance, avatarAssetType, assetId)
	end
	local accessoryInfo = createAccessoryInfo(assetId, avatarAssetType) -- inferred equivalent call
	if accessoryInfo == nil then
		if getPropertyAsset(instance, avatarAssetType) == assetId then
			return false
		end
		return setPropertyAsset(instance, avatarAssetType, assetId)
	end
	local accessories = getAccessories(instance) -- inferred equivalent call
	local isHat = accessoryInfo.AccessoryType == Enum.AccessoryType.Hat
	local count = 0
	for _, accessory in accessories do
		if accessory.AssetId == assetId then
			return false
		end
		if accessory.AccessoryType == Enum.AccessoryType.Hat then
			count += 1
		end
	end

	local list = {}
	local v = if isHat then math.max(count - 3 + 1, 0) else 0
	for _, accessory in accessories do
		if accessory.AccessoryType == accessoryInfo.AccessoryType then
			if not isHat then
				continue
			end

			if v > 0 then
				v -= 1
				continue
			end
		end
		table.insert(list, accessory)
	end
	table.insert(list, accessoryInfo)
	instance:SetAccessories(list, true)
	return true
end

local function clearAssetTypes(instance, items)
	local set = {}
	for _, item in items do
		local key = assetTypeToAccessoryType[item]
		if key then
			set[key] = true
		elseif isChildAssetType(item) then -- inferred equivalent call
			for _, child in instance:GetChildren() do
				if getChildAssetIdOfType(child, item) then
					child:Destroy()
				end
			end
		else
			setPropertyAsset(instance, item, 0)
		end
	end

	local accessories = {}
	for _, accessory in getAccessories(instance) do -- inferred equivalent call
		if not set[accessory.AccessoryType] then
			table.insert(accessories, accessory)
		end
	end
	instance:SetAccessories(accessories, true)
end

local function unequipAsset(instance, assetId: number, avatarAssetType)
	if isChildAssetType(avatarAssetType) then -- inferred equivalent call
		for _, child in instance:GetChildren() do
			if getChildAssetIdOfType(child, avatarAssetType) == assetId then
				child:Destroy()
				return true
			end
		end
		return false
	end

	if assetTypeToAccessoryType[avatarAssetType] == nil then
		if getPropertyAsset(instance, avatarAssetType) ~= assetId then
			return false
		end
		return setPropertyAsset(instance, avatarAssetType, 0)
	end
	local accessories = getAccessories(instance) -- inferred equivalent call
	local accessories2 = {}
	for _, accessory in accessories do
		if accessory.AssetId ~= assetId then
			table.insert(accessories2, accessory)
		end
	end
	if #accessories2 == #accessories then
		return false
	end
	instance:SetAccessories(accessories2, true)
	return true
end

return {
	addChildAsset = addChildAsset,
	clearAssetTypes = clearAssetTypes,
	clearEmoteSlot = clearEmoteSlot,
	createAccessoryInfo = createAccessoryInfo,
	equipAsset = equipAsset,
	getAccessories = getAccessories,
	getEquippedAssetIds = getEquippedAssetIds,
	getEquippedEmotes = getEquippedEmotes,
	getHeadPartDescription = getHeadPartDescription,
	getPropertyAsset = getPropertyAsset,
	getSpawnEffect = getSpawnEffect,
	setEmoteSlot = setEmoteSlot,
	setEquippedEmotes = setEquippedEmotes,
	setPropertyAsset = setPropertyAsset,
	unequipAsset = unequipAsset,
	unequipAssetIds = unequipAssetIds,
}