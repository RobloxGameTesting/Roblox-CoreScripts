local Package = script.Parent.Parent.Parent

local Constants = require(Package.Constants)
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local getFFlagUGCValidateBackendContentNotEditable = require(Package.flags.getFFlagUGCValidateBackendContentNotEditable)

local ContentNotEditable = {}

ContentNotEditable.categories = Constants.AllAssetUploadCategoriesIncludingMakeup
ContentNotEditable.requiredData = {
	ValidationEnums.SharedDataMember.rootInstance,
	ValidationEnums.SharedDataMember.consumerConfig,
}
ContentNotEditable.fflag = getFFlagUGCValidateBackendContentNotEditable
ContentNotEditable.expectedFailures = {}

function ContentNotEditable.run(call, p)
	if p.consumerConfig.consumerEnv == ValidationEnums.ConsumerEnv.IEC then
		return
	end

	local descendants = p.rootInstance:GetDescendants()
	table.insert(descendants, p.rootInstance)

	for _, descendant in descendants do
		local fieldNames = Constants.CONTENT_TYPED_PROPERTIES_BY_CLASS[descendant.ClassName]
		if not fieldNames then
			continue
		end

		for _, fieldName in fieldNames do
			if descendant[fieldName].Object ~= nil then
				call:fail(ErrorSourceStrings.Keys.ContentNotEditable, {
					InstanceFullName = descendant:GetFullName(),
					FieldName = fieldName,
				})
			end
		end
	end
end

return ContentNotEditable