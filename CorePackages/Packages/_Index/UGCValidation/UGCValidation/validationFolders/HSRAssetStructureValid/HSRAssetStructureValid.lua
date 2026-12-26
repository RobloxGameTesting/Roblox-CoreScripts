local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local HSRAssetStructureValid = {}

HSRAssetStructureValid.categories = {
	ValidationEnums.UploadCategory.TORSO_AND_LIMBS,
	ValidationEnums.UploadCategory.DYNAMIC_HEAD,
	ValidationEnums.UploadCategory.LAYERED_CLOTHING,
	ValidationEnums.UploadCategory.EYEBROW_EYELASH,
}
HSRAssetStructureValid.requiredData = { ValidationEnums.SharedDataMember.rootInstance }
HSRAssetStructureValid.expectedFailures = {}

function HSRAssetStructureValid.run(call, p)
	if p.consumerConfig.consumerEnv == ValidationEnums.ConsumerEnv.IEC or p.consumerConfig.source == "AutoSetup" then
		return
	end

	local rootInstance = p.rootInstance

	local descendants = rootInstance:GetDescendants()
	table.insert(descendants, rootInstance)

	for _, baseWrap in descendants do
		if baseWrap:IsA("BaseWrap") and not baseWrap:IsHSRReady() then
			call:fail(ErrorSourceStrings.Keys.HSRDataNotReady, {
				InstancePath = baseWrap:GetFullName(),
			})
		end
	end
end

return HSRAssetStructureValid