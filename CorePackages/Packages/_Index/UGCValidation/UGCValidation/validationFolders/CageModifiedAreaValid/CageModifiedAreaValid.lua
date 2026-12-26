local UGCValidationService = game:GetService("UGCValidationService")

local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local WrapTargetCageUVReferenceValues = require(Package.WrapTargetCageUVReferenceValues)
local CollisionTestUtil = require(Package.util.CollisionTestUtil)
local StringUtil = require(Package.util.StringUtil)

local maxPercent = game:DefineFastInt("UGCValidateExcludedUVModifyRequirements", 14)
local requiredPercent = game:DefineFastInt("UGCValidatePartUVModifyRequirements", 45)
local requiredPercent2 = game:DefineFastInt("UGCValidateRenderMeshInsideModifiedArea", 70)

local defineFastString = game:DefineFastString("UGCValidateModifiedAreaPaddingModifier", "1.1")

local number = tonumber(defineFastString)

local CageModifiedAreaValid = {}

local states = {
	[Enum.AssetType.LeftShoeAccessory] = {
		allowedParts = {
			LeftFoot = true,
			LeftLowerLeg = true,
			LeftUpperLeg = true,
		},
		mainParts = { LeftFoot = true },
	},

	[Enum.AssetType.RightShoeAccessory] = {
		allowedParts = {
			RightFoot = true,
			RightLowerLeg = true,
			RightUpperLeg = true,
		},
		mainParts = { RightFoot = true },
	},
}

CageModifiedAreaValid.categories = { ValidationEnums.UploadCategory.LAYERED_CLOTHING }

CageModifiedAreaValid.requiredData = {
	ValidationEnums.SharedDataMember.innerCagesData,
	ValidationEnums.SharedDataMember.outerCagesData,
	ValidationEnums.SharedDataMember.renderMeshesData,
}

CageModifiedAreaValid.conditionalData = {}

CageModifiedAreaValid.expectedFailures = {}

local function gatherUVs(items)
	local uvs = {}

	for k in items do
		local wrapTargetCageUVReferenceValue = assert(
			WrapTargetCageUVReferenceValues[k],
			"Body area not found in UV reference values"
		)
		for _, uv in wrapTargetCageUVReferenceValue do
			table.insert(uvs, uv)
		end
	end
	return uvs
end

local function lazyGetUVsExcludedForAssetType(state)
	if not state.uVsDisallowedForAssetType then
		local set = {}
		for k in WrapTargetCageUVReferenceValues do
			if not state.allowedParts[k] then
				set[k] = true
			end
		end
		state.uVsDisallowedForAssetType = gatherUVs(set)
	end
	return state.uVsDisallowedForAssetType
end

local function lazyGetUVsForAssetType(state) -- 1 equivalent call inferred from this helper
	if not state.uVsForAssetType then
		state.uVsForAssetType = gatherUVs(state.allowedParts)
	end
	return state.uVsForAssetType
end

local function lazyGetMainUVsForAssetType(state) -- 1 equivalent call inferred from this helper
	if not state.mainUVsForAssetType then
		state.mainUVsForAssetType = gatherUVs(state.mainParts)
	end
	return state.mainUVsForAssetType
end

function CageModifiedAreaValid.run(call, data)
	local assetType = data.uploadEnum.assetType

	local state = states[assetType]
	if not state then
		return
	end

	local handle = data.innerCagesData.Handle
	local outerCagesDataHandle = data.outerCagesData.Handle
	if not handle or not outerCagesDataHandle then
		return
	end

	local origin = handle.origin
	local handleOrigin = outerCagesDataHandle.origin

	local uVsDisallowedForAssetType = lazyGetUVsExcludedForAssetType(state)
	if #uVsDisallowedForAssetType > 0 then
		local editableMeshNumModifiedCageUVsInSet, v, v2 = UGCValidationService:CalculateEditableMeshNumModifiedCageUVsInSet(
			uVsDisallowedForAssetType,
			handle.editable,
			origin,
			outerCagesDataHandle.editable,
			handleOrigin
		)

		assert(
			editableMeshNumModifiedCageUVsInSet == #uVsDisallowedForAssetType,
			"all the UVs in allExcludedUVsForBodyArea sent in to CalculateEditableMeshNumModifiedCageUVsInSet should be unique"
		)

		if v ~= 0 then
			local v3 = v2 / v * 100
			if v3 > maxPercent then
				call:fail(ErrorSourceStrings.Keys.CageUV_TooManyExcludedModified, {
					modifiedPercent = tostring(math.floor(v3)),
					assetTypeName = assetType.Name,
					maxPercent = tostring(maxPercent),
					allowedArea = StringUtil.keysToString(state.allowedParts, "/"),
				})
			end
		end
	end
	local mainUVsForAssetType = lazyGetMainUVsForAssetType(state) -- inferred equivalent call
	if #mainUVsForAssetType > 0 then
		local editableMeshNumModifiedCageUVsInSet, _, v = UGCValidationService:CalculateEditableMeshNumModifiedCageUVsInSet(
			mainUVsForAssetType,
			handle.editable,
			origin,
			outerCagesDataHandle.editable,
			handleOrigin
		)

		assert(
			editableMeshNumModifiedCageUVsInSet == #mainUVsForAssetType,
			"all the UVs in allUVsForBodyArea sent in to CalculateEditableMeshNumModifiedCageUVsInSet should be unique"
		)

		local v2 = v / editableMeshNumModifiedCageUVsInSet * 100
		if v2 < requiredPercent then
			call:fail(ErrorSourceStrings.Keys.CageUV_TooFewMainModified, {
				assetTypeName = assetType.Name,
				requiredPercent = tostring(requiredPercent),
				mainArea = StringUtil.keysToString(state.mainParts, "/"),
				currentPercent = tostring(math.floor(v2)),
			})
		end
	end
	local uVsForAssetType = lazyGetUVsForAssetType(state) -- inferred equivalent call
	if #uVsForAssetType > 0 then
		local renderMeshesDataHandle = data.renderMeshesData.Handle
		if not renderMeshesDataHandle then
			return
		end

		local editableMeshModifiedCageBoundingBox, v = UGCValidationService:CalculateEditableMeshModifiedCageBoundingBox(
			uVsForAssetType,
			handle.editable,
			origin,
			outerCagesDataHandle.editable,
			handleOrigin
		)

		local editableMeshVerts = UGCValidationService:GetEditableMeshVerts(renderMeshesDataHandle.editable)
		if not editableMeshVerts or #editableMeshVerts == 0 then
			call:fail(ErrorSourceStrings.Keys.CageUV_RenderMeshBoundsCheckFailed)
			return
		end

		v *= number

		local count = 0
		for _, editableMeshVert in editableMeshVerts do
			if CollisionTestUtil.pointInAxisAlignedBounds(editableMeshVert, editableMeshModifiedCageBoundingBox, v) then
				count += 1
			end
		end

		local v2 = count / #editableMeshVerts * 100
		if v2 < requiredPercent2 then
			local allowedArea = StringUtil.keysToString(state.allowedParts, "/")
			call:fail(ErrorSourceStrings.Keys.CageUV_RenderMeshOutsideModifiedArea, {
				currentPercent = tostring(math.floor(v2)),
				allowedArea = allowedArea,
				requiredPercent = tostring(requiredPercent2),
			})
		end
	end
end

return CageModifiedAreaValid