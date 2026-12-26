local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local buildStaticCurveAnimationSchema = require(Package.util.buildStaticCurveAnimationSchema)
local validateInstanceTreeAgainstSchema = require(Package.util.validateInstanceTreeAgainstSchema)
local CurveAnimationHierarchyUtils = require(Package.util.CurveAnimationHierarchyUtils)

local getFFlagUGCValidateCurveAnimStrictSchema = require(Package.flags.getFFlagUGCValidateCurveAnimStrictSchema)

local CurveAnimStrictSchema = {}

CurveAnimStrictSchema.categories = {
	ValidationEnums.UploadCategory.EMOTE_ANIMATION,
	ValidationEnums.UploadCategory.ANIMATION,
}
CurveAnimStrictSchema.requiredData = { ValidationEnums.SharedDataMember.curveAnimations }
CurveAnimStrictSchema.fflag = getFFlagUGCValidateCurveAnimStrictSchema
CurveAnimStrictSchema.expectedFailures = {}
CurveAnimStrictSchema.prereqTests = { ValidationEnums.ValidationModule.CurveAnimDataAvailable }

local function validateNoBodyPartDuplicates(curveAnimation, call)
	local nameSet = {}
	for _, folder in curveAnimation:GetDescendants() do
		if folder:IsA("Folder") and CurveAnimationHierarchyUtils.isBodyPartFolderNameValid(folder.Name) then
			if nameSet[folder.Name] then
				call:fail(ErrorSourceStrings.Keys.CurveAnim_DuplicateBodyPartFolder, {
					bodyPartName = folder.Name,
					instancePath = folder:GetFullName(),
				})
			end
			nameSet[folder.Name] = true
		end
	end
end

function CurveAnimStrictSchema.run(object, p)
	local buildStaticCurveAnimationSchema2 = buildStaticCurveAnimationSchema

	for _, curveAnimation in p.curveAnimations do
		validateInstanceTreeAgainstSchema(curveAnimation, buildStaticCurveAnimationSchema2, object, {
			missingErrorKey = ErrorSourceStrings.Keys.CurveAnim_StrictSchemaViolation,
			unauthorizedErrorKey = ErrorSourceStrings.Keys.CurveAnim_StrictSchemaViolation,
			skipRootClassCheck = true,
			skipInstanceContext = true,
		})

		validateNoBodyPartDuplicates(curveAnimation, object)
	end
end

return CurveAnimStrictSchema