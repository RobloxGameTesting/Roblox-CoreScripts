local Package = script.Parent.Parent

local Analytics = require(Package.Analytics)
local Constants = require(Package.Constants)
local validateWithSchema = require(Package.util.validateWithSchema)
local Types = require(Package.util.Types)

local function validateInstanceTree(p, instance, p2)
	local result = validateWithSchema(p, instance, p2)
	if result.success == false then
		Analytics.reportFailure(Analytics.ErrorType.validateInstanceTree, nil, p2)
		return false, {
			"Detected the following error(s): " .. result.message,
		}
	end

	local texts = {}
	if Constants.BANNED_NAMES[instance.Name] then
		table.insert(texts, string.format("%s has an invalid name", instance:GetFullName()))
	end

	for _, descendant in pairs(instance:GetDescendants()) do
		for _, className in pairs(Constants.BANNED_CLASS_NAMES) do
			if descendant:IsA(className) then
				table.insert(
					texts,
					string.format("%s is of type %s which is not allowed", descendant:GetFullName(), className)
				)
			end
		end

		if Constants.BANNED_NAMES[descendant.Name] then
			table.insert(texts, string.format("%s has an invalid name", descendant:GetFullName()))
		end
	end

	if #texts > 0 then
		Analytics.reportFailure(Analytics.ErrorType.validateInstanceTree_InvalidDescendants, nil, p2)
		return false, texts
	end

	return true
end

return validateInstanceTree