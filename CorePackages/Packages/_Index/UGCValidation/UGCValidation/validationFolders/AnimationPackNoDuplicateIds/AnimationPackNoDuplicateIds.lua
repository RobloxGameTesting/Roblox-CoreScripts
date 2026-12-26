local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local AnimationPackNoDuplicateIds = {}

AnimationPackNoDuplicateIds.categories = { ValidationEnums.UploadCategory.ANIMATION_PACK }
AnimationPackNoDuplicateIds.requiredData = { ValidationEnums.SharedDataMember.contentIds }
AnimationPackNoDuplicateIds.expectedFailures = {}
AnimationPackNoDuplicateIds.prereqTests = { ValidationEnums.ValidationModule.ExpectedRootSchema }

function AnimationPackNoDuplicateIds.run(call, p)
	local contentIds = p.contentIds

	for animationId, contentId in contentIds do
		if #contentId > 1 then
			local fullNames = {}
			for _, v in contentId do
				table.insert(fullNames, v.instance:GetFullName())
			end

			call:fail(ErrorSourceStrings.Keys.AnimationPack_DuplicateAnimationId, {
				animationId = animationId,
				instancePaths = table.concat(fullNames, ", "),
			})
		end
	end
end

return AnimationPackNoDuplicateIds