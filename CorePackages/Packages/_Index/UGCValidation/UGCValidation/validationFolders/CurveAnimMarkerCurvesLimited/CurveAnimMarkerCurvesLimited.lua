local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local getFIntUGCValidateMaxTotalMarkerCurves = require(Package.flags.getFIntUGCValidateMaxTotalMarkerCurves)
local CurveAnimMarkerCurvesLimited = {}

CurveAnimMarkerCurvesLimited.categories = {
	ValidationEnums.UploadCategory.EMOTE_ANIMATION,
	ValidationEnums.UploadCategory.ANIMATION,
}
CurveAnimMarkerCurvesLimited.requiredData = { ValidationEnums.SharedDataMember.curveAnimations }
CurveAnimMarkerCurvesLimited.expectedFailures = {}
CurveAnimMarkerCurvesLimited.prereqTests = { ValidationEnums.ValidationModule.CurveAnimDataAvailable }

function CurveAnimMarkerCurvesLimited.run(call, p)
	local fIntUGCValidateMaxTotalMarkerCurves = getFIntUGCValidateMaxTotalMarkerCurves()

	for _, curveAnimation in p.curveAnimations do
		local count = 0
		for _, markerCurve in curveAnimation:GetDescendants() do
			if markerCurve:IsA("MarkerCurve") then
				count += 1
				if count > fIntUGCValidateMaxTotalMarkerCurves then
					call:fail(ErrorSourceStrings.Keys.CurveAnim_TooManyMarkerCurves, {
						maxAllowed = tostring(fIntUGCValidateMaxTotalMarkerCurves),
					})
					return
				end
			end
		end
	end
end

return CurveAnimMarkerCurvesLimited