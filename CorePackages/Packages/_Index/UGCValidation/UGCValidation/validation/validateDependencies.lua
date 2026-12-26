local Package = script.Parent.Parent

local RunService = game:GetService("RunService")

local defineFastFlag = game:DefineFastFlag("NoStudioOwnershipCheck", false)

local Analytics = require(Package.Analytics)
local Constants = require(Package.Constants)

local ParseContentIds = require(Package.util.ParseContentIds)
local FailureReasonsAccumulator = require(Package.util.FailureReasonsAccumulator)
local getAssetCreationDetailsRCC = require(Package.util.getAssetCreationDetailsRCC)
local Types = require(Package.util.Types)

local validateCanLoad = require(Package.validation.validateCanLoad)
local validateAssetCreator = require(Package.validation.validateAssetCreator)

local function validateExistance(items, data)
	for _, item in pairs(items) do
		if not validateCanLoad(item.instance[item.fieldName], data) then
			error(
				string.format(
					"Failed to load children assets (Meshes, Textures, etc.) for '%s'. Make sure the assets exist and try again.",
					item.instance.Name
				)
			)
		end
	end
end

local config = {
	MODERATION_STATE_REVIEWING = { MODERATION_STATE_REVIEWING = true, Reviewing = true },
	MODERATION_STATE_APPROVED = { MODERATION_STATE_APPROVED = true, Approved = true },
}

local function validateCreatorId(idSet, id, instance, fieldName, p, data)
	if not idSet[tonumber(id)] then
		Analytics.reportFailure(Analytics.ErrorType.validateDependencies_IsRestrictedUserId, nil, data)

		return
			false,
			{ `{instance:GetFullName()}.{fieldName} ( {p} ) is not owned by the current user. You can only validate assets that you or a group you belong to owns.` }
	end
	return true
end

local function validateModerationState(moderationState, instance, fieldName, p, data)
	local entry = config.MODERATION_STATE_REVIEWING[moderationState]
	if entry then
		Analytics.reportFailure(Analytics.ErrorType.validateDependencies_IsReviewing, nil, data)
		error(
			"Failed to load asset {instance:GetFullName()}.{fieldName} ( {id} ) that is still going through the review process. Please, wait for a notification of completion from the review process and try again."
		)
	end

	local entry2 = config.MODERATION_STATE_APPROVED[moderationState]
	if not entry2 then
		Analytics.reportFailure(Analytics.ErrorType.validateDependencies_IsNotApproved, nil, data)

		return
			false,
			{ `{instance:GetFullName()}.{fieldName} ( {p} ) is not owned by the current user. You can only validate assets that you or a group you belong to owns.` }
	end

	return true
end

local function validateModerationRCC(restrictedUserIds, items, data)
	if not restrictedUserIds or #restrictedUserIds == 0 then
		return true
	end

	local idSet = {}
	for _, restrictedUserId in ipairs(restrictedUserIds) do
		idSet[tonumber(restrictedUserId.id)] = true
	end

	local failureReasonsAccumulator = FailureReasonsAccumulator.new()

	for k, item in pairs(items) do
		local assetCreationDetailsRCC, v = getAssetCreationDetailsRCC(k)
		if not assetCreationDetailsRCC then
			error("Failed to load asset")
		end

		local creator = v.creationContext.creator
		local id = if creator.userId then creator.userId else creator.groupId
		failureReasonsAccumulator:updateReasons(
			validateCreatorId(idSet, id, item.instance, item.fieldName, k, data)
		)

		failureReasonsAccumulator:updateReasons(
			validateModerationState(
				v.moderationResult.moderationState,
				item.instance,
				item.fieldName,
				k,
				data
			)
		)
	end
	return failureReasonsAccumulator:getFinalResults()
end

local function validateAssetCreatorsRCC(items, data)
	assert(data.isServer, "isServer must be true for validateAssetCreatorsRCC")
	return validateAssetCreator(items, data)
end

local function validateDependencies(p, data, p2)
	local now = tick()

	local isServer = if data then data.isServer else nil
	local allowEditableInstances = data.allowEditableInstances
	local restrictedUserIds = if data then data.restrictedUserIds else nil
	local universeId = if data then data.universeId else nil
	local skipExistenceCheck = p2 and p2.skipExistenceCheck or false
	local skipOwnershipCheck = p2 and p2.skipOwnershipCheck or false

	if skipExistenceCheck and skipOwnershipCheck then
		return true
	end

	local items = {}
	local v = {}

	local parsed, v2 = ParseContentIds.parseWithErrorCheck(
		v,
		items,
		p,
		nil,
		Constants.CONTENT_ID_REQUIRED_FIELDS,
		data
	)
	if not parsed then
		Analytics.reportFailure(Analytics.ErrorType.validateDependencies_ParseFailure, nil, data)
		return false, v2
	end

	if isServer and not allowEditableInstances and not skipExistenceCheck then
		validateExistance(items, data)
	end

	local failureReasonsAccumulator = FailureReasonsAccumulator.new()

	if not skipOwnershipCheck and (not defineFastFlag or defineFastFlag and not RunService:IsStudio()) and isServer then
		if universeId then
			failureReasonsAccumulator:updateReasons(validateAssetCreatorsRCC(items, data))
		else
			failureReasonsAccumulator:updateReasons(validateModerationRCC(restrictedUserIds, items, data))
		end
	end

	if data then
		Analytics.recordScriptTime(script.Name, now, data)
	end

	return failureReasonsAccumulator:getFinalResults()
end

return validateDependencies