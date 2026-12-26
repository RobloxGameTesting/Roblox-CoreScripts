local Package = script.Parent.Parent.Parent

local Constants = require(Package.Constants)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local RunService = game:GetService("RunService")

local canPublishAssets = require(Package.util.canPublishAssets)
local getAssetCreationDetails = require(Package.util.getAssetCreationDetails)
local getAssetCreationDetailsRCC = require(Package.util.getAssetCreationDetailsRCC)

local getFFlagUGCValidateForwardIECRestrictedUserIds = require(Package.flags.getFFlagUGCValidateForwardIECRestrictedUserIds)

local getFFlagUGCValidateBackendInExperienceViaCanPublish = require(Package.flags.getFFlagUGCValidateBackendInExperienceViaCanPublish)
local getFFlagUGCValidateMakeupCategoryParity = require(Package.flags.getFFlagUGCValidateMakeupCategoryParity)

local getFFlagUGCValidateRejectUnsupportedCreatorTypes = require(Package.flags.getFFlagUGCValidateRejectUnsupportedCreatorTypes)

local set = { MODERATION_STATE_REVIEWING = true, Reviewing = true }
local set2 = { MODERATION_STATE_APPROVED = true, Approved = true }

local function validateConfiguredCreators(call, restrictedUserIds): boolean
	for _, restrictedUserId in restrictedUserIds do
		if restrictedUserId.creatorType == "Experience" then
			call:fail(ErrorSourceStrings.Keys.ExperienceCreatorNotSupported, {
				CreatorType = restrictedUserId.creatorType,
				CreatorId = restrictedUserId.id,
			})
			return false
		end
		if restrictedUserId.creatorType ~= "User" and restrictedUserId.creatorType ~= "Group" then
			call:fail(ErrorSourceStrings.Keys.UnsupportedCreatorType, {
				CreatorType = restrictedUserId.creatorType,
				CreatorId = restrictedUserId.id,
			})
			return false
		end
	end
	return true
end

local function collectContentIdsArray(contentIds) -- 1 equivalent call inferred from this helper
	local contentIds2 = {}
	for contentId, _ in contentIds do
		table.insert(contentIds2, contentId)
	end
	return contentIds2
end

local function runStudio(call, rootInstance, contentIds)
	local contentIdsArray = collectContentIdsArray(contentIds) -- inferred equivalent call
	if #contentIdsArray == 0 then
		return
	end

	local assetCreationDetails, v = getAssetCreationDetails(contentIdsArray)
	if not assetCreationDetails or #v ~= #contentIdsArray then
		call:fail(ErrorSourceStrings.Keys.DescendantIdFetchFailed, {
			InstanceFullName = rootInstance:GetFullName(),
		})
		return
	end

	for _, v2 in v do
		local flag = v2.status == Constants.ASSET_STATUS.UNKNOWN
			or v2.status == Constants.ASSET_STATUS.REVIEW_PENDING
			or v2.status == Constants.ASSET_STATUS.MODERATED
		if not flag then
			continue
		end

		local assetId = tostring(v2.assetId)
		local contentId = contentIds[assetId]

		local moderationMessages
		if contentId then
			moderationMessages = string.format(
				"%s.%s ( %s )",
				contentId[1].instance:GetFullName(),
				contentId[1].fieldName,
				assetId
			)
		else
			moderationMessages = assetId
		end

		call:fail(ErrorSourceStrings.Keys.DescendantIdNotApproved, {
			ModerationMessages = moderationMessages,
		})
	end
end

local function buildOwnerLookup(restrictedUserIds) -- 1 equivalent call inferred from this helper
	local idSet = {}
	for _, restrictedUserId in restrictedUserIds do
		idSet[tonumber(restrictedUserId.id)] = true
	end
	return idSet
end

local function buildTypedCreatorLookup(restrictedUserIds)
	local typedCreatorLookup = {
		User = {},
		Group = {},
	}
	for _, restrictedUserId in restrictedUserIds do
		typedCreatorLookup[restrictedUserId.creatorType][tonumber(restrictedUserId.id)] = true
	end
	return typedCreatorLookup
end

local function runBackend(call, contentIds, backendConfigs)
	local restrictedUserIds = backendConfigs.restrictedUserIds
	if not restrictedUserIds or #restrictedUserIds == 0 then
		return
	end
	local fFlagUGCValidateRejectUnsupportedCreatorTypes = getFFlagUGCValidateRejectUnsupportedCreatorTypes()
	local typedCreatorLookup = {}
	if fFlagUGCValidateRejectUnsupportedCreatorTypes then
		if not validateConfiguredCreators(call, restrictedUserIds) then
			return
		end
		typedCreatorLookup = buildTypedCreatorLookup(restrictedUserIds)
	end
	local ownerLookup = buildOwnerLookup(restrictedUserIds) -- inferred equivalent call
	for assetId, contentId in contentIds do
		local entry = contentId[1]
		local assetCreationDetailsRCC, v = getAssetCreationDetailsRCC(assetId)
		if not assetCreationDetailsRCC then
			call:forceError("Failed to load asset")
		end

		local creator = v.creationContext.creator
		local flag = true
		if fFlagUGCValidateRejectUnsupportedCreatorTypes then
			if creator.userId ~= nil then
				flag = typedCreatorLookup.User[tonumber(creator.userId)] == true
			elseif creator.groupId ~= nil then
				flag = typedCreatorLookup.Group[tonumber(creator.groupId)] == true
			else
				flag = false
			end
		end
		local id = if creator.userId then creator.userId else creator.groupId

		if not ownerLookup[tonumber(id)] or not flag then
			call:fail(ErrorSourceStrings.Keys.DescendantIdNotOwned, {
				AssetId = assetId,
				InstanceFullName = entry.instance:GetFullName(),
				FieldName = entry.fieldName,
			})
		end

		local moderationState = v.moderationResult.moderationState
		if set[moderationState] then
			call:forceError(
				"Failed to load asset " .. entry.instance:GetFullName() .. "." .. entry.fieldName .. " ( " .. assetId
					.. " ) that is still going through the review process. Please, wait for a notification of completion from the review process and try again."
			)
		end

		if not set2[moderationState] then
			call:fail(ErrorSourceStrings.Keys.DescendantIdNotApproved, {
				ModerationMessages = string.format(
					"%s.%s ( %s )",
					entry.instance:GetFullName(),
					entry.fieldName,
					assetId
				),
			})
		end
	end
end

local function runCanPublishOwnershipCheck(call, rootInstance, contentIds, data)
	if
		getFFlagUGCValidateRejectUnsupportedCreatorTypes()
		and not validateConfiguredCreators(call, data.restrictedUserIds or {})
	then
		return
	end

	local hasUniverseId = getFFlagUGCValidateBackendInExperienceViaCanPublish()
		and data.token == nil
		and data.universeId ~= nil

	if
		not data.token and not hasUniverseId
		or getFFlagUGCValidateForwardIECRestrictedUserIds() and RunService:IsStudio()
	then
		return
	end

	local restrictedUserIds
	if getFFlagUGCValidateForwardIECRestrictedUserIds() or hasUniverseId then
		restrictedUserIds = data.restrictedUserIds or {}
	else
		restrictedUserIds = {}
	end
	local result = canPublishAssets(contentIds, restrictedUserIds, data.token, data.universeId, true)

	if result.status == "tooManyAssets" then
		call:fail(ErrorSourceStrings.Keys.DescendantIdsTooMany, { InstanceFullName = rootInstance:GetFullName() })
		return
	end

	if result.status == "loadFailed" then
		call:fail(ErrorSourceStrings.Keys.DescendantIdFetchFailed, {
			InstanceFullName = rootInstance:GetFullName(),
		})
		return
	end

	local verdicts = result.verdicts
	if not verdicts then
		return
	end

	for _, verdict in verdicts do
		if not verdict.allowed then
			call:fail(ErrorSourceStrings.Keys.DescendantIdNotOwned, {
				AssetId = verdict.assetId,
				InstanceFullName = verdict.entry.instance:GetFullName(),
				FieldName = verdict.entry.fieldName,
			})
		end
	end
end

local DescendantIdsAllowed = {}

if getFFlagUGCValidateMakeupCategoryParity() then
	DescendantIdsAllowed.categories = Constants.AllAssetUploadCategories
else
	DescendantIdsAllowed.categories = Constants.AllAssetUploadCategoriesIncludingMakeup
end
DescendantIdsAllowed.requiredData = {
	ValidationEnums.SharedDataMember.rootInstance,
	ValidationEnums.SharedDataMember.consumerConfig,
	ValidationEnums.SharedDataMember.contentIds,
}
DescendantIdsAllowed.expectedFailures = {}

function DescendantIdsAllowed.run(object, data)
	local consumerConfig = data.consumerConfig

	if consumerConfig.source == "AutoSetup" then
		return
	end

	local rootInstance = data.rootInstance
	local contentIds = data.contentIds

	local validationEnv = consumerConfig.validationEnv

	if validationEnv == ValidationEnums.ValidationEnv.Studio then
		runStudio(object, rootInstance, contentIds)
	elseif validationEnv == ValidationEnums.ValidationEnv.Backend then
		local backendConfigs = consumerConfig.backendConfigs

		if getFFlagUGCValidateBackendInExperienceViaCanPublish() and backendConfigs.universeId then
			runCanPublishOwnershipCheck(object, rootInstance, contentIds, {
				universeId = backendConfigs.universeId,
				restrictedUserIds = backendConfigs.restrictedUserIds,
			})
		else
			runBackend(object, contentIds, backendConfigs)
		end
	elseif validationEnv == ValidationEnums.ValidationEnv.IEC then
		runCanPublishOwnershipCheck(object, rootInstance, contentIds, consumerConfig.iecConfigs)
	end
end

return DescendantIdsAllowed