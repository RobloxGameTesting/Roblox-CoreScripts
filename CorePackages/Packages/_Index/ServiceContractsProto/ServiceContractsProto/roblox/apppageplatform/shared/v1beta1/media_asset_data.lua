local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = {}

local MediaAssetData = {}
MediaAssetData.__index = MediaAssetData

function MediaAssetData.new(data)
	return setmetatable({
		image_id = (data == nil or data.image_id == nil) and "" or data.image_id,
		asset_type_id = if data == nil or data.asset_type_id == nil then 0 else data.asset_type_id,
		video_hash = (data == nil or data.video_hash == nil) and "" or data.video_hash,
		video_id = (data == nil or data.video_id == nil) and "" or data.video_id,
		video_title = (data == nil or data.video_title == nil) and "" or data.video_title,
	}, MediaAssetData)
end

function MediaAssetData:encode(): buffer
	local source = buffer.create(0)
	local v = 0

	if self.image_id ~= nil and self.image_id ~= "" then
		source, v = proto.writeTag(source, v, 1, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.image_id)
	end

	if self.asset_type_id ~= nil and self.asset_type_id ~= 0 then
		source, v = proto.writeTag(source, v, 2, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.asset_type_id)
	end

	if self.video_hash ~= nil and self.video_hash ~= "" then
		source, v = proto.writeTag(source, v, 3, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.video_hash)
	end

	if self.video_id ~= nil and self.video_id ~= "" then
		source, v = proto.writeTag(source, v, 4, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.video_id)
	end

	if self.video_title ~= nil and self.video_title ~= "" then
		source, v = proto.writeTag(source, v, 5, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.video_title)
	end

	local buf = buffer.create(v)
	buffer.copy(buf, 0, source, 0, v)
	return buf
end

function MediaAssetData.decode(buf: buffer)
	local mediaAssetData = MediaAssetData.new()
	local v = 0

	while v < buffer.len(buf) do
		local tag, v2
		tag, v2, v = proto.readTag(buf, v)

		if v2 == proto.wireTypes.varint then
			if tag == 2 then
				local asset_type_id
				asset_type_id, v = proto.readVarIntI64(buf, v)
				mediaAssetData.asset_type_id = asset_type_id
			else
				local _, v3 = proto.readVarInt(buf, v)
				v = v3
			end
		elseif v2 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				mediaAssetData.image_id = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				mediaAssetData.video_hash = buffer.tostring(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				mediaAssetData.video_id = buffer.tostring(buf2)
			elseif tag == 5 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				mediaAssetData.video_title = buffer.tostring(buf2)
			else
				local varInt
				varInt, v = proto.readVarInt(buf, v)

				v += varInt
			end
		elseif v2 == proto.wireTypes.i32 then
			local _, v3 = proto.readFixed32(buf, v)
			v = v3
		elseif v2 == proto.wireTypes.i64 then
			local _, v3 = proto.readFixed64(buf, v)
			v = v3
		else
			error("Unsupported wire type: " .. v2)
		end
	end

	return mediaAssetData
end

function MediaAssetData:jsonEncode()
	local v = {}

	if self.image_id ~= nil and self.image_id ~= "" then
		v.imageId = self.image_id
	end

	if self.asset_type_id ~= nil and self.asset_type_id ~= 0 then
		v.assetTypeId = self.asset_type_id
	end

	if self.video_hash ~= nil and self.video_hash ~= "" then
		v.videoHash = self.video_hash
	end

	if self.video_id ~= nil and self.video_id ~= "" then
		v.videoId = self.video_id
	end

	if self.video_title ~= nil and self.video_title ~= "" then
		v.videoTitle = self.video_title
	end

	return v
end

function MediaAssetData:jsonDecode()
	local mediaAssetData = MediaAssetData.new()

	if self.image_id ~= nil then
		mediaAssetData.image_id = self.image_id
	end

	if self.imageId ~= nil then
		mediaAssetData.image_id = self.imageId
	end

	if self.asset_type_id ~= nil then
		mediaAssetData.asset_type_id = self.asset_type_id
	end

	if self.assetTypeId ~= nil then
		mediaAssetData.asset_type_id = self.assetTypeId
	end

	if self.video_hash ~= nil then
		mediaAssetData.video_hash = self.video_hash
	end

	if self.videoHash ~= nil then
		mediaAssetData.video_hash = self.videoHash
	end

	if self.video_id ~= nil then
		mediaAssetData.video_id = self.video_id
	end

	if self.videoId ~= nil then
		mediaAssetData.video_id = self.videoId
	end

	if self.video_title ~= nil then
		mediaAssetData.video_title = self.video_title
	end

	if self.videoTitle ~= nil then
		mediaAssetData.video_title = self.videoTitle
	end

	return mediaAssetData
end

MediaAssetData.descriptor = {
	name = "MediaAssetData",
	fullName = "roblox.apppageplatform.shared.v1beta1.MediaAssetData",
}

v.MediaAssetData = MediaAssetData

typeRegistry.default:register(v.MediaAssetData)

return { MediaAssetData = v.MediaAssetData }