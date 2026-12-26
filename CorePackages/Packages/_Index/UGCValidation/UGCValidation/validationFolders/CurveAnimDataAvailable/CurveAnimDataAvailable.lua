local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local FetchAllDesiredData = require(Package.validationSystem.dataFetchModules.FetchAllDesiredData)

local CurveAnimDataAvailable = {}

CurveAnimDataAvailable.categories = {
	ValidationEnums.UploadCategory.EMOTE_ANIMATION,
	ValidationEnums.UploadCategory.ANIMATION,
}
CurveAnimDataAvailable.requiredData = {}
CurveAnimDataAvailable.expectedFailures = {}

function CurveAnimDataAvailable.run(call, p)
	local curveAnimations = p.curveAnimations
	if not curveAnimations or curveAnimations == FetchAllDesiredData.DATA_FETCH_FAILURE then
		call:fail(ErrorSourceStrings.Keys.CurveAnim_FetchFailed)
		return
	end

	if #curveAnimations == 0 then
		call:fail(ErrorSourceStrings.Keys.CurveAnim_NotCurveAnimation)
		return
	end

	local curveAnimComputedFrames = p.curveAnimComputedFrames
	if not curveAnimComputedFrames or curveAnimComputedFrames == FetchAllDesiredData.DATA_FETCH_FAILURE then
		call:fail(ErrorSourceStrings.Keys.CurveAnim_FetchFailed)
	end
end

return CurveAnimDataAvailable