local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local GetFStringUGCValidationMaxAnimationLength = require(Package.flags.GetFStringUGCValidationMaxAnimationLength)
local GetFStringUGCValidateFrameDeltaKeyTimeTol = require(Package.flags.GetFStringUGCValidateFrameDeltaKeyTimeTol)
local getFIntUGCValidateMaxAnimationFPS = require(Package.flags.getFIntUGCValidateMaxAnimationFPS)
local getFIntUGCValidateMaxMarkerCurveValueLength = require(Package.flags.getFIntUGCValidateMaxMarkerCurveValueLength)
local getFIntUGCValidateMaxTotalInternalMarkers = require(Package.flags.getFIntUGCValidateMaxTotalInternalMarkers)
local CurveAnimNumericalDataValid = {}

CurveAnimNumericalDataValid.categories = {
	ValidationEnums.UploadCategory.EMOTE_ANIMATION,
	ValidationEnums.UploadCategory.ANIMATION,
}
CurveAnimNumericalDataValid.requiredData = { ValidationEnums.SharedDataMember.curveAnimations }
CurveAnimNumericalDataValid.expectedFailures = {}
CurveAnimNumericalDataValid.prereqTests = { ValidationEnums.ValidationModule.CurveAnimDataAvailable }

local function areNumbersGood(...): boolean
	local function isNaN(p: number): boolean -- 1 equivalent call inferred from this helper
		return p ~= p
	end

	local function isInfinite(p: number): boolean -- 1 equivalent call inferred from this helper
		return p == math.huge or p == -math.huge
	end

	for _, v in { ... } do
		if isNaN(v) then -- inferred equivalent call
			return false
		elseif isInfinite(v) then -- inferred equivalent call
			return false
		end
	end
	return true
end

function CurveAnimNumericalDataValid.run(call, p)
	local interval = 1 / getFIntUGCValidateMaxAnimationFPS()
	local product = interval * GetFStringUGCValidateFrameDeltaKeyTimeTol.asNumber()
	local maxAllowed = math.ceil(1 / product * GetFStringUGCValidationMaxAnimationLength.asNumber())

	for _, curveAnimation in p.curveAnimations do
		for _, descendant in curveAnimation:GetDescendants() do
			if descendant:IsA("MarkerCurve") then
				local markers = descendant:GetMarkers()
				local maxAllowed2 = math.min(getFIntUGCValidateMaxTotalInternalMarkers(), maxAllowed)
				if maxAllowed2 < #markers then
					call:fail(ErrorSourceStrings.Keys.CurveAnim_TooManyMarkers, {
						count = tostring(#markers),
						maxAllowed = tostring(maxAllowed2),
					})
					return
				end

				for _, marker in markers do
					if
						not marker.Time
						or not areNumbersGood(marker.Time)
						or not marker.Value
						or #marker.Value > getFIntUGCValidateMaxMarkerCurveValueLength()
					then
						call:fail(ErrorSourceStrings.Keys.CurveAnim_InvalidMarkerData)
						return
					end
				end
			elseif descendant:IsA("FloatCurve") then
				local keys = descendant:GetKeys()
				if maxAllowed < #keys then
					call:fail(ErrorSourceStrings.Keys.CurveAnim_TooManyKeys, {
						maxAllowed = tostring(maxAllowed),
					})
					return
				end

				local time

				for _, key in keys do
					if not (key.Time and areNumbersGood(key.Time) and key.Value and areNumbersGood(key.Value)) then
						call:fail(ErrorSourceStrings.Keys.CurveAnim_InvalidCurveData)
						return
					end

					if time then
						if time + product > key.Time then
							local name = if descendant.Parent.Parent then descendant.Parent.Parent.Name else "-"
							call:fail(ErrorSourceStrings.Keys.CurveAnim_KeysTooClose, {
								curvePath = `{name}.{descendant.Parent.Name}.{descendant.Name}`,
								maxFPS = tostring(getFIntUGCValidateMaxAnimationFPS()),
							})
							return
						end
					elseif key.Time < 0 then
						local name = if descendant.Parent.Parent then descendant.Parent.Parent.Name else "-"
						call:fail(ErrorSourceStrings.Keys.CurveAnim_NegativeKeyTime, {
							curvePath = `{name}.{descendant.Parent.Name}.{descendant.Name}`,
						})
						return
					end
					time = key.Time
				end
			end
		end
	end
end

return CurveAnimNumericalDataValid