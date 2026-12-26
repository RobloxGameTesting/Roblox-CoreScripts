local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local MomentsTypes = require(parent.MomentsTypes)
local SharedFlags = require(parent.SharedFlags)
local FFlagMomentsServeEDPVideos = SharedFlags.FFlagMomentsServeEDPVideos
local GetFFlagMomentsRenderPostAssets = require(parent.MomentsCommon.GetFFlagMomentsRenderPostAssets)
local MomentsStoreTypes = require(DataHydration.Moments.MomentsStoreTypes)
local convertApiMomentComments = require(DataHydration.Moments.Util.convertApiMomentComments)

local FFlagMomentsStickerOverlayNormalization = require(DataHydration.Moments.FFlagMomentsStickerOverlayNormalization)

local FFlagMomentsComments = SharedFlags.FFlagMomentsComments
local FFlagMomentsCommentsIxpEnabled = SharedFlags.FFlagMomentsCommentsIxpEnabled
local FFlagProfileMomentSceneOutfitPoster = SharedFlags.FFlagProfileMomentSceneOutfitPoster
local FFlagEnableMomentsCommentReporting = SharedFlags.FFlagEnableMomentsCommentReporting
local FFlagMomentsRenderAvatarPostsInFeed = SharedFlags.FFlagMomentsRenderAvatarPostsInFeed
local MomentStatus = MomentsTypes.Enums.MomentStatus

local BuilderSansMedium = Enum.Font.BuilderSansMedium
local black = Color3.new(0, 0, 0)

local Center = Enum.TextXAlignment.Center

local udim = UDim2.fromScale(0.5, 0.5)

local function toCaptureType(captureType: string?) -- 1 equivalent call inferred from this helper
	if captureType == "Screenshot" then
		return Enum.CaptureType.Screenshot
	end

	return Enum.CaptureType.Video
end

local function toMomentStatus(status: string?) -- 1 equivalent call inferred from this helper
	if status == MomentStatus.Deleted then
		return MomentStatus.Deleted
	end

	return MomentStatus.Public
end

local function toMomentEntityType(entityType: string?): string? -- 1 equivalent call inferred from this helper
	if entityType == "experience" or entityType == "ad" then
		return entityType
	end
	if FFlagMomentsServeEDPVideos and entityType == "edpVideo" then
		return entityType
	end
	return nil
end

local function toEnumItem(dict, value, p)
	if typeof(value) == "EnumItem" then
		return value
	end
	if type(value) ~= "string" then
		return p
	end

	local key = string.match(value, "([^%.]+)$") or value
	local success, result = pcall(function()
		return dict[key]
	end)
	if success and result ~= nil then
		return result
	end
	return p
end

local function toColor3(fontColor)
	if typeof(fontColor) == "Color3" then
		return fontColor
	end
	if type(fontColor) ~= "table" then
		return black
	end

	local r = fontColor.R or fontColor.r or fontColor.Red or fontColor.red or fontColor[1]
	local g = fontColor.G or fontColor.g or fontColor.Green or fontColor.green or fontColor[2]
	local b = fontColor.B or fontColor.b or fontColor.Blue or fontColor.blue or fontColor[3]
	if type(r) ~= "number" or type(g) ~= "number" or type(b) ~= "number" then
		return black
	end

	if r > 1 or g > 1 or b > 1 then
		return Color3.fromRGB(r, g, b)
	end
	return Color3.new(r, g, b)
end

local function toUDim2(position)
	if typeof(position) == "UDim2" then
		return position
	end
	if type(position) ~= "table" then
		return udim
	end

	if type(position[1]) == "number" and type(position[2]) == "number" then
		return UDim2.fromScale(position[1], position[2])
	end

	local x = position.X or position.x
	local y = position.Y or position.y
	if type(x) == "table" and type(y) == "table" then
		return UDim2.new(
			x.Scale or x.scale or 0,
			x.Offset or x.offset or 0,
			y.Scale or y.scale or 0,
			y.Offset or y.offset or 0
		)
	end

	return UDim2.new(
		position.XScale or position.xScale or position.scaleX or position[1] or 0.5,
		position.XOffset or position.xOffset or position.offsetX or position[2] or 0,
		position.YScale or position.yScale or position.scaleY or position[3] or 0.5,
		position.YOffset or position.yOffset or position.offsetY or position[4] or 0
	)
end

local function normalizeTextOverlayEdit(textOverlay)
	if type(textOverlay) ~= "table" then
		return nil
	end

	local textOverlayStyle = textOverlay.textOverlayStyle or {}
	return {
		position = toUDim2(textOverlay.position),
		rotation = if type(textOverlay.rotation) == "number" then textOverlay.rotation else 0,
		scale = if type(textOverlay.scale) == "number" then textOverlay.scale else 1,
		text = if type(textOverlay.text) == "string" then textOverlay.text else "",
		textOverlayStyle = {
			font = toEnumItem(Enum.Font, textOverlayStyle.font, BuilderSansMedium),
			fontColor = toColor3(textOverlayStyle.fontColor),
			fontSize = if type(textOverlayStyle.fontSize) == "number" then textOverlayStyle.fontSize else 16,

			textXAlignment = toEnumItem(Enum.TextXAlignment, textOverlayStyle.textXAlignment, Center),
		},
		zIndex = if type(textOverlay.zIndex) == "number" then textOverlay.zIndex else 1,
	}
end

local function normalizeStickerOverlayEdit(stickerOverlay)
	if type(stickerOverlay) ~= "table" then
		return nil
	end

	if type(stickerOverlay.stickerURI) ~= "string" or stickerOverlay.stickerURI == "" then
		return nil
	end

	return {
		position = toUDim2(stickerOverlay.position),
		rotation = if type(stickerOverlay.rotation) == "number" then stickerOverlay.rotation else 0,
		scale = if type(stickerOverlay.scale) == "number" then stickerOverlay.scale else 1,
		stickerSize = if type(stickerOverlay.stickerSize) == "number" then stickerOverlay.stickerSize else 1,
		stickerURI = if type(stickerOverlay.stickerURI) == "string" then stickerOverlay.stickerURI else "",
		zIndex = if type(stickerOverlay.zIndex) == "number" then stickerOverlay.zIndex else 1,
	}
end

local function normalizeTtsEdit(ttsAudio)
	if type(ttsAudio) ~= "table" then
		return nil
	end
	local assetId = tonumber(ttsAudio.assetId)
	if assetId == nil or assetId <= 0 then
		return nil
	end

	return {
		text = if type(ttsAudio.text) == "string" then ttsAudio.text else "",
		voiceId = if type(ttsAudio.voiceId) == "number" then ttsAudio.voiceId else 0,
		startTime = if type(ttsAudio.startTime) == "number" then ttsAudio.startTime else 0,
		assetId = assetId,
		assetAccessContext = if type(ttsAudio.assetAccessContext) == "string" then ttsAudio.assetAccessContext else nil,
	}
end

local function normalizeCaptureEdits(captureEdits)
	if captureEdits == nil then
		return nil
	end

	local textOverlays
	if type(captureEdits.textOverlays) == "table" then
		local textOverlayEdits = {}
		for _, textOverlay in captureEdits.textOverlays do
			local textOverlayEdit = normalizeTextOverlayEdit(textOverlay)
			if textOverlayEdit ~= nil then
				table.insert(textOverlayEdits, textOverlayEdit)
			end
		end
		if #textOverlayEdits > 0 then
			textOverlays = textOverlayEdits
		end
	end

	local stickerOverlays
	if FFlagMomentsStickerOverlayNormalization() and type(captureEdits.stickerOverlays) == "table" then
		local stickerOverlayEdits = {}
		for _, stickerOverlay in captureEdits.stickerOverlays do
			local stickerOverlayEdit = normalizeStickerOverlayEdit(stickerOverlay)
			if stickerOverlayEdit ~= nil then
				table.insert(stickerOverlayEdits, stickerOverlayEdit)
			end
		end
		if #stickerOverlayEdits > 0 then
			stickerOverlays = stickerOverlayEdits
		end
	end

	local ttsAudios
	if type(captureEdits.ttsAudios) == "table" then
		local ttsEdits = {}
		for _, ttsAudio in captureEdits.ttsAudios do
			local ttsEdit = normalizeTtsEdit(ttsAudio)
			if ttsEdit ~= nil then
				table.insert(ttsEdits, ttsEdit)
			end
		end
		if #ttsEdits > 0 then
			ttsAudios = ttsEdits
		end
	end

	return {
		trim = captureEdits.trim,
		music = captureEdits.music,
		ttsAudios = ttsAudios,
		textOverlays = textOverlays,
		stickerOverlays = stickerOverlays,
	}
end

local function reactionTotal(reactions) -- 1 equivalent call inferred from this helper
	if reactions == nil or reactions.counts == nil then
		return nil
	end

	local sum = 0
	for _, count in reactions.counts do
		sum += count
	end

	return sum
end

local function convertApiMomentToMomentItem(data)
	local captionedAssetMoment = data.captionedAssetMoment

	local postAssetId
	if FFlagMomentsRenderAvatarPostsInFeed then
		postAssetId = if data.postAsset ~= nil then data.postAsset.postAssetId else nil
	end

	local v = FFlagMomentsRenderAvatarPostsInFeed
		and (
			captionedAssetMoment ~= nil and captionedAssetMoment.captureType == "Avatar"
			or data.entityType == "avatar"
		)
		and typeof(postAssetId) == "number"
		and postAssetId > 0
	if FFlagMomentsRenderAvatarPostsInFeed and captionedAssetMoment == nil and v then
		captionedAssetMoment = {
			assetId = 0,
			captureType = "Avatar",
		}
	end
	local owner = data.owner
	local isEdpVideo = if FFlagMomentsServeEDPVideos then data.entityType == "edpVideo" else nil
	local id

	if FFlagMomentsServeEDPVideos and isEdpVideo then
		id = data.id
		if not id then
			if captionedAssetMoment ~= nil and captionedAssetMoment.assetId ~= nil then
				id = tostring(captionedAssetMoment.assetId)
			else
				id = nil
			end
		end
	else
		id = data.entityId or data.id
	end

	local feedItemId = data.feedItemId

	if
		captionedAssetMoment == nil
		or captionedAssetMoment.assetId == nil
		or (not FFlagMomentsServeEDPVideos or not isEdpVideo) and (owner == nil or owner.id == nil)
		or id == nil
		or feedItemId == nil
		or feedItemId == ""
	then
		return nil
	end

	local experienceCta = if data.primaryCta ~= nil then data.primaryCta.experienceCta else nil

	local id2
	if not FFlagMomentsServeEDPVideos then
		id2 = nil
	elseif experienceCta ~= nil then
		id2 = experienceCta.experienceId
	elseif isEdpVideo then
		id2 = tonumber(data.entityId)
	end
	local captureEdits
	if captionedAssetMoment.captureType == "Screenshot" then
		captureEdits = captionedAssetMoment.screenshotCaptureEdits
	else
		captureEdits = captionedAssetMoment.videoCaptureEdits
	end
	local captureEdits2 = normalizeCaptureEdits(captureEdits)
	local status = toMomentStatus(captionedAssetMoment.status or data.status) -- inferred equivalent call
	local state = {
		assetId = captionedAssetMoment.assetId,
		channelId = if FFlagEnableMomentsCommentReporting and type(data.channelId) == "string" and data.channelId ~= ""
			then data.channelId
			else nil,

		creatorId = if not FFlagMomentsServeEDPVideos or owner ~= nil and owner.id ~= nil then owner.id else 0,
		isModerated = captionedAssetMoment.isModerated,
		metadata = {
			assetToken = captionedAssetMoment.assetToken,
			assetTotalDuration = captionedAssetMoment.assetTotalDuration,
			assetAccessContext = captionedAssetMoment.assetAccessContext,
			captureType = toCaptureType(captionedAssetMoment.captureType), -- inferred equivalent call
			description = captionedAssetMoment.caption,
			edits = captureEdits2,
			experienceName = if experienceCta ~= nil then experienceCta.experienceName else nil,
			likeCount = reactionTotal(data.reactions), -- inferred equivalent call
			partnerUploadType = captionedAssetMoment.partnerUploadType,
			placeId = if experienceCta ~= nil then experienceCta.placeId else nil,
			universeId = if FFlagMomentsServeEDPVideos then id2
				elseif experienceCta ~= nil then experienceCta.experienceId
				else nil,
		},

		entityType = if FFlagMomentsServeEDPVideos then toMomentEntityType(data.entityType) else nil, -- inferred equivalent call
		momentId = id,
		postAsset = if FFlagMomentsRenderAvatarPostsInFeed and v then {
				postAssetId = postAssetId,
				isAvatar = true,
			}
			elseif GetFFlagMomentsRenderPostAssets() and data.postAsset ~= nil and data.postAsset.postAssetId ~= nil
			then { postAssetId = data.postAsset.postAssetId }
			else nil,

		recommendationMetadata = {
			feedItemId = feedItemId,
			tracingId = data.feedSessionId,
		},
		status = status,
	}
	if type(data.feedCreatedTime) == "string" and data.feedCreatedTime ~= "" then
		state.createdAt = data.feedCreatedTime
	end

	if FFlagMomentsComments or FFlagMomentsCommentsIxpEnabled then
		local comments = convertApiMomentComments(data.comments)
		if comments ~= nil then
			state.comments = comments
		end
	end

	if FFlagProfileMomentSceneOutfitPoster and captionedAssetMoment.captureType == "Avatar" then
		state.metadata.isMomentScene = true
		local postAsset = data.postAsset
		if state.postAsset == nil and postAsset ~= nil and postAsset.postAssetId ~= nil then
			state.postAsset = { postAssetId = postAsset.postAssetId }
		end
	end
	return state
end

local function convertApiMomentsToMomentItems(list)
	local apiMomentToMomentItems = {}

	if list == nil then
		return apiMomentToMomentItems
	end

	for _, item in ipairs(list) do
		local apiMomentToMomentItem = convertApiMomentToMomentItem(item)
		if apiMomentToMomentItem ~= nil then
			table.insert(apiMomentToMomentItems, apiMomentToMomentItem)
		end
	end

	return apiMomentToMomentItems
end

return convertApiMomentsToMomentItems