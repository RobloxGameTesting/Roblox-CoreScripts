local Package = script.Parent.Parent
local Types = require(Package.util.Types)
local Constants = require(Package.Constants)
local createIndividualBodyPartSchema = require(Package.util.createIndividualBodyPartSchema)
local createLayeredClothingSchema = require(Package.util.createLayeredClothingSchema)
local createEyebrowEyelashSchema = require(Package.util.createEyebrowEyelashSchema)
local createMeshPartAccessorySchema = require(Package.util.createMeshPartAccessorySchema)
local createMakeupSchema = require(Package.util.createMakeupSchema)
local createDynamicHeadMeshPartSchema = require(Package.util.createDynamicHeadMeshPartSchema)
local createAccessorySchema = require(Package.util.createAccessorySchema)
local createEmoteSchema = require(Package.util.createEmoteSchema)
local createAnimationSchema = require(Package.util.createAnimationSchema)
local getUploadCategory = require(Package.util.getUploadCategory)
local getFFlagUGCValidationEyebrowEyelashCategory = require(Package.flags.getFFlagUGCValidationEyebrowEyelashCategory)

local CreateExpectedSchema = {}

local function getRootInstance(allSelectedInstances) -- 1 equivalent call inferred from this helper
	for _, allSelectedInstance in allSelectedInstances do
		if allSelectedInstance.Name == Constants.FOLDER_NAMES.R15ArtistIntent then
			return allSelectedInstance
		end
	end

	return allSelectedInstances[1]
end

function CreateExpectedSchema.generateBundleSchema(items)
	local folder = {
		ClassName = "Folder",
		_children = {},
	}

	for _, item in items do
		local rootInstance = getRootInstance(item.allSelectedInstances) -- inferred equivalent call
		local uploadCategory = getUploadCategory(rootInstance, item.assetTypeEnum, nil)

		local assetSchema = CreateExpectedSchema.generateAssetSchema(uploadCategory, item.assetTypeEnum, rootInstance)

		if assetSchema.ClassName == "Folder" then
			for _, child in assetSchema._children do
				table.insert(folder._children, child)
			end
		else
			table.insert(folder._children, assetSchema)
		end
	end

	return folder
end

local function createBodyPartSchema(key)
	local entry = Constants.ASSET_TYPE_INFO[key]

	local folder = {
		ClassName = "Folder",
		_children = {},
	}

	for k in pairs(entry.subParts) do
		local individualBodyPartSchema = createIndividualBodyPartSchema(key, k)
		table.insert(folder._children, individualBodyPartSchema)
	end
	return folder
end

local functions = {
	EMOTE_ANIMATION = function(_, _)
		return createEmoteSchema()
	end,
	DYNAMIC_HEAD = function(_, _)
		return createDynamicHeadMeshPartSchema()
	end,
	TORSO_AND_LIMBS = function(p, _)
		return createBodyPartSchema(p)
	end,
	LAYERED_CLOTHING = function(assetType, _)
		if
			not getFFlagUGCValidationEyebrowEyelashCategory()
			and (assetType == Enum.AssetType.EyebrowAccessory or assetType == Enum.AssetType.EyelashAccessory)
		then
			return createEyebrowEyelashSchema(Constants.ASSET_TYPE_INFO[assetType].attachmentNames)
		end
		return createLayeredClothingSchema(Constants.ASSET_TYPE_INFO[assetType].attachmentNames)
	end,

	EYEBROW_EYELASH = function(key, _)
		return createEyebrowEyelashSchema(Constants.ASSET_TYPE_INFO[key].attachmentNames)
	end,
	RIGID_ACCESSORY = function(key, instance)
		local entry = Constants.ASSET_TYPE_INFO[key]

		if instance:FindFirstChildOfClass("MeshPart") then
			return createMeshPartAccessorySchema(entry.attachmentNames)
		end
		return createAccessorySchema(entry.attachmentNames)
	end,

	MAKEUP = function(_, _)
		return createMakeupSchema()
	end,
}

function functions.ANIMATION(p, _)
	return createAnimationSchema(p)
end

function CreateExpectedSchema.generateAssetSchema(uploadCategory: string, assetTypeEnum, rootInstance)
	return functions[uploadCategory](assetTypeEnum, rootInstance)
end

function CreateExpectedSchema.generateAnimationPackBundleSchema()
	local model = {
		ClassName = "Model",
		_children = {},
	}

	for _ in Constants.ANIMATION_ASSET_INFO do
		table.insert(model._children, {
			ClassName = "Folder",
			Name = "R15Anim",
			_ignoreDescendants = true,
		})
	end
	return model
end

return CreateExpectedSchema