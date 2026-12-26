local Package = script.Parent.Parent.Parent
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local MeasureTextureComplexity = {}

MeasureTextureComplexity.categories = {
	ValidationEnums.UploadCategory.FULL_BODY,
	ValidationEnums.UploadCategory.LAYERED_CLOTHING,
	ValidationEnums.UploadCategory.EYEBROW_EYELASH,
	ValidationEnums.UploadCategory.RIGID_ACCESSORY,
	ValidationEnums.UploadCategory.DYNAMIC_HEAD,
}
MeasureTextureComplexity.fflag = require(Package.flags.getFFlagUGCValidateAQTextureQuality)

function MeasureTextureComplexity.run(object, p)
	local measure_Texture_Complexity = p.aqsSummaryData.Measure_Texture_Complexity
	if measure_Texture_Complexity == nil then
		object:warn(ErrorSourceStrings.Keys.AQSWarn_MissingData, { measureName = "Measure_Texture_Complexity" })
		return
	end
	for textureName, v in measure_Texture_Complexity do
		if textureName ~= "measurement_score" then
			if v == nil or v.score == nil then
				object:warn(ErrorSourceStrings.Keys.AQSWarn_MissingData, { measureName = "Measure_Texture_Complexity" })
				return
			end
			if tonumber(v.score) ~= 100 then
				object:warn(ErrorSourceStrings.Keys.AQSWarn_TextureComplexity, {
					textureName = textureName,
				})
			end
		end
	end
end

return MeasureTextureComplexity