local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local MomentsCommon = require(parent.MomentsCommon)
local MomentsTypes = require(parent.MomentsTypes)
local Promise = require(parent.Promise)

local EventNames = MomentsCommon.Analytics.EventNames
local fireAnalyticsEvent = require(MomentsCreation.Analytics.fireAnalyticsEvent)
local makeCreationEventFields = require(MomentsCreation.Analytics.makeCreationEventFields)
local createAvatarMomentLook = require(MomentsCreation.Requests.createAvatarMomentLook)
local makePostMetadata = require(MomentsCreation.Utils.makePostMetadata)
local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)
local FFlagMomentsAvatarPostEmoteName = require(MomentsCreation.Flags.FFlagMomentsAvatarPostEmoteName)
local FFlagMomentsAvatarLookPublishErrors = require(parent.SharedFlags).FFlagMomentsAvatarLookPublishErrors
local getAvatarLookPublishErrorMessageKey = require(MomentsCreation.Upload.getAvatarLookPublishErrorMessageKey)

local function fireAvatarMomentFailure(p: string, text: string, p2: string?) -- 2 equivalent calls inferred from this helper
	local creationBaseFields = {
		status = "GenericFailure",
		error = `{p}: {text}`,
	}
	for k, creationBaseField in makeCreationEventFields.makeCreationBaseFields(p2) do
		creationBaseFields[k] = creationBaseField
	end
	fireAnalyticsEvent(EventNames.UploadCaptureFailed, creationBaseFields)
end

local function postAvatarMoment(
	p,
	outfitId: number,
	edits,
	description: string,
	p2: string?,
	commentsEnabled: boolean?,
	p3
): boolean
	local postMetadata = makePostMetadata({
		description = description,
		edits = edits,
		commentsEnabled = commentsEnabled,
	}, nil, p2)
	postMetadata.media = {
		{
			avatar = {
				outfitId = outfitId,
				cameraData = p.AvatarPost.cameraData,
				emoteName = if FFlagMomentsAvatarPostEmoteName then p.SceneSpec.args.emote else nil,
			},
		},
	}

	local success, result = pcall(function()
		(p3 or game:GetService("MomentsService")):CreatePostAsync(postMetadata)
	end)
	if not success then
		warn(`[MomentsCreation] Avatar Moment post failed: {tostring(result)}`)
		fireAvatarMomentFailure("AvatarPostFailed", tostring(result), p2)
		return false
	end

	local creationBaseFields = makeCreationEventFields.makeCreationBaseFields(p2)
	creationBaseFields.captureType = "avatar"
	fireAnalyticsEvent(EventNames.EditingFlowMomentPublished, creationBaseFields)
	return true
end

local function createAvatarMoment(p, edits, description: string, p2: string?, commentsEnabled: boolean?, p3)
	local success, result = pcall(p.AvatarPost.getLookRequest)
	if not success then
		warn(`[MomentsCreation] Failed to build Avatar Look request: {tostring(result)}`)
		fireAvatarMomentFailure("AvatarPostLookCreationFailed", tostring(result), p2) -- inferred equivalent call
		return Promise.resolve(false)
	end

	return createAvatarMomentLook(result)
		:andThen(function(data)
			if data.statusCode < 200 or data.statusCode >= 300 then
				warn(`[MomentsCreation] Avatar Look creation failed with HTTP {data.statusCode}`)
				fireAvatarMomentFailure("AvatarPostLookCreationFailed", `HTTP {data.statusCode}`, p2)
				if FFlagMomentsAvatarLookPublishErrors then
					local avatarLookPublishErrorMessageKey = getAvatarLookPublishErrorMessageKey(data.errorCode)
					if avatarLookPublishErrorMessageKey ~= nil then
						return {
							didPublish = false,
							errorMessageKey = avatarLookPublishErrorMessageKey,
						}
					end
				end
				return false
			elseif data.outfitId == nil or data.outfitId <= 0 then
				warn("[MomentsCreation] Avatar Look response is missing a positive outfitId")
				local creationBaseFields = {
					status = "GenericFailure",
					error = "AvatarPostLookCreationFailed: MissingPositiveOutfitId",
				}
				for k, creationBaseField in makeCreationEventFields.makeCreationBaseFields(p2) do
					creationBaseFields[k] = creationBaseField
				end
				fireAnalyticsEvent(EventNames.UploadCaptureFailed, creationBaseFields)

				return false
			end
			return postAvatarMoment(
				p,
				data.outfitId,
				edits,
				description,
				p2,
				commentsEnabled,
				p3
			)
		end)
		:catch(function(err): boolean
			warn(`[MomentsCreation] Avatar Look request failed: {tostring(err)}`)
			fireAvatarMomentFailure("AvatarPostLookCreationFailed", tostring(err), p2) -- inferred equivalent call
			return false
		end)
end

return createAvatarMoment