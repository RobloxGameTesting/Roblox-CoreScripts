local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsTypes = require(parent.MomentsTypes)
local SharedFlags = require(parent.SharedFlags)
local FFlagMomentsAvatarLookTryOn = SharedFlags.FFlagMomentsAvatarLookTryOn
local FFlagMomentsRenderAvatarPostsInFeed = SharedFlags.FFlagMomentsRenderAvatarPostsInFeed

local textXAlignments = {
	TEXT_X_ALIGNMENT_LEFT = Enum.TextXAlignment.Left,
	TEXT_X_ALIGNMENT_CENTER = Enum.TextXAlignment.Center,
	TEXT_X_ALIGNMENT_RIGHT = Enum.TextXAlignment.Right,
}

local function toEnumFont(text)
	if type(text) ~= "string" then
		return nil
	end
	local text2 = string.match(text, "^ENUMERATED_FONT_(.+)$")
	if text2 == nil or text2 == "INVALID" then
		return nil
	end
	local texts = {}
	for text3 in string.gmatch(text2, "[^_]+") do
		table.insert(texts, string.upper(string.sub(text3, 1, 1)) .. string.lower(string.sub(text3, 2)))
	end
	local success, result = pcall(function()
		return Enum.Font[table.concat(texts)]
	end)
	return if success then result else nil
end

local function durationSeconds(duration) -- 5 equivalent calls inferred from this helper
	if duration == nil then
		return 0
	end
	return (duration.seconds or 0) + (duration.nanos or 0) / 1_000_000_000
end

local function toTrim(trim) -- 1 equivalent call inferred from this helper
	if trim == nil then
		return nil
	end
	local startTime = durationSeconds(trim.offset_duration) -- inferred equivalent call
	local durationSeconds2 = durationSeconds(trim.duration) -- inferred equivalent call
	if durationSeconds2 <= 0 then
		return nil
	end
	return {
		startTime = startTime,
		endTime = startTime + durationSeconds2,
	}
end

local function toTextOverlay(value, data, font)
	local transform = value.transform
	local udim
	if transform ~= nil and transform.position ~= nil then
		udim = UDim2.fromScale(transform.position.x, transform.position.y)
	else
		udim = UDim2.fromScale(0.5, 0.5)
	end
	local font_source = if data.font ~= nil then data.font.font_source else nil
	local font2
	if font_source ~= nil and font_source.type == "enumerated_font" then
		font2 = toEnumFont(font_source.value)
	end

	local font_color = data.font_color

	return {
		position = udim,
		rotation = if transform ~= nil then transform.rotation else 0,
		scale = if transform ~= nil and transform.scale ~= 0 then transform.scale else 1,
		text = data.text,
		textOverlayStyle = {
			font = font2 or font or Enum.Font.BuilderSansMedium,
			fontColor =
				if font_color ~= nil then Color3.new(font_color.r, font_color.g, font_color.b) else Color3.new(0, 0, 0),
			fontSize = if data.font_size > 0 then data.font_size else 16,
			textXAlignment = textXAlignments[data.text_x_alignment] or Enum.TextXAlignment.Center,
		},
		zIndex = if type(value.z_index) == "number" and value.z_index > 0 then value.z_index else 1,
	}
end

local function musicStartTime(slot, value) -- 1 equivalent call inferred from this helper
	local v = if value.source_trim ~= nil then value.source_trim else slot.time_range
	if v ~= nil then
		return durationSeconds(v.offset_duration) -- inferred equivalent call
	end
	return 0
end

local function getTtsAssetAccessContext(edits, asset_id: number) -- 1 equivalent call inferred from this helper
	if edits == nil or edits.ttsAudios == nil then
		return nil
	end
	for _, ttsAudio in edits.ttsAudios do
		if ttsAudio.assetId == asset_id then
			return ttsAudio.assetAccessContext
		end
	end
	return nil
end

local function applyPostMetadata(state, metadata)
	if metadata == nil then
		return
	end
	if metadata.caption ~= nil and metadata.caption ~= "" then
		state.description = metadata.caption
	end
	if metadata.total_duration ~= nil then
		state.assetTotalDuration = durationSeconds(metadata.total_duration) -- inferred equivalent call
	end
	if metadata.origin ~= nil and metadata.origin ~= 0 and metadata.origin ~= "POST_ORIGIN_INVALID" then
		state.hasAuthoritativePartnerUploadType = true
		state.partnerUploadType = metadata.origin == "POST_ORIGIN_INFLUENCER_UPLOAD" and "influencer" or nil
	end
end

local function deriveMomentFromPost(p, p2)
	local clone = table.clone(p.metadata)
	local edits = clone.edits
	local edits2 = {
		stickerOverlays = if edits ~= nil then edits.stickerOverlays else nil,
	}
	local textOverlays = {}
	local ttsAudios = {}
	local asset_id
	local v
	local flag = false

	for _, track in p2.tracks or {} do
		for _, slot in track.slots or {} do
			local content = slot.content
			if content == nil then
				continue
			end

			if content.type == "visual" then
				local value = content.value
				local content2 = value.content
				if content2 ~= nil then
					if content2.type == "video" and asset_id == nil and content2.value.asset_id > 0 then
						asset_id = content2.value.asset_id
						v = Enum.CaptureType.Video
						edits2.trim = toTrim(content2.value.trim) -- inferred equivalent call
					elseif content2.type == "image" and asset_id == nil and content2.value.asset_id > 0 then
						asset_id = content2.value.asset_id
						v = Enum.CaptureType.Screenshot
					elseif FFlagMomentsRenderAvatarPostsInFeed and content2.type == "scene" then
						flag = true
					elseif content2.type == "text_label" then
						local index = #textOverlays + 1
						local textOverlay
						if edits ~= nil and edits.textOverlays ~= nil then
							textOverlay = edits.textOverlays[index]
						end

						local font = if textOverlay ~= nil then textOverlay.textOverlayStyle.font else nil
						table.insert(textOverlays, toTextOverlay(value, content2.value, font))
					end
				end
			elseif content.type == "audio" then
				local value = content.value
				if value.audio_type == "AUDIO_TYPE_MUSIC" and edits2.music == nil and value.asset_id > 0 then
					edits2.music = {
						assetId = value.asset_id,
						startTime = musicStartTime(slot, value), -- inferred equivalent call
					}
				elseif
					value.audio_type == "AUDIO_TYPE_TTS"
					and value.context ~= nil
					and value.context.type == "tts"
					and value.asset_id > 0
				then
					local value2 = value.context.value
					table.insert(ttsAudios, {
						text = value2.text,
						voiceId = value2.voice_id,
						startTime =
							if slot.time_range ~= nil then durationSeconds(slot.time_range.offset_duration) else 0, -- inferred equivalent call

						assetId = value.asset_id,
						assetAccessContext = getTtsAssetAccessContext(edits, value.asset_id), -- inferred equivalent call
					})
				end
			elseif content.type == "experience_annotation" then
				if content.value.universe_id > 0 then
					clone.universeId = content.value.universe_id
				end
				if content.value.place_id > 0 then
					clone.placeId = content.value.place_id
				end
			elseif
				FFlagMomentsAvatarLookTryOn
				and content.type == "avatar_annotation"
				and content.value.outfit_id > 0
			then
				clone.outfitId = content.value.outfit_id
			end
		end
	end

	if (asset_id == nil or v == nil) and (not FFlagMomentsRenderAvatarPostsInFeed or not flag) then
		return nil
	end

	if #textOverlays > 0 then
		edits2.textOverlays = textOverlays
	end
	if #ttsAudios > 0 then
		edits2.ttsAudios = ttsAudios
	end

	applyPostMetadata(clone, p2.metadata)
	if FFlagMomentsRenderAvatarPostsInFeed and v == nil then
		clone.captureType = clone.captureType
	else
		clone.captureType = v
	end

	clone.edits = edits2

	local clone2 = table.clone(p)
	if FFlagMomentsRenderAvatarPostsInFeed and asset_id == nil then
		clone2.assetId = p.assetId
	else
		clone2.assetId = asset_id
	end

	clone2.metadata = clone
	return clone2
end

return deriveMomentFromPost