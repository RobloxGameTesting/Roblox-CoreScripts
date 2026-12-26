local Package = script.Parent.Parent

local Promise = require(Package.Parent.Promise)

game:DefineFastInt("UGCValidationCanPublishRequestPageSize", 50)
game:DefineFastInt("UGCValidationMaxAssetSizeAllowed", 500)

local Analytics = require(Package.Analytics)

local APIUtil = require(Package.util.APIUtil)
local Types = require(Package.util.Types)

local HttpService = game:GetService("HttpService")

local baseDomain = APIUtil.getBaseDomain()
local text = string.format("https://apis.%s", baseDomain)

local ugcValidationCanPublishRequestPageSize = game:GetFastInt("UGCValidationCanPublishRequestPageSize")
local ugcValidationMaxAssetSizeAllowed = game:GetFastInt("UGCValidationMaxAssetSizeAllowed")
local Constants = require(Package.Constants)

local FailureReasonsAccumulator = require(Package.util.FailureReasonsAccumulator)

local getFStringUGCValidationReferenceMeshIdWhitelistForIEC = require(Package.flags.getFStringUGCValidationReferenceMeshIdWhitelistForIEC)

local getFFlagUGCValidateRejectUnsupportedCreatorTypes = require(Package.flags.getFFlagUGCValidateRejectUnsupportedCreatorTypes)

local function getWhitelistIds()
	local whitelistIds = {}
	local fStringUGCValidationReferenceMeshIdWhitelist = getFStringUGCValidationReferenceMeshIdWhitelistForIEC()
	if #fStringUGCValidationReferenceMeshIdWhitelist == 0 then
		return whitelistIds
	end

	for match in string.gmatch(fStringUGCValidationReferenceMeshIdWhitelist, "([^,%s]+)") do
		whitelistIds[match] = true
	end

	return whitelistIds
end

local function createCanPublishPromise(url, assetIds, restrictedEntities, token, universeId) -- 2 equivalent calls inferred from this helper
	if #assetIds == 0 then
		return Promise.resolve()
	end
	return Promise.new(function(resolve, reject)
		local body = HttpService:JSONEncode({
			assetIds = assetIds,
			restrictedEntities = restrictedEntities,
			universeId = universeId,
		})

		local internal = HttpService:RequestInternal({
			Url = url,
			Method = "POST",
			Body = body,
			Headers = {
				[Constants.ExperienceAuthHeaderKey] = token,
				[Constants.ContentType] = Constants.ApplicationJson,
			},
		})

		internal:Start(function(flag, p)
			if flag and p.StatusCode == 200 then
				local decoded = HttpService:JSONDecode(p.Body)
				resolve(decoded)
			else
				reject()
			end
		end)
	end)
end

local function validateAssetCreator(items, data)
	local isServer = data.isServer
	local restrictedUserIds = if data.restrictedUserIds then data.restrictedUserIds else {}
	local token = data.token
	local universeId = data.universeId

	if getFFlagUGCValidateRejectUnsupportedCreatorTypes() then
		for _, restrictedUserId in restrictedUserIds do
			if restrictedUserId.creatorType == "Experience" then
				return
					false,
					{ `Experience creators are not supported. CreatorType: Experience, CreatorId: {tostring(restrictedUserId.id)}.` }
			end
			if restrictedUserId.creatorType ~= "User" and restrictedUserId.creatorType ~= "Group" then
				return
					false,
					{ `Unsupported creator type. CreatorType: {tostring(restrictedUserId.creatorType)}, CreatorId: {tostring(restrictedUserId.id)}.` }
			end
		end
	else
		local byCreatorType = { User = {}, Group = {} }
		for _, restrictedUserId in ipairs(restrictedUserIds) do
			byCreatorType[restrictedUserId.creatorType][tonumber(restrictedUserId.id)] = true
		end
	end

	local text2 = text .. (isServer and "packages-api/v1/rcc/canPublish" or "packages-api/v1/canPublish")
	local failureReasonsAccumulator = FailureReasonsAccumulator.new()
	local set = {}
	local canPublishPromises = {}
	local count = 0

	for k, _ in items do
		if set[k] then
			continue
		end

		count += 1
		set[k] = true
	end

	if count > ugcValidationMaxAssetSizeAllowed then
		Analytics.reportFailure(Analytics.ErrorType.validateAssetCreator_TooManyDependencies, nil, data)

		return
			false,
			{ "Upload of model has too many children assets (Meshes, Textures, etc.) and cannot be processed as is. You need to rearrange the model." }
	end

	local keys = {}

	for key, _ in set do
		table.insert(keys, key)

		if #keys >= ugcValidationCanPublishRequestPageSize then
			local canPublishPromise = createCanPublishPromise(text2, keys, restrictedUserIds, token, universeId) -- inferred equivalent call
			table.insert(canPublishPromises, canPublishPromise)
			keys = {}
		end
	end

	if #keys > 0 then
		local canPublishPromise = createCanPublishPromise(text2, keys, restrictedUserIds, token, universeId) -- inferred equivalent call
		table.insert(canPublishPromises, canPublishPromise)
	end

	local success, result = Promise.all(canPublishPromises):await()

	if not success then
		Analytics.reportFailure(Analytics.ErrorType.validateAssetCreator_FailedToLoad, nil, data)

		return
			false,
			{ "Failed to load detailed information for model assets. Make sure all model assets exist and try again." }
	end

	local flag = getFStringUGCValidationReferenceMeshIdWhitelistForIEC() ~= ""
	local whitelistIds = if flag then getWhitelistIds() else {}

	for _, v in result do
		local result2 = v.result
		for k, v2 in pairs(result2) do
			local v3 = v2
			if flag then
				v3 = v2 or whitelistIds[k]
			end

			if not v3 then
				Analytics.reportFailure(
					Analytics.ErrorType.validateAssetCreator_DependencyNotOwnedByCreator,
					nil,
					data
				)
			end
			local item = items[k]
			local text3 = string.format(
				"%s.%s ( %s ) being used is not owned by the experience creator or player. You can only publish assets that you own.",
				item.instance:GetFullName(),
				item.fieldName,
				k
			)
			failureReasonsAccumulator:updateReasons(v3, { text3 })
		end
	end

	return failureReasonsAccumulator:getFinalResults()
end

return validateAssetCreator