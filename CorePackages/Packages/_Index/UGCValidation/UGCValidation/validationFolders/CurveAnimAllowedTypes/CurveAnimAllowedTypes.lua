local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local getFFlagUGCValidateAddObjectValueToAcceptableTypes = require(Package.flags.getFFlagUGCValidateAddObjectValueToAcceptableTypes)

local CurveAnimAllowedTypes = {}

CurveAnimAllowedTypes.categories = {
	ValidationEnums.UploadCategory.EMOTE_ANIMATION,
	ValidationEnums.UploadCategory.ANIMATION,
}
CurveAnimAllowedTypes.requiredData = { ValidationEnums.SharedDataMember.curveAnimations }
CurveAnimAllowedTypes.expectedFailures = {}
CurveAnimAllowedTypes.prereqTests = { ValidationEnums.ValidationModule.CurveAnimDataAvailable }

local classNames = {
	"MarkerCurve",
	"AnimationRigData",
	"Folder",
	"Vector3Curve",
	"EulerRotationCurve",
	"FloatCurve",
}

if getFFlagUGCValidateAddObjectValueToAcceptableTypes() then
	table.insert(classNames, "ObjectValue")
end

function CurveAnimAllowedTypes.run(call, p)
	for _, curveAnimation in p.curveAnimations do
		for _, descendant in curveAnimation:GetDescendants() do
			local found = false
			for _, className in classNames do
				if descendant:IsA(className) then
					found = true
					break
				end
			end

			if not found then
				call:fail(ErrorSourceStrings.Keys.CurveAnim_InvalidInstanceTypes, {
					allowedTypes = table.concat(classNames, ", "),
				})
				return
			end
		end
	end
end

return CurveAnimAllowedTypes