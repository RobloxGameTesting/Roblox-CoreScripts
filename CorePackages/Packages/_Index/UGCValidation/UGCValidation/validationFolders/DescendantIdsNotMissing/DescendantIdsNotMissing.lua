local UGCValidationService = game:GetService("UGCValidationService")

local Package = script.Parent.Parent.Parent

local Constants = require(Package.Constants)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local ParseContentIds = require(Package.util.ParseContentIds)
local Types = require(Package.util.Types)
local UnpublishedDependencies = require(Package.util.UnpublishedDependencies)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)

local getFFlagUGCValidateAllowAnimationVersionPins = require(Package.flags.getFFlagUGCValidateAllowAnimationVersionPins)
local getFFlagUGCValidateCheckDescendantIdsLoadable = require(Package.flags.getFFlagUGCValidateCheckDescendantIdsLoadable)
local getFFlagUGCValidateVersionedContentIds = require(Package.flags.getFFlagUGCValidateVersionedContentIds)

local function hasEditableBacking(descendant, fieldName: string): boolean -- 1 equivalent call inferred from this helper
	local entry = Constants.CONTENT_ID_EDITABLE_PROPERTY[descendant.ClassName]
	local key = entry and entry[fieldName]
	if not key then
		return false
	end
	return descendant[key].SourceType == Enum.ContentSourceType.Object
end

local function canLoadAsset(p: string) -- 2 equivalent calls inferred from this helper
	local success, result = pcall(function()
		return UGCValidationService:CanLoadAsset(p)
	end)
	return success and result
end

local function reportUnloadable(call, isBackend: boolean, assetId: string, p)
	if isBackend then
		call:fetchError(
			string.format(
				"Failed to load asset referenced by %s.%s. Make sure the asset exists and try again.",
				p.instance:GetFullName(),
				p.fieldName
			)
		)
	else
		call:fail(ErrorSourceStrings.Keys.AssetDoesNotExist, {
			AssetId = assetId,
			InstancePath = p.instance:GetFullName(),
		})
	end
end

local DescendantIdsNotMissing = {}

DescendantIdsNotMissing.categories = Constants.AllAssetUploadCategories
DescendantIdsNotMissing.requiredData = {
	ValidationEnums.SharedDataMember.rootInstance,
	ValidationEnums.SharedDataMember.consumerConfig,
	ValidationEnums.SharedDataMember.contentIds,
}
DescendantIdsNotMissing.expectedFailures = {}

function DescendantIdsNotMissing.run(call, data)
	local flag = data.consumerConfig.consumerEnv == ValidationEnums.ConsumerEnv.IEC

	local dict = {}
	for _, contentId in data.contentIds do
		for _, v in contentId do
			local v2 = dict[v.instance]
			if not v2 then
				v2 = {}
				dict[v.instance] = v2
			end
			v2[v.fieldName] = true
		end
	end

	local descendants = data.rootInstance:GetDescendants()
	table.insert(descendants, data.rootInstance)

	for _, descendant in descendants do
		local contentIdField = Constants.CONTENT_ID_FIELDS[descendant.ClassName]
		if not contentIdField then
			continue
		end

		local contentIdRequiredField = Constants.CONTENT_ID_REQUIRED_FIELDS[descendant.ClassName]
		local entry = dict[descendant]

		for _, fieldName in contentIdField do
			local entry2 = descendant[fieldName]
			local flag2 = contentIdRequiredField ~= nil and contentIdRequiredField[fieldName] == true

			if entry2 ~= "" then
				if not entry or not entry[fieldName] then
					call:fail(ErrorSourceStrings.Keys.DescendantIdMalformed, {
						InstanceFullName = descendant:GetFullName(),
						FieldName = fieldName,
					})
				end
			elseif flag2 and (not flag or not hasEditableBacking(descendant, fieldName)) then -- inferred equivalent call
				call:fail(ErrorSourceStrings.Keys.DescendantIdMissing, {
					InstanceFullName = descendant:GetFullName(),
					FieldName = fieldName,
				})
			end
		end
		local fieldNames = Constants.CONTENT_FIELDS_WITHOUT_CONTENTID[descendant.ClassName]
		if not fieldNames then
			continue
		end

		for _, fieldName in fieldNames do
			local entry2 = descendant[fieldName]
			if
				entry2.SourceType == Enum.ContentSourceType.Uri
				and entry2.Uri ~= ""
				and (not entry or not entry[fieldName])
			then
				call:fail(ErrorSourceStrings.Keys.DescendantIdMalformed, {
					InstanceFullName = descendant:GetFullName(),
					FieldName = fieldName,
				})
			end
		end
	end

	local isBackend = data.consumerConfig.validationEnv == ValidationEnums.ValidationEnv.Backend
	if getFFlagUGCValidateVersionedContentIds() and isBackend then
		local byAssetId = {}
		for assetId, contentId in data.contentIds do
			for _, v in contentId do
				local version = v.version
				if version == nil then
					continue
				end

				local state = {
					InstanceFullName = v.instance:GetFullName(),
					FieldName = v.fieldName,
					Version = tostring(version),
					AssetId = assetId,
				}
				if v.fieldName == "AnimationId" and not getFFlagUGCValidateAllowAnimationVersionPins() then
					call:fail(ErrorSourceStrings.Keys.DescendantIdAnimationVersionNotSupported, state)
				else
					local latestVersion = byAssetId[assetId]
					if latestVersion == nil then
						local success, result = pcall(UnpublishedDependencies.getLatestVersionNumber, assetId)
						if not success then
							call:fetchError(`Failed to read asset {assetId}: {result}`)
						end
						latestVersion = result
						byAssetId[assetId] = result
					end

					if version ~= latestVersion then
						state.LatestVersion = tostring(latestVersion)
						call:fail(ErrorSourceStrings.Keys.DescendantIdVersionNotLatest, state)
					end
				end
			end
		end
	end

	if isBackend or getFFlagUGCValidateCheckDescendantIdsLoadable() then
		if getFFlagUGCValidateVersionedContentIds() then
			for _, distinctReference in ParseContentIds.getDistinctReferences(data.contentIds) do
				if not canLoadAsset(distinctReference.uri) then -- inferred equivalent call
					reportUnloadable(call, isBackend, distinctReference.key, distinctReference.entry)
				end
			end
		else
			for k, contentId in data.contentIds do
				if not canLoadAsset("rbxassetid://" .. k) then -- inferred equivalent call
					reportUnloadable(call, isBackend, k, contentId[1])
				end
			end
		end
	end
end

return DescendantIdsNotMissing