local Package = script.Parent.Parent.Parent
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local getFFlagUGCValidateFacsJointCountBounded = require(Package.flags.getFFlagUGCValidateFacsJointCountBounded)
local getFIntUGCValidateFacsJointCountMaximum = require(Package.flags.getFIntUGCValidateFacsJointCountMaximum)

local FacsJointCountBounded = {}

FacsJointCountBounded.categories = { ValidationEnums.UploadCategory.DYNAMIC_HEAD }
FacsJointCountBounded.requiredData = { ValidationEnums.SharedDataMember.renderMeshesData }

FacsJointCountBounded.fflag = getFFlagUGCValidateFacsJointCountBounded

FacsJointCountBounded.expectedFailures = { "Asset_EF_DynamicHeadExcessiveFacs" }

function FacsJointCountBounded.run(call, p)
	local editable = p.renderMeshesData.Head.editable

	local len = #editable:GetBones()
	local fIntUGCValidateFacsJointCountMaximum = getFIntUGCValidateFacsJointCountMaximum()

	if fIntUGCValidateFacsJointCountMaximum < len then
		call:fail(ErrorSourceStrings.Keys.FacsJointCountBounded, {
			maxFacsJointCount = string.format("%d", fIntUGCValidateFacsJointCountMaximum),
			actualJointCount = string.format("%d", len),
		})
	end
end

return FacsJointCountBounded