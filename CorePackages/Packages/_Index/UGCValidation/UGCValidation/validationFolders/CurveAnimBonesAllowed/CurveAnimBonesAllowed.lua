local Package = script.Parent.Parent.Parent

local HttpService = game:GetService("HttpService")

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local APIUtil = require(Package.util.APIUtil)

local CurveAnimBonesAllowed = {
	categories = { ValidationEnums.UploadCategory.EMOTE_ANIMATION, ValidationEnums.UploadCategory.ANIMATION },
	requiredData = { ValidationEnums.SharedDataMember.consumerConfig },
	conditionalData = { ValidationEnums.SharedDataMember.curveAnimBoneData },
	expectedFailures = {},
	prereqTests = { ValidationEnums.ValidationModule.CurveAnimDataAvailable },
}
local function checkTrustedCreatorPermission(): (boolean, string?)
	local text = string.format(
		"https://itemconfiguration.%s/v1/permissions/action-allowed-for-item-type?trustedCreatorCheck=true&action=1&assetType=61",
		APIUtil.getBaseDomain()
	)

	local success, json = APIUtil.requestAndRetryGet(text)
	if not success then
		return false, "Failed to check trusted creator permission: " .. tostring(json)
	end

	local success2, result = pcall(function()
		return HttpService:JSONDecode(json)
	end)
	if not success2 then
		return false, "Failed to decode permission response"
	end

	return result.isActionAllowed == true, nil
end

function CurveAnimBonesAllowed.run(call, p)
	local validationEnv = p.consumerConfig.validationEnv

	if validationEnv == ValidationEnums.ValidationEnv.IEC then
		call:fail(ErrorSourceStrings.Keys.CurveAnim_BonesNotAllowed)
		return
	end

	if validationEnv == ValidationEnums.ValidationEnv.Backend then
		local isUserInTrustedCreatorProgram = p.consumerConfig.backendConfigs.isUserInTrustedCreatorProgram
		if not isUserInTrustedCreatorProgram then
			call:fail(ErrorSourceStrings.Keys.CurveAnim_BonesNotAllowed)
		end
		return
	end

	local success, result = checkTrustedCreatorPermission()
	if result then
		call:forceError(result)
	end
	if not success then
		call:fail(ErrorSourceStrings.Keys.CurveAnim_BonesNotAllowed)
	end
end

return CurveAnimBonesAllowed