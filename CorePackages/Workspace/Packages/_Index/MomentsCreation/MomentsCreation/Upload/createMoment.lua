local CaptureService = game:GetService("CaptureService")

local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local MomentsCommon = require(parent.MomentsCommon)
local MomentsTypes = require(parent.MomentsTypes)

local EventNames = MomentsCommon.Analytics.EventNames
local fireAnalyticsEvent = require(MomentsCreation.Analytics.fireAnalyticsEvent)
local makeCreationEventFields = require(MomentsCreation.Analytics.makeCreationEventFields)
local normalizeMomentMetadata = require(MomentsCreation.Utils.normalizeMomentMetadata)
local GetFFlagMomentsUseUploadPostAsync = MomentsCommon.Flags.GetFFlagMomentsUseUploadPostAsync
local makePostMetadata = require(MomentsCreation.Utils.makePostMetadata)
local FFlagMomentsCreationSessionId = require(MomentsCreation.Flags.FFlagMomentsCreationSessionId)
local FFlagMomentsCreateMomentOutcomeEvents = require(MomentsCreation.Flags.FFlagMomentsCreateMomentOutcomeEvents)

local game2 = game

local captureServiceUploadUniverseIdOverride = game:GetEngineFeature("CaptureServiceUploadUniverseIdOverride")

game:DefineFastString("MomentsUploadUniverseId", "8357232245")

local function injectUniverseIdOverride(p) -- 1 equivalent call inferred from this helper
	local gameId = game2.GameId
	if gameId ~= nil and gameId > 0 then
		return p
	end
	local clone = table.clone(p)
	clone.universeIdOverride = tonumber(game:GetFastString("MomentsUploadUniverseId"))
	return clone
end

local function makePublishedFields(p, p2: string?) -- 1 equivalent call inferred from this helper
	local captureDescriptorFields = makeCreationEventFields.makeCaptureDescriptorFields(p)
	for k, creationBaseField in makeCreationEventFields.makeCreationBaseFields(p2) do
		captureDescriptorFields[k] = creationBaseField
	end
	return captureDescriptorFields
end

local function createMoment(p, p2, p3, p4: string?, p5): boolean
	local v = if captureServiceUploadUniverseIdOverride then injectUniverseIdOverride(p2) else p2 -- inferred equivalent call
	local momentMetadata = normalizeMomentMetadata(v)
	local success, result
	local fFlagMomentsUseUploadPostAsync = GetFFlagMomentsUseUploadPostAsync()
	if fFlagMomentsUseUploadPostAsync then
		local postMetadata = makePostMetadata(p2, p, if FFlagMomentsCreationSessionId then p4 else nil)
		if FFlagMomentsCreateMomentOutcomeEvents then
			fireAnalyticsEvent(EventNames.EditingFlowMomentPublished, makePublishedFields(p, p4)) -- inferred equivalent call

			success, result = pcall(function()
				return (p5 or game:GetService("MomentsService")):CreatePostAsync(postMetadata)
			end)
		else
			success, result = pcall(function()
				(p5 or game:GetService("MomentsService")):CreatePostAsync(postMetadata)
			end)
		end
	else
		success, result = pcall(function()
			CaptureService:UploadCaptureAndPostMoment(p, momentMetadata, p3)
		end)
	end

	if not success then
		local creationBaseFields = {
			captureType = makeCreationEventFields.enumName(p.CaptureType),
			localId = tostring(p.LocalId),
			error = tostring(result),
			status = "GenericFailure",
		}
		for k, creationBaseField in makeCreationEventFields.makeCreationBaseFields(p4) do
			creationBaseFields[k] = creationBaseField
		end
		fireAnalyticsEvent(EventNames.UploadCaptureFailed, creationBaseFields)
		return false
	end

	if FFlagMomentsCreateMomentOutcomeEvents and fFlagMomentsUseUploadPostAsync then
		local assetId = if result ~= nil then result.assetId else nil
		local operationId = if result ~= nil then result.operationId else nil

		local creationBaseFields = {
			assetId = if assetId ~= nil and assetId ~= 0 then tostring(assetId) else nil,
			localId = tostring(p.LocalId),
			captureType = makeCreationEventFields.enumName(p.CaptureType),
		}
		if FFlagMomentsCreationSessionId and operationId ~= nil and operationId ~= "" then
			creationBaseFields.correlationId = operationId
		end
		for k, creationBaseField in makeCreationEventFields.makeCreationBaseFields(p4) do
			creationBaseFields[k] = creationBaseField
		end
		fireAnalyticsEvent(EventNames.EditingFlowMomentPostedToFeed, creationBaseFields)
		return true
	end

	local captureDescriptorFields = makeCreationEventFields.makeCaptureDescriptorFields(p)
	for k, creationBaseField in makeCreationEventFields.makeCreationBaseFields(p4) do
		captureDescriptorFields[k] = creationBaseField
	end
	fireAnalyticsEvent(EventNames.EditingFlowMomentPublished, captureDescriptorFields)
	return true
end

return createMoment