local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local CurveAnimNoScripts = {}

CurveAnimNoScripts.categories = {
	ValidationEnums.UploadCategory.EMOTE_ANIMATION,
	ValidationEnums.UploadCategory.ANIMATION,
}
CurveAnimNoScripts.requiredData = { ValidationEnums.SharedDataMember.curveAnimations }
CurveAnimNoScripts.expectedFailures = {}
CurveAnimNoScripts.prereqTests = { ValidationEnums.ValidationModule.CurveAnimDataAvailable }

function CurveAnimNoScripts.run(call, p)
	for _, curveAnimation in p.curveAnimations do
		for _, Script in curveAnimation:GetDescendants() do
			if Script:IsA("Script") or Script:IsA("ModuleScript") then
				call:fail(ErrorSourceStrings.Keys.CurveAnim_ContainsScripts)
				return
			end
		end
	end
end

return CurveAnimNoScripts