local Package = script.Parent.Parent.Parent
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local NoFACSOverrideData = {}

NoFACSOverrideData.categories = { ValidationEnums.UploadCategory.DYNAMIC_HEAD }
NoFACSOverrideData.requiredData = { ValidationEnums.SharedDataMember.rootInstance }
NoFACSOverrideData.fflag = require(Package.flags.getEngineFeatureUGCValidateCheckFacsDisableOverride)

function NoFACSOverrideData.run(call, p)
	local rootInstance = p.rootInstance
	local faceControls = rootInstance:FindFirstChildOfClass("FaceControls")

	if faceControls and faceControls:HasOverrideFACSData() then
		call:fail(ErrorSourceStrings.Keys.FaceControlsOverrideFACSNotEmpty, nil, faceControls)
	end
end

return NoFACSOverrideData