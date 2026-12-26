local UGCValidationService = game:GetService("UGCValidationService")

local Package = script.Parent.Parent

local Analytics = require(Package.Analytics)
local ConstantsInterface = require(Package.ConstantsInterface)
local Constants = require(Package.Constants)

local Types = require(Package.util.Types)
local pcallDeferred = require(Package.util.pcallDeferred)
local getEditableMeshFromContext = require(Package.util.getEditableMeshFromContext)

local getFFlagUGCValidationEyebrowEyelashSupport = require(Package.flags.getFFlagUGCValidationEyebrowEyelashSupport)

local function validateSkinningTransfer(instance, p)
	local assetTypeEnum = p.assetTypeEnum

	local success, result = pcallDeferred(function()
		local editableMesh, v = getEditableMeshFromContext(instance, "MeshId", p)
		if not editableMesh then
			error("Failed to retrieve MeshContent")
		end
		return UGCValidationService:GetEditableMeshSkinningTransferJointsInfo(v)
	end, p)

	if not success then
		Analytics.reportFailure(Analytics.ErrorType.validateSkinningTransfer_FailedToExecute, nil, p)

		return false, { string.format(
				"Failed to execute skinning transfer check for '%s'. Make sure the mesh exists and try again.",
				instance:GetFullName()
			) }
	end

	local hasKey = next(result) ~= nil
	if hasKey then
		local keys = {}
		for key in result do
			table.insert(keys, key)
		end
		local text = table.concat(keys, ", ")

		if ConstantsInterface.isBodyPart(assetTypeEnum) then
			Analytics.reportFailure(
				Analytics.ErrorType.validateSkinningTransfer_BodyPartsWithSpecialJoints,
				nil,
				p
			)

			return false, { string.format(
					"Invalid joints [%s] found in body mesh '%s'. Please remove the joints and try again.",
					text,
					instance:GetFullName()
				) }
		end

		local wrapLayer = instance:FindFirstChildOfClass("WrapLayer")
		assert(wrapLayer, "MeshPart isn't a body part, so it must be an accessory with a WrapLayer")
		if wrapLayer.AutoSkin ~= Enum.WrapLayerAutoSkin.EnabledOverride then
			Analytics.reportFailure(
				Analytics.ErrorType.validateSkinningTransfer_SkinningTransferOverride,
				nil,
				p
			)

			return false, { string.format(
					"Skinning Transfer joints [%s] found in '%s'. WrapLayer.AutoSkin must be set to EnabledOverride when joints are present.",
					text,
					instance:GetFullName()
				) }
		end
	end

	if
		getFFlagUGCValidationEyebrowEyelashSupport()
		and not hasKey
		and Constants.SkinningTransferRequiredTypes[assetTypeEnum]
	then
		Analytics.reportFailure(
			Analytics.ErrorType.validateSkinningTransfer_RequiredAssetTypes,
			nil,
			p
		)

		return false, { string.format(
				"No Skinning Transfer joints found in '%s'. Accessories of type %s are required to use Skinning Transfer with RBX_Leader and RBX_Follower joints.",
				instance:GetFullName(),
				assetTypeEnum.Name
			) }
	end

	for k, v in result do
		if not v then
			Analytics.reportFailure(Analytics.ErrorType.validateSkinningTransfer_Weights, nil, p)

			return false, { string.format(
					"Vert(s) in mesh '%s' are only partially weighted to joint %s. Vert(s) must be fully weighted to this joint.",
					instance:GetFullName(),
					k
				) }
		end
	end

	return true
end

return validateSkinningTransfer