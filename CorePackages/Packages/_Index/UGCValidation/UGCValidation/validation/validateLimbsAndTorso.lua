local Package = script.Parent.Parent

local Analytics = require(Package.Analytics)
local Constants = require(Package.Constants)

local validateMeshPartBodyPart = require(Package.validation.validateMeshPartBodyPart)
local validateTags = require(Package.validation.validateTags)

local FailureReasonsAccumulator = require(Package.util.FailureReasonsAccumulator)
local createLimbsAndTorsoSchema = require(Package.util.createLimbsAndTorsoSchema)
local Types = require(Package.util.Types)

local function getInstance(instances, name: string) -- 3 equivalent calls inferred from this helper
	for _, instance in pairs(instances) do
		if instance.Name == name then
			return instance
		end
	end
	return nil
end

local function areTopLevelFoldersCorrect(instances, list): boolean
	if #instances ~= #list then
		return false
	end
	for _, name in list do
		local instance = getInstance(instances, name) -- inferred equivalent call
		if not instance or instance.ClassName ~= "Folder" then
			return false
		end
	end
	return true
end

local function getFullNameWithoutRootFolder(descendant, name: string): string -- 1 equivalent call inferred from this helper
	local fullName = descendant:GetFullName()
	local start, finish = string.find(fullName, name .. "%.")
	assert(start and finish)
	return string.sub(fullName, finish + 1, #fullName)
end

local function compareFolderInfo(items, items2, data)
	local failureReasonsAccumulator = FailureReasonsAccumulator.new()

	for k, item in items do
		if items2[k] == nil or items2[k] ~= item then
			Analytics.reportFailure(
				Analytics.ErrorType.validateLimbsAndTorso_FolderInfoMismatch,
				nil,
				data
			)
			failureReasonsAccumulator:updateReasons(false, {
				`Attribute {k} has different values in different children folders. You need to use the same value in all folders.`,
			})
		end
	end
	return failureReasonsAccumulator:getFinalResults()
end

local function validateFolderAssetIdsMatch(instances, list, data)
	if #list == 1 then
		return true
	end

	local foundItems
	local failureReasonsAccumulator = FailureReasonsAccumulator.new()

	for _, name in list do
		if name ~= Constants.FOLDER_NAMES.R6 then
			local instance = getInstance(instances, name) -- inferred equivalent call
			assert(instance)

			local items = {}

			for _, descendant in instance:GetDescendants() do
				local contentIdField = Constants.CONTENT_ID_FIELDS[descendant.ClassName]
				if contentIdField then
					for _, v in contentIdField do
						items[getFullNameWithoutRootFolder(descendant, name) .. "." .. v] = descendant[v] -- inferred equivalent call
					end
				end
			end

			if foundItems then
				failureReasonsAccumulator:updateReasons(compareFolderInfo(foundItems, items, data))
				failureReasonsAccumulator:updateReasons(compareFolderInfo(items, foundItems, data))
			else
				foundItems = items
			end
		end
	end

	return failureReasonsAccumulator:getFinalResults()
end

local function validateR6Folder(instance, assetTypeEnum, data)
	local failureReasonsAccumulator = FailureReasonsAccumulator.new()

	if #instance:GetChildren() > 0 then
		Analytics.reportFailure(Analytics.ErrorType.validateLimbsAndTorso_R6FolderHasChildren, nil, data)
		failureReasonsAccumulator:updateReasons(false, { string.format(
				"Deprecated R6 folder for '%s' should be empty. You need to clear that folder and try again.",
				assetTypeEnum.Name
			) })
	end

	failureReasonsAccumulator:updateReasons(validateTags(instance, data))

	return failureReasonsAccumulator:getFinalResults()
end

local function validateLimbsAndTorso(data)
	assert(data.instances ~= nil, "instances required in validationContext for validateLimbsAndTorso")
	local instances = data.instances

	assert(data.assetTypeEnum ~= nil, "assetTypeEnum required in validationContext for validateLimbsAndTorso")

	local requireAllFolders = data.requireAllFolders
	local assetTypeEnum = data.assetTypeEnum

	local list = { Constants.FOLDER_NAMES.R15ArtistIntent }
	if requireAllFolders then
		table.insert(list, Constants.FOLDER_NAMES.R15Fixed)
		table.insert(list, Constants.FOLDER_NAMES.R6)
	end

	if not areTopLevelFoldersCorrect(instances, list) then
		Analytics.reportFailure(Analytics.ErrorType.validateLimbsAndTorso_TopLevelFolders, nil, data)

		return false, {
			"Incorrect hierarchy for asset with the following missing folders: " .. table.concat(list, ", "),
		}
	end

	for _, name in list do
		local instance = getInstance(instances, name) -- inferred equivalent call
		local v, v2

		if name == Constants.FOLDER_NAMES.R6 then
			v, v2 = validateR6Folder(instance, assetTypeEnum, data)
		else
			v, v2 = validateMeshPartBodyPart(
				instance,
				createLimbsAndTorsoSchema(assetTypeEnum, name, data),
				data
			)
		end
		if not v then
			return v, v2
		end
	end

	return validateFolderAssetIdsMatch(instances, list, data)
end

return validateLimbsAndTorso