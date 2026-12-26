local Package = script.Parent.Parent
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local getFFlagUGCValidateAQSRequiresOnlySummary = require(Package.flags.getFFlagUGCValidateAQSRequiresOnlySummary)

local validationFolders = Package.validationFolders
local assetQualityFolders = Package.assetQualityFolders

local ValidationModuleLoader = {}
local list = {
	ValidationEnums.SharedDataMember.aqsSummaryData,
	ValidationEnums.SharedDataMember.renderMeshesData,
	ValidationEnums.SharedDataMember.innerCagesData,
	ValidationEnums.SharedDataMember.outerCagesData,
	ValidationEnums.SharedDataMember.meshTextures,
}

local folders = {}
for _, key in ValidationEnums.ValidationModule do
	folders[key] = validationFolders
end
for _, key in ValidationEnums.AssetQualityCheck do
	folders[key] = assetQualityFolders
end

local dict = {}
for k, validationEnum in ValidationEnums do
	dict[k] = {}
	if typeof(validationEnum) == "table" then
		for k2, _ in validationEnum do
			dict[k][k2] = true
		end
	end
end

local function tableOnlyHasExistingEnums(childName: string, items, key: string)
	if typeof(items) ~= "table" then
		error(`Invalid config option {key} inside of {childName} - expected to be table`)
	end

	for _, item in items do
		if not dict[key][item] then
			error(`Invalid config option {item} in {key} inside of {childName}`)
		end
	end
end

local function defaultFlagCheck(): boolean
	return true
end

local function defaultShadowCheck(): boolean
	return false
end

local allModules = {}

for childName, folder in folders do
	local child = folder:FindFirstChild(childName)
	if child == nil then
		error(`{childName} validation folder is missing from {folder.Name}`)
	end

	local moduleScript = child:FindFirstChild(childName)
	if moduleScript == nil or not moduleScript:IsA("ModuleScript") then
		error(`{childName}.lua validation file is missing from {folder.Name}/{childName}`)
	end

	local module = require(moduleScript)

	for k, _ in module do
		if typeof(k) ~= "string" then
			error(`{childName}.lua contains non-string key {tostring(k)}`)
		elseif not dict.ValidationConfig[k] then
			error(
				`{childName}.lua contains unexpected member {k}. Check for typos or add an extra ValidationEnums.ValidationConfig`
			)
		end
	end

	module.fflag = module.fflag or defaultFlagCheck
	module.shadowFlag = module.shadowFlag or defaultShadowCheck
	module.categories = module.categories or {}
	module.requiredData = module.requiredData or {}
	module.conditionalData = module.conditionalData or {}
	module.prereqTests = module.prereqTests or {}
	module.expectedFailures = module.expectedFailures or {}
	module.knownAqsUserErrors = module.knownAqsUserErrors or {}

	module.isAssetQualityModule = folder == assetQualityFolders

	if module.isAssetQualityModule then
		local list2
		if getFFlagUGCValidateAQSRequiresOnlySummary() then
			list2 = { ValidationEnums.SharedDataMember.aqsSummaryData }
		else
			list2 = list
		end

		for _, item in list2 do
			if not table.find(module.requiredData, item) then
				table.insert(module.requiredData, item)
			end
		end
	end

	if module.run == nil or typeof(module.run) ~= "function" then
		error(`Missing module run function in {childName}`)
	end

	setmetatable(module, {
		__index = function(self, key)
			error(`Invalid ValidationConfig {key} used on the module {childName}`)
		end,
	})

	if typeof(module.fflag) ~= "function" or typeof(module.fflag()) ~= "boolean" then
		error(`Invalid FFlag config in {childName}`)
	end
	if typeof(module.shadowFlag) ~= "function" or typeof(module.shadowFlag()) ~= "boolean" then
		error(`Invalid shadowFlag config in {childName}`)
	end

	tableOnlyHasExistingEnums(childName, module.categories, "UploadCategory")
	tableOnlyHasExistingEnums(childName, module.requiredData, "SharedDataMember")
	tableOnlyHasExistingEnums(childName, module.conditionalData, "SharedDataMember")
	tableOnlyHasExistingEnums(childName, module.prereqTests, "ValidationModule")

	allModules[childName] = module
end

ValidationModuleLoader.allModules = allModules

function ValidationModuleLoader.getValidationModule(key: string)
	if allModules[key] == nil then
		error(`{key} does not exist in the preload table.`)
	end

	return allModules[key]
end

return ValidationModuleLoader