local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local HttpService = game:GetService("HttpService")

local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local MomentsTypes = require(parent.MomentsTypes)
local FFlagMomentsOptimisticProfilePending = require(parent.SharedFlags).FFlagMomentsOptimisticProfilePending
local tutils = require(parent.tutils)

local FeedTypes = require(Moments.Components.Feed.FeedTypes)
local FFlagMomentsRenderAvatarPostsInFeed = require(parent.SharedFlags).FFlagMomentsRenderAvatarPostsInFeed
local FFlagMomentsDeferAvatarPostsHydration = require(parent.SharedFlags).FFlagMomentsDeferAvatarPostsHydration
local FFlagMomentsServeEDPVideos = require(parent.SharedFlags).FFlagMomentsServeEDPVideos
local FFlagMomentsTTSFeedPlayback = require(Moments.Flags.FFlagMomentsTTSFeedPlayback)
local FFlagMomentsTTSPendingPreviewPlayback = require(Moments.Flags.FFlagMomentsTTSPendingPreviewPlayback)
local GetFFlagMomentsRenderPostAssets = require(parent.MomentsCommon.GetFFlagMomentsRenderPostAssets)
local deriveMomentFromPost = require(Moments.Utils.deriveMomentFromPost)
local MomentsGetPostAssetStore = require(parent.DataHydration.MomentsGetPostAssetStore)

local FFlagMomentsVideoPermissionContextFix = MomentsCommon.Flags.FFlagMomentsVideoPermissionContextFix

local getRbxThumb = Foundation.Utility.getRbxThumb
local ThumbnailType = Foundation.Enums.ThumbnailType

local function getMediaContentUri(assetId: number, captureType, urlEncode: string?): string -- 1 equivalent call inferred from this helper
	local text = `rbxassetid://{assetId}`
	if captureType ~= Enum.CaptureType.Video or urlEncode == nil then
		return text
	end

	return `{text}&accessContext={urlEncode}&permissionContext=ignoreUniverse`
end

local function getMediaContents(assetId: number, captureType, urlEncode: string?)
	local content = Content.fromUri(getMediaContentUri(assetId, captureType, urlEncode)) -- inferred equivalent call

	if
		FFlagMomentsVideoPermissionContextFix
		and game.GameId == 0
		and captureType == Enum.CaptureType.Video
		and urlEncode ~= nil
	then
		return Content.fromUri(`rbxassetid://{assetId}&accessContext={urlEncode}`), content
	end

	return content, nil
end

local function getLocalTts(localContent, edits) -- 2 equivalent calls inferred from this helper
	if localContent == nil or edits == nil then
		return nil
	end
	local tts = edits.tts
	if tts == nil or tts.text == nil or tts.text == "" then
		return nil
	end
	return tts
end

local function toMediaItem(data, p)
	local includeLocalTts = p ~= nil and p.includeLocalTts == true
	if FFlagMomentsRenderAvatarPostsInFeed and data.kind == "avatarMoment" then
		local moment = data.moment
		local edits = moment.metadata.edits
		if not FFlagMomentsTTSFeedPlayback and edits ~= nil and edits.ttsAudios ~= nil then
			edits = table.clone(edits)
			edits.ttsAudios = nil
		end
		local v = {
			momentId = moment.momentId,
			sourceKey = `avatar-post:{moment.momentId}`,
			content = Content.none,
			posterContent = nil,
			captureType = Enum.CaptureType.Screenshot,
			isExternalBase = true,
			edits = edits,
		}
		local deferred = data.deferred
		if FFlagMomentsDeferAvatarPostsHydration and deferred ~= nil then
			v.sourceKey = `avatar-post-pending:{moment.momentId}`
			function v.resolve(p)
				deferred.startLoading()
				local loadResult = deferred.getLoadResult(p)
				if loadResult == nil or loadResult.item == nil then
					return v
				end
				local clone = table.clone(v)
				clone.sourceKey = `avatar-post:{moment.momentId}`
				clone.resolve = nil
				local edits = loadResult.item.moment.metadata.edits
				if not FFlagMomentsTTSFeedPlayback and edits ~= nil and edits.ttsAudios ~= nil then
					edits = table.clone(edits)
					edits.ttsAudios = nil
				end
				clone.edits = edits
				return clone
			end
		end
		return v
	end
	if data.kind ~= "moment" then
		return nil
	end
	local moment = data.moment

	if moment == nil or moment.metadata == nil then
		return nil
	end

	if GetFFlagMomentsRenderPostAssets() then
		local function createMediaItem(data, sourceKey: string)
			local localContent = if FFlagMomentsOptimisticProfilePending then data.localContent else nil

			local assetId = data.assetId

			local assetAccessContext
			if FFlagMomentsServeEDPVideos and data.entityType == "edpVideo" then
				assetAccessContext = nil
			else
				assetAccessContext = data.metadata.assetAccessContext
			end
			local urlEncode
			if assetAccessContext ~= nil and assetAccessContext ~= "" then
				urlEncode = HttpService:UrlEncode(assetAccessContext)
			end

			local posterContent
			if localContent ~= nil then
				posterContent = localContent
			elseif assetId > 0 then
				posterContent = Content.fromUri(
					if urlEncode ~= nil then `{getRbxThumb(ThumbnailType.Asset, assetId)}&accessContext={urlEncode}` else getRbxThumb(ThumbnailType.Asset, assetId)
				)
			end

			local edits = data.metadata.edits
			if not FFlagMomentsTTSFeedPlayback and edits ~= nil and edits.ttsAudios ~= nil then
				local clone = table.clone(edits)
				clone.ttsAudios = nil
				edits = clone
			end

			local mediaContents, content = getMediaContents(
				assetId,
				data.metadata.captureType,
				urlEncode
			)
			return {
				momentId = data.momentId,
				sourceKey = sourceKey,
				content = localContent or mediaContents,
				preloadContent = if localContent == nil then content else nil,
				posterContent = posterContent,
				captureType = data.metadata.captureType,
				edits = edits,
				localTts = if FFlagMomentsTTSPendingPreviewPlayback and FFlagMomentsTTSFeedPlayback and includeLocalTts
					then getLocalTts(localContent, edits) -- inferred equivalent call
					else nil,
			}
		end

		local mediaItem = createMediaItem(moment, `json:{moment.assetId}`)
		local postAssetId = if moment.postAsset ~= nil then moment.postAsset.postAssetId else nil
		if postAssetId == nil or postAssetId <= 0 then
			return mediaItem
		end

		function mediaItem.resolve(p)
			local data = MomentsGetPostAssetStore(false).getAndFetchPostAsset(postAssetId).data(p)
			if data ~= nil then
				local momentFromPost = deriveMomentFromPost(moment, data)
				if momentFromPost ~= nil then
					local mediaItem2 = createMediaItem(momentFromPost, `post:{postAssetId}`)
					mediaItem2.cornerRadius = mediaItem.cornerRadius

					if
						mediaItem2.content.Uri == mediaItem.content.Uri
						and mediaItem2.captureType == mediaItem.captureType
						and tutils.deepEqual(mediaItem2.edits or {}, mediaItem.edits or {})
					then
						mediaItem2.sourceKey = mediaItem.sourceKey
					end
					return mediaItem2
				end
			end
			return mediaItem
		end

		return mediaItem
	end
	local assetId = moment.assetId
	local localContent = if FFlagMomentsOptimisticProfilePending then moment.localContent else nil

	local assetAccessContext
	if FFlagMomentsServeEDPVideos and moment.entityType == "edpVideo" then
		assetAccessContext = nil
	else
		assetAccessContext = moment.metadata.assetAccessContext
	end
	local urlEncode
	if assetAccessContext ~= nil and assetAccessContext ~= "" then
		urlEncode = HttpService:UrlEncode(assetAccessContext)
	end

	local posterContent
	if localContent ~= nil then
		posterContent = localContent
	elseif assetId > 0 then
		posterContent = Content.fromUri(
			if urlEncode ~= nil then `{getRbxThumb(ThumbnailType.Asset, assetId)}&accessContext={urlEncode}` else getRbxThumb(ThumbnailType.Asset, assetId)
		)
	end

	local edits = moment.metadata.edits
	if not FFlagMomentsTTSFeedPlayback and edits ~= nil and edits.ttsAudios ~= nil then
		local clone = table.clone(edits)
		clone.ttsAudios = nil
		edits = clone
	end

	local mediaContents, content = getMediaContents(assetId, moment.metadata.captureType, urlEncode)
	return {
		momentId = moment.momentId,
		content = localContent or mediaContents,
		preloadContent = if localContent == nil then content else nil,
		posterContent = posterContent,
		captureType = moment.metadata.captureType,
		edits = edits,
		localTts = if FFlagMomentsTTSPendingPreviewPlayback and FFlagMomentsTTSFeedPlayback and includeLocalTts
			then getLocalTts(localContent, edits) -- inferred equivalent call
			else nil,
	}
end

return toMediaItem