local Package = script.Parent.Parent
local CreateEditableInstancesForContext = {}

local AssetService = game:GetService("AssetService")
local UGCValidationService = game:GetService("UGCValidationService")

local Types = require(Package.util.Types)
local destroyEditableInstances = require(Package.util.destroyEditableInstances)

local function addEditableInstance(p, descendant, key, p2, contentType) -- 1 equivalent call inferred from this helper
	local v = p.editableMeshes
	if contentType == "EditableImage" then
		v = p.editableImages
	end

	if not v[descendant] then
		v[descendant] = {}
	end

	v[descendant][key] = p2
end

local function createEditableInstanceFromId(content, byUri, contentType)
	local success, result = pcall(function()
		if contentType == "EditableMesh" then
			return AssetService:CreateEditableMeshAsync(content)
		end
		return UGCValidationService:CreateEditableImageOriginalSizeAsync(content.Uri)
	end)

	if not success then
		return success, result
	end

	byUri[content.Uri] = result
	return true, {
		created = true,
		instance = result,
	}
end

function CreateEditableInstancesForContext.getEditableInstanceInfo(content, byUri, contentType, flag)
	local instance
	if flag then
		instance = content.Object
	end
	if not instance then
		local uri = content.Uri
		if uri and uri ~= "" then
			instance = byUri[uri]
			if not instance then
				return createEditableInstanceFromId(content, byUri, contentType)
			end
		end
	end
	return true, {
		instance = instance,
		created = false,
	}
end

local function addContent(dict, key, content, contentType) -- 12 equivalent calls inferred from this helper
	dict[key] = {
		content = content,
		contentType = contentType,
	}
end

local function getTextureContentMap(instance, p)
	if instance:IsA("MeshPart") then
		addContent(p, "TextureID", instance.TextureContent, "EditableImage") -- inferred equivalent call
		return
	elseif instance:IsA("SpecialMesh") then
		addContent(p, "TextureId", Content.fromUri(instance.TextureId), "EditableImage") -- inferred equivalent call
		return
	end

	if instance:IsA("SurfaceAppearance") or instance:IsA("Decal") then
		addContent(p, "ColorMap", instance.ColorMapContent, "EditableImage") -- inferred equivalent call

		addContent(p, "MetalnessMap", instance.MetalnessMapContent, "EditableImage") -- inferred equivalent call

		addContent(p, "NormalMap", instance.NormalMapContent, "EditableImage") -- inferred equivalent call

		addContent(p, "RoughnessMap", instance.RoughnessMapContent, "EditableImage") -- inferred equivalent call
	end
end

local function getCageMeshContent(instance) -- 2 equivalent calls inferred from this helper
	return instance.CageMeshContent
end

local function getMeshContentMap(instance, p)
	if instance:IsA("MeshPart") then
		addContent(p, "MeshId", instance.MeshContent, "EditableMesh") -- inferred equivalent call
	elseif instance:IsA("WrapTarget") then
		addContent(p, "CageMeshId", getCageMeshContent(instance), "EditableMesh") -- inferred equivalent call
	elseif instance:IsA("WrapLayer") then
		addContent(p, "CageMeshId", getCageMeshContent(instance), "EditableMesh") -- inferred equivalent call
		addContent(p, "ReferenceMeshId", instance.ReferenceMeshContent, "EditableMesh") -- inferred equivalent call
	elseif instance:IsA("SpecialMesh") then
		addContent(p, "MeshId", Content.fromUri(instance.MeshId), "EditableMesh") -- inferred equivalent call
	elseif instance:IsA("WrapTextureTransfer") then
		addContent(p, "ReferenceCageMeshContent", instance.ReferenceCageMeshContent, "EditableMesh") -- inferred equivalent call
	end
end

function CreateEditableInstancesForContext.getOrCreateEditableInstances(descendant, p, p2, flag)
	local v = {}
	getMeshContentMap(descendant, v)
	getTextureContentMap(descendant, v)

	for k, v2 in v do
		local contentType = v2.contentType
		local editableInstanceInfo, v3 = CreateEditableInstancesForContext.getEditableInstanceInfo(
			v2.content,
			p,
			contentType,
			flag
		)
		if not editableInstanceInfo then
			return editableInstanceInfo, v3
		end
		addEditableInstance(p2, descendant, k, v3, contentType) -- inferred equivalent call
	end

	return true
end

function CreateEditableInstancesForContext.processAll(descendants, flag: boolean?)
	local v = {
		editableMeshes = {},
		editableImages = {},
	}

	local v2 = {}

	for _, descendant in descendants do
		local descendants2 = descendant:GetDescendants()
		table.insert(descendants2, descendant)

		for _, descendant2 in pairs(descendants2) do
			local editableInstances, v3 = CreateEditableInstancesForContext.getOrCreateEditableInstances(
				descendant2,
				v2,
				v,
				flag
			)
			if not editableInstances then
				destroyEditableInstances(v.editableMeshes, v.editableImages)
				return false, { v3 }
			end
		end
	end

	return true, v
end

return CreateEditableInstancesForContext