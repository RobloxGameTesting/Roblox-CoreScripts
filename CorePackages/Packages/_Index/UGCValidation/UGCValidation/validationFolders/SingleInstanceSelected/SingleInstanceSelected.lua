local Package = script.Parent.Parent.Parent
local Constants = require(Package.Constants)
local Types = require(Package.util.Types)
local SingleInstanceSelected = {}

local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local getEngineFeatureEngineUGCValidateInstanceTreesEquivalent = require(Package.flags.getEngineFeatureEngineUGCValidateInstanceTreesEquivalent)

local UGCValidationService = game:GetService("UGCValidationService")

SingleInstanceSelected.categories = Constants.AllAssetUploadCategories
SingleInstanceSelected.requiredData = {
	ValidationEnums.SharedDataMember.entrypointInput,
	ValidationEnums.SharedDataMember.consumerConfig,
	ValidationEnums.SharedDataMember.uploadEnum,
}

local function deepEquals(r15ArtistIntent, r15Fixed, consumerEnv) -- 1 equivalent call inferred from this helper
	if
		getEngineFeatureEngineUGCValidateInstanceTreesEquivalent()
		and consumerEnv == ValidationEnums.ConsumerEnv.Backend
	then
		return UGCValidationService:AreInstanceTreesEquivalent(r15ArtistIntent, r15Fixed)
	end
	return true
end

local function getFoldersMapping(entrypointInput)
	local nameSet = {
		R15ArtistIntent = true,
		R15Fixed = true,
		R6 = true,
	}
	local foldersByName = {}

	for _, folder in entrypointInput do
		if folder:IsA("Folder") and nameSet[folder.Name] then
			foldersByName[folder.Name] = folder
		end
	end

	return foldersByName
end

function SingleInstanceSelected.run(call, data)
	local entrypointInput = data.entrypointInput
	local consumerConfig = data.consumerConfig
	local assetType = data.uploadEnum.assetType

	if Constants.AssetUploadsWithFolderStructure[assetType] and consumerConfig.enforceR15FolderStructure then
		if #entrypointInput ~= 3 then
			call:fail(ErrorSourceStrings.Keys.FolderStructureMismatch)
			return
		end

		local foldersMapping = getFoldersMapping(entrypointInput)

		if
			not foldersMapping.R15ArtistIntent
			or not foldersMapping.R15Fixed
			or not foldersMapping.R6
			or #foldersMapping.R6:GetChildren() ~= 0
			or not deepEquals(foldersMapping.R15ArtistIntent, foldersMapping.R15Fixed, consumerConfig.consumerEnv) -- inferred equivalent call
		then
			call:fail(ErrorSourceStrings.Keys.FolderStructureMismatch)
		end
		return
	end

	if #entrypointInput ~= 1 then
		call:fail(ErrorSourceStrings.Keys.SelectionCountNotOne)
	end
end

return SingleInstanceSelected