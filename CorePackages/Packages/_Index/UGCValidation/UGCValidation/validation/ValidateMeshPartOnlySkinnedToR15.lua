local Package = script.Parent.Parent

local UGCValidationService = game:GetService("UGCValidationService")
local Analytics = require(Package.Analytics)

local util = Package.util
local Constants = require(Package.Constants)
local Types = require(util.Types)
local pcallDeferred = require(util.pcallDeferred)
local getEditableMeshFromContext = require(Package.util.getEditableMeshFromContext)

local getEngineFeatureEngineUGCValidationConsolidateAccessorySkinning = require(Package.flags.getEngineFeatureEngineUGCValidationConsolidateAccessorySkinning)
local getFFlagUGCValidationEnableR15plusSkinning = require(Package.flags.getFFlagUGCValidationEnableR15plusSkinning)

local ValidateMeshPartOnlySkinnedToR15 = {}

function ValidateMeshPartOnlySkinnedToR15.validateMeshPart(child, p)
	if
		getEngineFeatureEngineUGCValidationConsolidateAccessorySkinning()
		and getFFlagUGCValidationEnableR15plusSkinning()
	then
		error(
			"ValidateMeshPartOnlySkinnedToR15 is deprecated. Use RigidSkinnedToSchema / LCSkinnedToSchema / BodySkinnedToSchema instead."
		)
	end

	local editableMesh, v = getEditableMeshFromContext(child, "MeshId", p)

	if not editableMesh then
		Analytics.reportFailure(
			Analytics.ErrorType.validateBodyPartVertsSkinnedToR15_FailedToFetchSkinning,
			nil,
			p
		)
		return false, { `Could not get editable mesh data for {child}. Please retry later or make a bug report.` }
	end

	local success, result = pcallDeferred(function()
		return { UGCValidationService:GetSkinnedJointNamesFromEditableMesh(v) }
	end, p)

	if not success then
		Analytics.reportFailure(
			Analytics.ErrorType.validateBodyPartVertsSkinnedToR15_FailedToFetchSkinning,
			nil,
			p
		)
		return false, { `Could not get skinning data for {child}. Please retry later or make a bug report.` }
	end

	for _, v2 in result do
		if Constants.R15_STANDARD_JOINT_NAMES[v2] == nil then
			Analytics.reportFailure(
				Analytics.ErrorType.validateBodyPartVertsSkinnedToR15_BodyIsSkinnedToFakeJoints,
				nil,
				p
			)

			return
				false,
				{ `{child} is skinned to a non-standard joint {v2}. This part may only be skinned to standard R15 joints.` }
		end
	end

	return true
end

function ValidateMeshPartOnlySkinnedToR15.validateBodyParts(instance, p)
	if
		getEngineFeatureEngineUGCValidationConsolidateAccessorySkinning()
		and getFFlagUGCValidationEnableR15plusSkinning()
	then
		error(
			"ValidateMeshPartOnlySkinnedToR15 is deprecated. Use RigidSkinnedToSchema / LCSkinnedToSchema / BodySkinnedToSchema instead."
		)
	end

	for _, childName in Constants.R15_BODY_PARTS do
		local child = instance:FindFirstChild(childName)

		if child then
			local v, v2 = ValidateMeshPartOnlySkinnedToR15.validateMeshPart(child, p)
			if not v then
				return v, v2
			end
		end
	end

	return true
end

return ValidateMeshPartOnlySkinnedToR15