local Package = script.Parent.Parent.Parent

local Constants = require(Package.Constants)
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local getEngineFeatureEngineUGCValidateInstanceTreesEquivalent = require(Package.flags.getEngineFeatureEngineUGCValidateInstanceTreesEquivalent)

local ArchivableRequired = {}

ArchivableRequired.categories = Constants.AllUploadCategories
ArchivableRequired.requiredData = { ValidationEnums.SharedDataMember.entrypointInput }

ArchivableRequired.fflag = getEngineFeatureEngineUGCValidateInstanceTreesEquivalent

local function collectAllInstances(entrypointInput)
	local allInstances = {}
	for _, allSelectedInstance in entrypointInput do
		local allSelectedInstances = {}
		if typeof(allSelectedInstance) == "Instance" then
			table.insert(allSelectedInstances, allSelectedInstance)
		elseif typeof(allSelectedInstance) == "table" and allSelectedInstance.allSelectedInstances ~= nil then
			allSelectedInstances = allSelectedInstance.allSelectedInstances
		end

		for _, allSelectedInstance2 in allSelectedInstances do
			table.insert(allInstances, allSelectedInstance2)
			for _, descendant in allSelectedInstance2:GetDescendants() do
				table.insert(allInstances, descendant)
			end
		end
	end

	return allInstances
end

function ArchivableRequired.run(call, p)
	for _, allInstance in collectAllInstances(p.entrypointInput) do
		if allInstance.Archivable == false then
			call:fail(ErrorSourceStrings.Keys.PropertyValueInvalid, {
				PropertyName = "Archivable",
				InstancePath = allInstance:GetFullName(),
				ComparisonMethod = Constants.COMPARISON_METHODS.EXACT_EQ,
				ExpectedValue = "true",
			})
		end
	end
end

return ArchivableRequired