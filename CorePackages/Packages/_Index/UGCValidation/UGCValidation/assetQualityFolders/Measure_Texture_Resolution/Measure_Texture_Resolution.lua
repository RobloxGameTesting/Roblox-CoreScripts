local Package = script.Parent.Parent.Parent
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local MeasureTextureResolution = {}

MeasureTextureResolution.categories = {
	ValidationEnums.UploadCategory.FULL_BODY,
	ValidationEnums.UploadCategory.LAYERED_CLOTHING,
	ValidationEnums.UploadCategory.EYEBROW_EYELASH,
	ValidationEnums.UploadCategory.RIGID_ACCESSORY,
	ValidationEnums.UploadCategory.DYNAMIC_HEAD,
}
MeasureTextureResolution.fflag = require(Package.flags.getFFlagUGCValidateAQTextureQuality)

function MeasureTextureResolution.run(object, p)
	local measure_Texture_Resolution = p.aqsSummaryData.Measure_Texture_Resolution
	if measure_Texture_Resolution == nil then
		object:warn(ErrorSourceStrings.Keys.AQSWarn_MissingData, { measureName = "Measure_Texture_Resolution" })
		return
	end
	for textureName, v in measure_Texture_Resolution do
		if textureName ~= "measurement_score" then
			if v == nil or v.score == nil then
				object:warn(ErrorSourceStrings.Keys.AQSWarn_MissingData, { measureName = "Measure_Texture_Resolution" })
				return
			end
			if tonumber(v.score) ~= 100 then
				object:warn(ErrorSourceStrings.Keys.AQSWarn_TextureResolution, {
					textureName = textureName,
					texture_width = v.texture_width or "unknown",
					texture_height = v.texture_height or "unknown",
				})
			end
		end
	end
end

return MeasureTextureResolution