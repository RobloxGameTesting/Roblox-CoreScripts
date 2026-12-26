local Package = script.Parent.Parent.Parent
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local UGCValidationService = game:GetService("UGCValidationService")
local defineFastInt = game:DefineFastInt("UGCValidationMinimumHeadSizePercentAcrossFacs", 95)
local defineFastInt2 = game:DefineFastInt("UGCValidationMaximumHeadSizePercentAcrossFacs", 120)

local FacsHeadConsistency = {}

FacsHeadConsistency.fflag = require(Package.flags.getEngineFeatureEngineUGCValidateMinMaxMeshSizeAcrossAllFacs)
FacsHeadConsistency.categories = { ValidationEnums.UploadCategory.DYNAMIC_HEAD }
FacsHeadConsistency.requiredData = { ValidationEnums.SharedDataMember.renderMeshesData }
FacsHeadConsistency.expectedFailures = { "Asset_EF_HeadWithExpandingFacs", "Asset_EF_HeadWithShrinkingFacs" }

function FacsHeadConsistency.run(call, p)
	local head = p.renderMeshesData.Head

	local v, v2 = unpack(UGCValidationService:GetMinAndMaxMeshSizeAcrossAllFacs(head.editable))

	local vector = 100 * v / head.originalSize
	local modPercent = math.floor(math.min(vector.X, vector.Y, vector.Z))
	if modPercent < defineFastInt then
		call:fail(ErrorSourceStrings.Keys.FacsShrinksHead, { modPercent = modPercent })
	end

	local vector_2 = 100 * v2 / head.originalSize
	local modPercent2 = math.ceil(math.max(vector_2.X, vector_2.Y, vector_2.Z))
	if modPercent2 > defineFastInt2 then
		call:fail(ErrorSourceStrings.Keys.FacsExpandsHead, { modPercent = modPercent2 })
	end
end

return FacsHeadConsistency