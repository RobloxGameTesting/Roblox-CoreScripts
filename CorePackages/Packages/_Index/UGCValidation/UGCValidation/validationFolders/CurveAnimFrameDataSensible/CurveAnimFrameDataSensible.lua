local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local CurveAnimFrameDataSensible = {}

CurveAnimFrameDataSensible.categories = {
	ValidationEnums.UploadCategory.EMOTE_ANIMATION,
	ValidationEnums.UploadCategory.ANIMATION,
}
CurveAnimFrameDataSensible.requiredData = {
	ValidationEnums.SharedDataMember.curveAnimations,
	ValidationEnums.SharedDataMember.curveAnimComputedFrames,
}
CurveAnimFrameDataSensible.expectedFailures = {}
CurveAnimFrameDataSensible.prereqTests = { ValidationEnums.ValidationModule.CurveAnimDataAvailable }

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

local function validateCurveAnimClip(call, curveAnimComputedFrame)
	local fullName = curveAnimComputedFrame.animation and curveAnimComputedFrame.animation:GetFullName()
	for _, animFrame in curveAnimComputedFrame.animFrames do
		for _, cframe in animFrame do
			if not areNumbersGood(cframe:GetComponents()) then
				call:fail(
					ErrorSourceStrings.Keys.CurveAnim_InvalidNumericalData,
					{ animationName = fullName },
					curveAnimComputedFrame.animation
				)
				return
			end
		end
	end

	for _, positionMagnitudeFrame in curveAnimComputedFrame.positionMagnitudeFrames do
		for _, v in positionMagnitudeFrame do
			if not areNumbersGood(v) then
				call:fail(
					ErrorSourceStrings.Keys.CurveAnim_InvalidNumericalData,
					{ animationName = fullName },
					curveAnimComputedFrame.animation
				)
				return
			end
		end
	end
end

function CurveAnimFrameDataSensible.run(object, p)
	for _, curveAnimComputedFrame in p.curveAnimComputedFrames do
		validateCurveAnimClip(object, curveAnimComputedFrame)
	end
end

return CurveAnimFrameDataSensible