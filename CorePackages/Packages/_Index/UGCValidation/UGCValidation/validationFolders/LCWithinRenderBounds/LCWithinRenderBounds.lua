local UGCValidationService = game:GetService("UGCValidationService")

local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local getEngineFeatureEngineUGCValidationLCOOB = require(Package.flags.getEngineFeatureEngineUGCValidationLCOOB)

local LCWithinRenderBounds = {}

LCWithinRenderBounds.categories = {
	ValidationEnums.UploadCategory.LAYERED_CLOTHING,
	ValidationEnums.UploadCategory.EYEBROW_EYELASH,
}
LCWithinRenderBounds.requiredData = {}
LCWithinRenderBounds.expectedFailures = {}

function LCWithinRenderBounds.run(call, p)
	if p.consumerConfig.consumerEnv == "IEC" then
		return
	end

	local rootInstance = p.rootInstance

	if not getEngineFeatureEngineUGCValidationLCOOB() then
		call:fail(ErrorSourceStrings.Keys.LCWithinRenderBounds_EngineFeatureDisabled, {
			accessoryName = rootInstance.Name,
		})
		return
	end
	local handle = rootInstance:FindFirstChild("Handle")
	if not handle then
		call:fail(ErrorSourceStrings.Keys.LCWithinRenderBounds_NoHandle, {
			accessoryName = rootInstance.Name,
		})
		return
	end

	local wrapLayer = handle:FindFirstChildWhichIsA("WrapLayer")
	if not wrapLayer then
		call:fail(ErrorSourceStrings.Keys.LCWithinRenderBounds_NoWrapLayer, {
			accessoryName = rootInstance.Name,
		})
		return
	end

	if wrapLayer.MaxSize ~= Vector3.zero then
		call:fail(ErrorSourceStrings.Keys.LCWithinRenderBounds_NonZeroMaxSize, {})
		return
	end
	if wrapLayer.Offset ~= Vector3.zero then
		call:fail(ErrorSourceStrings.Keys.LCWithinRenderBounds_NonZeroOffset, {})
		return
	end

	local isDeformedLayeredClothingOutOfRenderBounds = UGCValidationService:IsDeformedLayeredClothingOutOfRenderBounds(rootInstance)

	if isDeformedLayeredClothingOutOfRenderBounds then
		call:fail(ErrorSourceStrings.Keys.LCWithinRenderBounds_OutOfBounds, {
			accessoryName = rootInstance.Name,
		})
	end
end

return LCWithinRenderBounds