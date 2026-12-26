local Package = script.Parent.Parent

local Promise = require(Package.Parent.Promise)

game:DefineFastInt("UGCValidationCanPublishRequestPageSize", 50)
game:DefineFastInt("UGCValidationMaxAssetSizeAllowed", 500)

local APIUtil = require(Package.util.APIUtil)
local Constants = require(Package.Constants)

local getFStringUGCValidationReferenceMeshIdWhitelistForIEC = require(Package.flags.getFStringUGCValidationReferenceMeshIdWhitelistForIEC)
local Types = require(Package.util.Types)

local HttpService = game:GetService("HttpService")

local baseDomain = APIUtil.getBaseDomain()
local text = string.format("https://apis.%s", baseDomain)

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

local function createCanPublishPromise(url: string, assetIds, restrictedEntities, p: string?, universeId: number?)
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
				[Constants.ExperienceAuthHeaderKey] = p,
				[Constants.ContentType] = Constants.ApplicationJson,
			},
		})

		internal:Start(function(flag, p)
			if flag and p.StatusCode == 200 then
				resolve(HttpService:JSONDecode(p.Body))
			else
				reject()
			end
		end)
	end)
end

local function canPublishAssets(items, restrictedEntities, p: string?, universeId: number?, flag: boolean)
	local ugcValidationCanPublishRequestPageSize = game:GetFastInt("UGCValidationCanPublishRequestPageSize")
	local ugcValidationMaxAssetSizeAllowed = game:GetFastInt("UGCValidationMaxAssetSizeAllowed")

	local text2 = text .. (flag and "packages-api/v1/rcc/canPublish" or "packages-api/v1/canPublish")
	local set = {}
	local keys = {}

	for key, _ in items do
		if set[key] then
			continue
		end
		set[key] = true
		table.insert(keys, key)
	end

	if ugcValidationMaxAssetSizeAllowed < #keys then
		return { status = "tooManyAssets" }
	end
	local canPublishPromises = {}
	local keys2 = {}
	for _, key in keys do
		table.insert(keys2, key)
		if ugcValidationCanPublishRequestPageSize <= #keys2 then
			table.insert(canPublishPromises, createCanPublishPromise(text2, keys2, restrictedEntities, p, universeId))
			keys2 = {}
		end
	end
	if #keys2 > 0 then
		table.insert(canPublishPromises, createCanPublishPromise(text2, keys2, restrictedEntities, p, universeId))
	end

	local success, result = Promise.all(canPublishPromises):await()
	if not success then
		return { status = "loadFailed" }
	end
	local flag2 = getFStringUGCValidationReferenceMeshIdWhitelistForIEC() ~= ""
	local whitelistIds = if flag2 then getWhitelistIds() else {}

	local verdicts = {}
	for _, v in result do
		for assetId, v2 in v.result do
			local entries = items[assetId]
			if not entries then
				continue
			end
			local allowed = v2
			if flag2 and not v2 and whitelistIds[assetId] then
				allowed = true
			end
			table.insert(verdicts, {
				assetId = assetId,
				allowed = allowed,
				entry = entries[1],
			})
		end
	end

	return { status = "ok", verdicts = verdicts }
end

return canPublishAssets