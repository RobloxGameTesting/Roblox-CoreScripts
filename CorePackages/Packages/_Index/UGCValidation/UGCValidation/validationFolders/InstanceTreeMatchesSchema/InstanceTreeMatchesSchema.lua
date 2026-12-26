local Package = script.Parent.Parent.Parent

local Constants = require(Package.Constants)
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local InstanceTreeMatchesSchema = {}

InstanceTreeMatchesSchema.categories = {
	ValidationEnums.UploadCategory.LAYERED_CLOTHING,
	ValidationEnums.UploadCategory.EYEBROW_EYELASH,
	ValidationEnums.UploadCategory.RIGID_ACCESSORY,
	ValidationEnums.UploadCategory.EMOTE_ANIMATION,
	ValidationEnums.UploadCategory.MAKEUP,
}
InstanceTreeMatchesSchema.requiredData = { ValidationEnums.SharedDataMember.rootInstance }
InstanceTreeMatchesSchema.expectedFailures = {}

function InstanceTreeMatchesSchema.run(call, p)
	local rootInstance = p.rootInstance

	if Constants.BANNED_NAMES[rootInstance.Name] then
		call:fail(ErrorSourceStrings.Keys.InstanceTreeBannedName, {
			InstancePath = rootInstance:GetFullName(),
		})
	end

	for _, descendant in rootInstance:GetDescendants() do
		for _, className in Constants.BANNED_CLASS_NAMES do
			if descendant:IsA(className) then
				call:fail(ErrorSourceStrings.Keys.InstanceTreeBannedClass, {
					InstancePath = descendant:GetFullName(),
					ClassName = className,
				})
			end
		end
		if Constants.BANNED_NAMES[descendant.Name] then
			call:fail(ErrorSourceStrings.Keys.InstanceTreeBannedName, {
				InstancePath = descendant:GetFullName(),
			})
		end
	end
end

return InstanceTreeMatchesSchema