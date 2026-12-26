local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = {}

local SongData = {}
SongData.__index = SongData

function SongData.new(data)
	return setmetatable({
		id = (data == nil or data.id == nil) and "" or data.id,
		media_asset_id = (data == nil or data.media_asset_id == nil) and "" or data.media_asset_id,
		title = (data == nil or data.title == nil) and "" or data.title,
		artist = (data == nil or data.artist == nil) and "" or data.artist,
		album = (data == nil or data.album == nil) and "" or data.album,
		album_art_asset_id = if data == nil or data.album_art_asset_id == nil then 0 else data.album_art_asset_id,
		is_private = data ~= nil and data.is_private ~= nil and data.is_private,
		duration = if data == nil or data.duration == nil then 0 else data.duration,
	}, SongData)
end

function SongData:encode(): buffer
	local source = buffer.create(0)
	local v = 0

	if self.id ~= nil and self.id ~= "" then
		source, v = proto.writeTag(source, v, 1, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.id)
	end

	if self.media_asset_id ~= nil and self.media_asset_id ~= "" then
		source, v = proto.writeTag(source, v, 2, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.media_asset_id)
	end

	if self.title ~= nil and self.title ~= "" then
		source, v = proto.writeTag(source, v, 3, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.title)
	end

	if self.artist ~= nil and self.artist ~= "" then
		source, v = proto.writeTag(source, v, 4, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.artist)
	end

	if self.album ~= nil and self.album ~= "" then
		source, v = proto.writeTag(source, v, 5, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.album)
	end

	if self.album_art_asset_id ~= nil and self.album_art_asset_id ~= 0 then
		source, v = proto.writeTag(source, v, 6, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.album_art_asset_id)
	end

	if self.is_private then
		source, v = proto.writeTag(source, v, 7, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, if self.is_private then 1 else 0)
	end

	if self.duration ~= nil and self.duration ~= 0 then
		source, v = proto.writeTag(source, v, 8, proto.wireTypes.i64)
		source, v = proto.writeDouble(source, v, self.duration)
	end

	local buf = buffer.create(v)
	buffer.copy(buf, 0, source, 0, v)
	return buf
end

function SongData.decode(buf: buffer)
	local songData = SongData.new()
	local v = 0

	while v < buffer.len(buf) do
		local tag, v2
		tag, v2, v = proto.readTag(buf, v)

		if v2 == proto.wireTypes.varint then
			if tag == 6 then
				local album_art_asset_id
				album_art_asset_id, v = proto.readVarIntI64(buf, v)
				songData.album_art_asset_id = album_art_asset_id
			elseif tag == 7 then
				local varInt
				varInt, v = proto.readVarInt(buf, v)
				songData.is_private = varInt ~= 0
			else
				local _, v3 = proto.readVarInt(buf, v)
				v = v3
			end
		elseif v2 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				songData.id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				songData.media_asset_id = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				songData.title = buffer.tostring(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				songData.artist = buffer.tostring(buf2)
			elseif tag == 5 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				songData.album = buffer.tostring(buf2)
			else
				local varInt
				varInt, v = proto.readVarInt(buf, v)

				v += varInt
			end
		elseif v2 == proto.wireTypes.i32 then
			local _, v3 = proto.readFixed32(buf, v)
			v = v3
		elseif v2 == proto.wireTypes.i64 then
			if tag == 8 then
				local duration
				duration, v = proto.readDouble(buf, v)
				songData.duration = duration
			else
				local _, v3 = proto.readFixed64(buf, v)
				v = v3
			end
		else
			error("Unsupported wire type: " .. v2)
		end
	end

	return songData
end

function SongData:jsonEncode()
	local v = {}

	if self.id ~= nil and self.id ~= "" then
		v.id = self.id
	end

	if self.media_asset_id ~= nil and self.media_asset_id ~= "" then
		v.mediaAssetId = self.media_asset_id
	end

	if self.title ~= nil and self.title ~= "" then
		v.title = self.title
	end

	if self.artist ~= nil and self.artist ~= "" then
		v.artist = self.artist
	end

	if self.album ~= nil and self.album ~= "" then
		v.album = self.album
	end

	if self.album_art_asset_id ~= nil and self.album_art_asset_id ~= 0 then
		v.albumArtAssetId = self.album_art_asset_id
	end

	if self.is_private then
		v.isPrivate = self.is_private
	end

	if self.duration ~= nil and self.duration ~= 0 then
		v.duration = proto.json.serializeNumber(self.duration)
	end

	return v
end

function SongData:jsonDecode()
	local songData = SongData.new()

	if self.id ~= nil then
		songData.id = self.id
	end

	if self.media_asset_id ~= nil then
		songData.media_asset_id = self.media_asset_id
	end

	if self.mediaAssetId ~= nil then
		songData.media_asset_id = self.mediaAssetId
	end

	if self.title ~= nil then
		songData.title = self.title
	end

	if self.artist ~= nil then
		songData.artist = self.artist
	end

	if self.album ~= nil then
		songData.album = self.album
	end

	if self.album_art_asset_id ~= nil then
		songData.album_art_asset_id = self.album_art_asset_id
	end

	if self.albumArtAssetId ~= nil then
		songData.album_art_asset_id = self.albumArtAssetId
	end

	if self.is_private ~= nil then
		songData.is_private = self.is_private
	end

	if self.isPrivate ~= nil then
		songData.is_private = self.isPrivate
	end

	if self.duration ~= nil then
		songData.duration = proto.json.deserializeNumber(self.duration)
	end

	return songData
end

SongData.descriptor = {
	name = "SongData",
	fullName = "roblox.apppageplatform.shared.v1beta1.SongData",
}

v.SongData = SongData

typeRegistry.default:register(v.SongData)

return { SongData = v.SongData }