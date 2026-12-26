local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local MomentsTypes = require(parent.MomentsTypes)

local FFlagMomentsTTSDraftRestore = require(MomentsCreation.Flags.FFlagMomentsTTSDraftRestore)

local function encodeUDim2(position: UDim2) -- 2 equivalent calls inferred from this helper
	return {
		xScale = position.X.Scale,
		xOffset = position.X.Offset,
		yScale = position.Y.Scale,
		yOffset = position.Y.Offset,
	}
end

local function encodeColor3(color: Color3) -- 1 equivalent call inferred from this helper
	return { r = color.R, g = color.G, b = color.B }
end

local function encodeTextOverlay(data)
	local textOverlayStyle = data.textOverlayStyle
	return {
		position = encodeUDim2(data.position), -- inferred equivalent call
		rotation = data.rotation,
		scale = data.scale,
		text = data.text,
		zIndex = data.zIndex,
		textOverlayStyle = {
			font = textOverlayStyle.font.Name,
			fontColor = encodeColor3(textOverlayStyle.fontColor), -- inferred equivalent call
			fontSize = textOverlayStyle.fontSize,
			textXAlignment = textOverlayStyle.textXAlignment.Name,
		},
	}
end

local function encodeStickerOverlay(data) -- 1 equivalent call inferred from this helper
	return {
		stickerURI = data.stickerURI,
		position = encodeUDim2(data.position), -- inferred equivalent call
		stickerSize = data.stickerSize,
		rotation = data.rotation,
		scale = data.scale,
		zIndex = data.zIndex,
	}
end

local function encodeVoice(voice) -- 1 equivalent call inferred from this helper
	return {
		text = voice.text,
		voiceId = voice.voiceId,
		startTime = voice.startTime,
	}
end

local function serialize(data)
	local edits = data.edits

	local edits2 = {
		trim = edits.trim,
		music = edits.music,
	}

	if edits.text then
		local text = {}
		for _, data2 in edits.text do
			table.insert(text, encodeTextOverlay(data2))
		end
		edits2.text = text
	end

	if edits.sticker then
		local sticker = {}
		for _, data2 in edits.sticker do
			table.insert(sticker, encodeStickerOverlay(data2)) -- inferred equivalent call
		end
		edits2.sticker = sticker
	end

	if FFlagMomentsTTSDraftRestore and edits.voice then
		edits2.voice = encodeVoice(edits.voice) -- inferred equivalent call
	end

	return {
		userId = data.userId,
		captureRef = {
			localId = data.captureRef.localId,
			captureType = data.captureRef.captureType.Name,
		},
		description = data.description,
		commentsEnabled = data.commentsEnabled,
		edits = edits2,
		lastSaveTime = data.lastSaveTime,
	}
end

local function decodeUDim2(position): UDim2?
	if type(position) ~= "table" then
		return nil
	end

	if
		type(position.xScale) ~= "number"
		or type(position.xOffset) ~= "number"
		or type(position.yScale) ~= "number"
		or type(position.yOffset) ~= "number"
	then
		return nil
	end
	return UDim2.new(position.xScale, position.xOffset, position.yScale, position.yOffset)
end

local function decodeColor3(fontColor): Color3? -- 1 equivalent call inferred from this helper
	if type(fontColor) ~= "table" then
		return nil
	end
	if type(fontColor.r) ~= "number" or type(fontColor.g) ~= "number" or type(fontColor.b) ~= "number" then
		return nil
	end
	return Color3.new(fontColor.r, fontColor.g, fontColor.b)
end

local function safeDecodeEnum(dict, value) -- 3 equivalent calls inferred from this helper
	if type(value) ~= "string" then
		return nil
	end
	local success, result = pcall(function()
		return dict[value]
	end)
	return if success then result else nil
end

local function decodeTextOverlay(data)
	if type(data) ~= "table" or type(data.textOverlayStyle) ~= "table" then
		return nil
	end

	local textOverlayStyle = data.textOverlayStyle
	local position = decodeUDim2(data.position)
	local font = safeDecodeEnum(Enum.Font, textOverlayStyle.font) -- inferred equivalent call
	local fontColor = decodeColor3(textOverlayStyle.fontColor) -- inferred equivalent call
	local textXAlignment = safeDecodeEnum(Enum.TextXAlignment, textOverlayStyle.textXAlignment) -- inferred equivalent call

	local v

	if position == nil or font == nil or fontColor == nil or textXAlignment == nil then
		v = nil
	else
		if
			type(data.rotation) ~= "number"
			or type(data.scale) ~= "number"
			or type(data.text) ~= "string"
			or type(data.zIndex) ~= "number"
			or type(textOverlayStyle.fontSize) ~= "number"
		then
			return nil
		end

		v = {
			position = position,
			rotation = data.rotation,
			scale = data.scale,
			text = data.text,
			zIndex = data.zIndex,
			textOverlayStyle = {
				font = font,
				fontColor = fontColor,
				fontSize = textOverlayStyle.fontSize,
				textXAlignment = textXAlignment,
			},
		}
	end

	return v
end

local function decodeStickerOverlay(data)
	if type(data) ~= "table" then
		return nil
	end

	local position = decodeUDim2(data.position)
	if position == nil then
		return nil
	end

	if data.stickerURI ~= nil and type(data.stickerURI) ~= "string" then
		return nil
	end

	if
		type(data.stickerSize) ~= "number"
		or type(data.rotation) ~= "number"
		or type(data.scale) ~= "number"
		or type(data.zIndex) ~= "number"
	then
		return nil
	end

	return {
		stickerURI = data.stickerURI,
		position = position,
		stickerSize = data.stickerSize,
		rotation = data.rotation,
		scale = data.scale,
		zIndex = data.zIndex,
	}
end

local function decodeTrim(trim)
	if type(trim) ~= "table" then
		return nil
	end

	if type(trim.startTime) ~= "number" or type(trim.endTime) ~= "number" then
		return nil
	end

	return {
		startTime = trim.startTime,
		endTime = trim.endTime,
	}
end

local function decodeMusic(music)
	if type(music) ~= "table" then
		return nil
	end

	if type(music.assetId) ~= "number" or type(music.startTime) ~= "number" then
		return nil
	end

	return {
		assetId = music.assetId,
		startTime = music.startTime,
	}
end

local function decodeVoice(voice)
	if type(voice) ~= "table" then
		return nil
	end

	if
		type(voice.text) ~= "string"
		or voice.text == ""
		or type(voice.voiceId) ~= "number"
		or type(voice.startTime) ~= "number"
	then
		return nil
	end

	return {
		text = voice.text,
		voiceId = voice.voiceId,
		startTime = voice.startTime,
	}
end

local function deserialize(data)
	if type(data) ~= "table" then
		return nil
	end

	local captureRef = data.captureRef
	if type(captureRef) ~= "table" or type(captureRef.localId) ~= "string" or captureRef.localId == "" then
		return nil
	end
	local captureType = safeDecodeEnum(Enum.CaptureType, captureRef.captureType) -- inferred equivalent call
	if captureType == nil then
		return nil
	end

	local edits = data.edits
	if type(edits) ~= "table" then
		return nil
	end

	local edits2 = {}

	if edits.trim ~= nil then
		local trim = decodeTrim(edits.trim)
		if trim == nil then
			return nil
		end
		edits2.trim = trim
	end

	if edits.music ~= nil then
		local music = decodeMusic(edits.music)
		if music == nil then
			return nil
		end
		edits2.music = music
	end

	if edits.text ~= nil then
		if type(edits.text) ~= "table" then
			return nil
		end
		local text = {}
		for _, data2 in edits.text do
			local textOverlay = decodeTextOverlay(data2)
			if textOverlay == nil then
				return nil
			end
			table.insert(text, textOverlay)
		end
		edits2.text = text
	end

	if edits.sticker ~= nil then
		if type(edits.sticker) ~= "table" then
			return nil
		end
		local sticker = {}
		for _, data2 in edits.sticker do
			local stickerOverlay = decodeStickerOverlay(data2)
			if stickerOverlay == nil then
				return nil
			end
			table.insert(sticker, stickerOverlay)
		end
		edits2.sticker = sticker
	end

	if FFlagMomentsTTSDraftRestore and edits.voice ~= nil then
		edits2.voice = decodeVoice(edits.voice)
	end

	if type(data.userId) ~= "string" then
		return nil
	end
	if data.description ~= nil and type(data.description) ~= "string" then
		return nil
	end
	if data.commentsEnabled ~= nil and type(data.commentsEnabled) ~= "boolean" then
		return nil
	end
	if type(data.lastSaveTime) ~= "number" then
		return nil
	end

	return {
		userId = data.userId,
		captureRef = {
			localId = captureRef.localId,
			captureType = captureType,
		},
		description = data.description,
		commentsEnabled = data.commentsEnabled,
		edits = edits2,
		lastSaveTime = data.lastSaveTime,
	}
end

return {
	serialize = serialize,
	deserialize = deserialize,
}