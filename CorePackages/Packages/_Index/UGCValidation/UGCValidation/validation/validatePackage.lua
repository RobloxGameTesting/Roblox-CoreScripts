local Package = script.Parent.Parent

local Analytics = require(Package.Analytics)
local Constants = require(Package.Constants)

local validateSingleInstance = require(Package.validation.validateSingleInstance)
local validateAssetCreator = require(Package.validation.validateAssetCreator)
local ParseContentIds = require(Package.util.ParseContentIds)

local Types = require(Package.util.Types)

local function validatePackage(p)
	assert(p.instances ~= nil, "instances required in validationContext for validatePackage")
	local instances = p.instances
	local restrictedUserIds = p.restrictedUserIds

	local v, v2 = validateSingleInstance(instances, p)
	if not v then
		return v, v2
	end

	local instance = instances[1]
	local v3 = {}
	local v4 = {}

	if not restrictedUserIds or #restrictedUserIds == 0 then
		return true
	end

	local parsed = ParseContentIds.parseWithErrorCheck(
		v3,
		v4,
		instance,
		Constants.PACKAGE_CONTENT_ID_FIELDS,
		nil,
		p
	)

	if not parsed then
		Analytics.reportFailure(Analytics.ErrorType.validatePackage_FailedToParse, nil, p)

		return false, { string.format(
				"Failed to parse package data for model '%s'. Make sure the packageId is valid and try again.",
				instance:GetFullName()
			) }
	end

	return validateAssetCreator(v4, p)
end

return validatePackage