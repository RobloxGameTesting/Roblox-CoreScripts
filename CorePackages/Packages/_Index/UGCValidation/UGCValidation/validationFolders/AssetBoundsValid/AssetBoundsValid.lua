local Package = script.Parent.Parent.Parent

local Constants = require(Package.Constants)
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local BoundsCalculator = require(Package.util.BoundsCalculator)

local AssetBoundsValid = {}

AssetBoundsValid.categories = {
	ValidationEnums.UploadCategory.TORSO_AND_LIMBS,
	ValidationEnums.UploadCategory.DYNAMIC_HEAD,
	ValidationEnums.UploadCategory.FULL_BODY,
}
AssetBoundsValid.requiredData = {
	ValidationEnums.SharedDataMember.rootInstance,
	ValidationEnums.SharedDataMember.uploadEnum,
}
AssetBoundsValid.conditionalData = { ValidationEnums.SharedDataMember.renderMeshesData }
AssetBoundsValid.expectedFailures = {}

local function getScaleTypeFromInstance(instance) -- 2 equivalent calls inferred from this helper
	local avatarPartScaleType = instance:FindFirstChild("AvatarPartScaleType")
	if avatarPartScaleType and Constants.AvatarPartScaleTypes[avatarPartScaleType.Value] then
		return avatarPartScaleType.Value
	end
	return nil
end

local function getConsistentScaleType(rootInstance, assetType, call)
	local entry = Constants.ASSET_TYPE_INFO[assetType]
	local currentScaleType

	if Enum.AssetType.DynamicHead == assetType then
		return getScaleTypeFromInstance(rootInstance) -- inferred equivalent call
	end

	for childName in pairs(entry.subParts) do
		local child = rootInstance:FindFirstChild(childName)
		if child then
			local scaleType = getScaleTypeFromInstance(child) -- inferred equivalent call
			if scaleType then
				if currentScaleType == nil then
					currentScaleType = scaleType
				elseif currentScaleType ~= scaleType then
					call:fail(ErrorSourceStrings.Keys.AssetBounds_InconsistentScaleType, nil, rootInstance)
					return nil
				end
			end
		end
	end
	return currentScaleType
end

local function validateMinBounds(minSize: Vector3, assetName: string, p, call, rootInstance)
	local meshCornerDifference = p.maxMeshCorner - p.minMeshCorner
	for _, axis in { "X", "Y", "Z" } do
		local entry = meshCornerDifference[axis]
		local entry2 = minSize[axis]
		if entry < entry2 then
			call:fail(ErrorSourceStrings.Keys.AssetBounds_TooSmall, {
				assetName = assetName,
				axis = axis,
				currentSize = string.format("%.2f", entry),
				minSize = string.format("%.2f", entry2),
			}, rootInstance)
		end
	end
end

local function validateMaxBounds(maxSize: Vector3, assetName: string, p, call, rootInstance)
	local overallDifference = p.maxOverall - p.minOverall
	for _, axis in { "X", "Y", "Z" } do
		local entry = overallDifference[axis]
		local entry2 = maxSize[axis]
		if entry > entry2 then
			call:fail(ErrorSourceStrings.Keys.AssetBounds_TooLarge, {
				assetName = assetName,
				axis = axis,
				currentSize = string.format("%.2f", entry),
				maxSize = string.format("%.2f", entry2),
			}, rootInstance)
		end
	end
end

local function createAllBodyPartsFromRootInstance(rootInstance)
	local partsByName = {}
	for _, part in rootInstance:GetChildren() do
		if part:IsA("MeshPart") then
			partsByName[part.Name] = part
		end
	end
	return partsByName
end

local function getFullBodyConsistentScaleType(allBodyPartsFromRootInstance, call, rootInstance)
	local currentValue
	for _, instance in allBodyPartsFromRootInstance do
		local avatarPartScaleType = instance:FindFirstChild("AvatarPartScaleType")
		if not avatarPartScaleType then
			continue
		end
		if not Constants.AvatarPartScaleTypes[avatarPartScaleType.Value] then
			call:fail(ErrorSourceStrings.Keys.ScaleTypeInvalid, { ParentName = instance.Name }, instance)
			return nil
		end
		local value = avatarPartScaleType.Value
		if currentValue == nil then
			currentValue = value
		elseif currentValue ~= value then
			call:fail(ErrorSourceStrings.Keys.AssetBounds_InconsistentScaleType, nil, rootInstance)
			return nil
		end
	end
	return currentValue
end

function AssetBoundsValid.run(object, data)
	local rootInstance = data.rootInstance
	local renderMeshesData = data.renderMeshesData
	local uploadCategory = data.uploadCategory

	if uploadCategory == ValidationEnums.UploadCategory.FULL_BODY then
		if not renderMeshesData then
			return
		end

		local allBodyPartsFromRootInstance = createAllBodyPartsFromRootInstance(rootInstance)
		if not next(allBodyPartsFromRootInstance) then
			return
		end

		local fullBodyConsistentScaleType = getFullBodyConsistentScaleType(
			allBodyPartsFromRootInstance,
			object,
			rootInstance
		)
		if not fullBodyConsistentScaleType then
			return
		end

		local fullBodyBound = Constants.FULL_BODY_BOUNDS[fullBodyConsistentScaleType]
		if not fullBodyBound then
			return
		end

		local fullBodyBoundsFromData, _, v = BoundsCalculator.calculateFullBodyBoundsFromData(
			allBodyPartsFromRootInstance,
			renderMeshesData
		)
		if not fullBodyBoundsFromData then
			object:fetchError("Failed to calculate full body bounds")
			return
		end

		validateMinBounds(fullBodyBound.minSize, "Full body", v, object, rootInstance)
		validateMaxBounds(fullBodyBound.maxSize, "Full body", v, object, rootInstance)
		return
	end

	local assetType = data.uploadEnum.assetType

	local consistentScaleType = getConsistentScaleType(rootInstance, assetType, object)
	if not consistentScaleType then
		return
	end

	local entry = Constants.ASSET_TYPE_INFO[assetType]
	if not entry or not entry.bounds or not entry.bounds[consistentScaleType] then
		return
	end

	if not renderMeshesData then
		return
	end

	local assetBoundsFromData, _, v = BoundsCalculator.calculateAssetBoundsFromData(
		rootInstance,
		assetType,
		renderMeshesData
	)
	if not assetBoundsFromData then
		object:fetchError("Failed to calculate asset bounds for " .. assetType.Name)
		return
	end

	local name = assetType.Name
	validateMinBounds(entry.bounds[consistentScaleType].minSize, name, v, object, rootInstance)
	validateMaxBounds(entry.bounds[consistentScaleType].maxSize, name, v, object, rootInstance)
end

return AssetBoundsValid