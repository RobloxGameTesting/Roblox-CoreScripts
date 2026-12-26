local Package = script.Parent.Parent.Parent

local Constants = require(Package.Constants)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local ParseContentIds = require(Package.util.ParseContentIds)
local Types = require(Package.util.Types)
local UnpublishedDependencies = require(Package.util.UnpublishedDependencies)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)

local getFFlagUGCValidateDescendantIdsPublished = require(Package.flags.getFFlagUGCValidateDescendantIdsPublished)

local getFFlagUGCValidateDescendantIdsPublishedShadow = require(Package.flags.getFFlagUGCValidateDescendantIdsPublishedShadow)

local fieldNameSet = { AnimationId = true, TexturePack = true, HSRAssetId = true }

local set = { MODERATION_STATE_REJECTED = true, Rejected = true }

local DescendantIdsPublished = {}

DescendantIdsPublished.categories = Constants.AllUploadCategories
DescendantIdsPublished.requiredData = {
	ValidationEnums.SharedDataMember.consumerConfig,
	ValidationEnums.SharedDataMember.contentIds,
}
DescendantIdsPublished.fflag = getFFlagUGCValidateDescendantIdsPublished
DescendantIdsPublished.shadowFlag = getFFlagUGCValidateDescendantIdsPublishedShadow

function DescendantIdsPublished.run(call, p)
	if p.consumerConfig.validationEnv ~= ValidationEnums.ValidationEnv.Backend then
		return
	end

	for _, distinctReference in ParseContentIds.getDistinctReferences(p.contentIds) do
		local entry = distinctReference.entry
		if fieldNameSet[entry.fieldName] then
			continue
		end

		local success, result = pcall(UnpublishedDependencies.getVersion, distinctReference.assetId, entry.version)
		if not success then
			call:fetchError(`Failed to read asset {distinctReference.key}: {result}`)
		end

		if not result.published then
			local fullName = entry.instance:GetFullName()
			local moderationState = if result.moderationResult then result.moderationResult.moderationState else nil
			if moderationState ~= nil and set[moderationState] then
				call:fail(
					ErrorSourceStrings.Keys.DescendantIdNotApproved,
					{
						ModerationMessages = `{fullName}.{entry.fieldName} ( {distinctReference.key} )`,
					},
					entry.instance
				)
			else
				call:fail(ErrorSourceStrings.Keys.DescendantIdNotPublished, {
					AssetId = distinctReference.key,
					InstanceFullName = fullName,
					FieldName = entry.fieldName,
				}, entry.instance)
			end
		end
	end
end

return DescendantIdsPublished