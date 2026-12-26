local CollectionService = game:GetService("CollectionService")

local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local CurveAnimTagsValid = {}

CurveAnimTagsValid.categories = {
	ValidationEnums.UploadCategory.EMOTE_ANIMATION,
	ValidationEnums.UploadCategory.ANIMATION,
}
CurveAnimTagsValid.requiredData = { ValidationEnums.SharedDataMember.curveAnimations }
CurveAnimTagsValid.expectedFailures = {}
CurveAnimTagsValid.prereqTests = { ValidationEnums.ValidationModule.CurveAnimDataAvailable }

local function isTimeStamp(tag: string): boolean -- 1 equivalent call inferred from this helper
	if #tag > 30 then
		return false
	end
	return string.match(tag, "^[0-9]+$") ~= nil
end

function CurveAnimTagsValid.run(call, p)
	for _, curveAnimation in p.curveAnimations do
		for _, child in curveAnimation:GetChildren() do
			local descendants = child:GetDescendants()
			table.insert(descendants, child)

			local fullNames = {}
			for _, descendant in descendants do
				if #CollectionService:GetTags(descendant) > 0 then
					table.insert(fullNames, descendant:GetFullName())
				end
			end
			if #fullNames > 0 then
				call:fail(ErrorSourceStrings.Keys.InstanceTagsFound, {
					ProblematicDescendantPaths = table.concat(fullNames, ", "),
				})
				return
			end
		end

		local tags = CollectionService:GetTags(curveAnimation)
		local len = #tags
		if len > 0 and (len > 1 or not isTimeStamp(tags[1])) then -- inferred equivalent call
			call:fail(ErrorSourceStrings.Keys.CurveAnim_InvalidTags)
			return
		end
	end
end

return CurveAnimTagsValid