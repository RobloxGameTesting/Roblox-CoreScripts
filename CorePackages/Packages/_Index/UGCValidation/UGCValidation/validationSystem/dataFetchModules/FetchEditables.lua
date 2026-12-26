local Package = script.Parent.Parent.Parent
local createEditableInstancesForContext = require(Package.util.createEditableInstancesForContext)
local getMeshSize = require(Package.util.getMeshSize)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local SharedDataMember = ValidationEnums.SharedDataMember
local Types = require(Package.util.Types)

local getFFlagUGCValidateEmissiveAreaChecksFixedAlgo = require(Package.flags.getFFlagUGCValidateEmissiveAreaChecksFixedAlgo)

local FetchEditables = {}

function FetchEditables.cleanup(items)
	for k, item in items do
		if item.createdInValidation then
			item.editable:Destroy()
		end

		if item.isPBR ~= nil then
			for _, value in item do
				if typeof(value) == "table" and value.createdInValidation then
					value.editable:Destroy()
				end
			end
		end

		items[k] = nil
	end
end

local function getMeshData(instance, flag: boolean, p)
	local content = instance:IsA("MeshPart") and instance.MeshContent or Content.fromUri(instance.MeshId)
	local editableInstanceInfo, v = createEditableInstancesForContext.getEditableInstanceInfo(
		content,
		p,
		"EditableMesh",
		flag
	)

	if not editableInstanceInfo then
		return false
	end

	local meshSize, scale
	if instance:IsA("MeshPart") then
		if instance.MeshContent.SourceType == Enum.ContentSourceType.Object then
			meshSize = getMeshSize({ editableMesh = v.instance })
			scale = Vector3.one
		else
			meshSize = instance.MeshSize
			scale = instance.Size / instance.MeshSize
		end
	elseif instance:IsA("SpecialMesh") then
		meshSize = getMeshSize({ editableMesh = v.instance })
		scale = instance.Scale
	end

	return true, {
		editable = v.instance,
		createdInValidation = v.created,
		originalSize = meshSize,
		scale = scale,
	}
end

local function getTextureData(part, flag: boolean, p)
	local surfaceAppearance = part:FindFirstChildWhichIsA("SurfaceAppearance")
	local v

	if surfaceAppearance ~= nil then
		v = {
			isPBR = true,
			ColorMap = surfaceAppearance.ColorMapContent,
			MetalnessMap = surfaceAppearance.MetalnessMapContent,
			NormalMap = surfaceAppearance.NormalMapContent,
			RoughnessMap = surfaceAppearance.RoughnessMapContent,
		}
		v.EmissiveMask = surfaceAppearance.EmissiveMaskContent
	else
		local content
		if part:IsA("MeshPart") then
			content = part.TextureContent
		else
			content = Content.fromUri(part.TextureId)
		end

		v = {
			isPBR = false,
			Texture = content,
		}
	end

	local result = { isPBR = v.isPBR }
	if getFFlagUGCValidateEmissiveAreaChecksFixedAlgo() and surfaceAppearance ~= nil then
		result.EmissiveTint = surfaceAppearance.EmissiveTint
		result.EmissiveStrength = surfaceAppearance.EmissiveStrength
	end
	for k, v2 in v do
		if getFFlagUGCValidateEmissiveAreaChecksFixedAlgo() then
			if
				k == "isPBR"
				or k == "EmissiveTint"
				or k == "EmissiveStrength"
				or v2.SourceType == Enum.ContentSourceType.None
			then
				continue
			end
		elseif k == "isPBR" or v2.SourceType == Enum.ContentSourceType.None then
			continue
		end

		local editableInstanceInfo, v3 = createEditableInstancesForContext.getEditableInstanceInfo(
			v2,
			p,
			"EditableImage",
			flag
		)

		if not editableInstanceInfo then
			FetchEditables.cleanup(result)
			return false
		end

		result[k] = {
			editable = v3.instance,
			createdInValidation = v3.created,
		}
	end

	return true, result
end

local function getCageData(instance, flag: boolean, flag2: boolean, p)
	local meshContent, origin

	if not flag and instance.ClassName == "WrapLayer" then
		meshContent = instance.ReferenceMeshContent
		origin = instance.ReferenceOrigin
	else
		meshContent = instance.CageMeshContent
		origin = instance.CageOrigin
	end

	local editableInstanceInfo, v = createEditableInstancesForContext.getEditableInstanceInfo(
		meshContent,
		p,
		"EditableMesh",
		flag2
	)

	if editableInstanceInfo then
		return true, {
			editable = v.instance,
			createdInValidation = v.created,
			originalSize = getMeshSize({ editableMesh = v.instance }),
			origin = origin,
		}
	end
	return false
end

local function getDataInstance(part, p: string)
	local instance = part:IsA("MeshPart") and part or part:FindFirstChildOfClass("SpecialMesh")

	if instance then
		local baseWrap = part:FindFirstChildWhichIsA("BaseWrap")
		if p == SharedDataMember.renderMeshesData then
			return true, instance
		elseif p == SharedDataMember.meshTextures then
			local hasSurfaceAppearance = instance:FindFirstChildWhichIsA("SurfaceAppearance") ~= nil
			local flag = instance.ClassName == "SpecialMesh" and instance.TextureId ~= ""
			local flag2 = instance.ClassName == "MeshPart"
				and instance.TextureContent.SourceType ~= Enum.ContentSourceType.None
			return flag2 or hasSurfaceAppearance or flag, instance
		elseif p == SharedDataMember.outerCagesData and baseWrap then
			return baseWrap.CageMeshContent.SourceType ~= Enum.ContentSourceType.None, baseWrap
		elseif p == SharedDataMember.innerCagesData and baseWrap and baseWrap.ClassName == "WrapLayer" then
			return baseWrap.ReferenceMeshContent.SourceType ~= Enum.ContentSourceType.None, baseWrap
		end
	end

	return false
end

function FetchEditables.getDatas(descendant, p: string, flag: boolean, p2, p3)
	local result = {}
	local descendants = descendant:GetDescendants()
	table.insert(descendants, descendant)
	for _, descendant2 in descendants do
		local dataInstance, v = getDataInstance(descendant2, p)

		if dataInstance then
			local data, v2
			if p == SharedDataMember.renderMeshesData then
				data, v2 = getMeshData(v, flag, p2)
			elseif p == SharedDataMember.innerCagesData or p == SharedDataMember.outerCagesData then
				data, v2 = getCageData(v, p == SharedDataMember.outerCagesData, flag, p2)
			elseif p == SharedDataMember.meshTextures then
				data, v2 = getTextureData(v, flag, p3)
			end

			if not data or v2 == nil then
				FetchEditables.cleanup(result)
				return
			end

			result[descendant2.Name] = v2
		end
	end

	return result
end

return FetchEditables