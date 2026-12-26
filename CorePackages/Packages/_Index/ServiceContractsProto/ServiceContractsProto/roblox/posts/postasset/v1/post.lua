local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local duration = require(script.Parent.Parent.Parent.Parent.Parent.google.protobuf.duration)

local Post = {}
Post.__index = Post

function Post.new(p)
	return setmetatable({
		metadata = if p == nil or p.metadata == nil then nil else p.metadata,
		tracks = if p == nil or p.tracks == nil then {} else p.tracks,
	}, Post)
end

function Post:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.metadata ~= nil then
		local buf = self.metadata:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.tracks ~= nil and #self.tracks > 0 then
		for _, track in self.tracks do
			local buf = track:encode()
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function Post.decode(buf: buffer)
	local post = Post.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				post.metadata = v.PostMetadata.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				table.insert(post.tracks, v.Track.decode(buf2))
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return post
end

function Post:jsonEncode()
	local v2 = {}

	if self.metadata ~= nil then
		v2.metadata = self.metadata:jsonEncode()
	end

	if self.tracks ~= nil and #self.tracks > 0 then
		local tracks = {}
		for _, track in self.tracks do
			table.insert(tracks, track:jsonEncode())
		end
		v2.tracks = tracks
	end

	return v2
end

function Post:jsonDecode()
	local post = Post.new()

	if self.metadata ~= nil then
		post.metadata = v.PostMetadata.jsonDecode(self.metadata)
	end

	if self.tracks ~= nil then
		local tracks = {}
		for _, track in self.tracks do
			table.insert(tracks, v.Track.jsonDecode(track))
		end

		post.tracks = tracks
	end

	return post
end

Post.descriptor = {
	name = "Post",
	fullName = "roblox.posts.postasset.v1.Post",
}

v.Post = Post

typeRegistry.default:register(v.Post)

local PostMetadata = {}
PostMetadata.__index = PostMetadata

function PostMetadata.new(data)
	return setmetatable({
		origin = if data == nil or data.origin == nil
			then assert(v.PostOrigin.fromNumber(0), "Enum has no 0 default")
			else data.origin,
		caption = (data == nil or data.caption == nil) and "" or data.caption,
		total_duration = if data == nil or data.total_duration == nil then nil else data.total_duration,
		content_language = (data == nil or data.content_language == nil) and "" or data.content_language,
	}, PostMetadata)
end

function PostMetadata:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if
		self.origin ~= nil
		and (self.origin ~= nil and self.origin ~= 0 or self.origin ~= v.PostOrigin.fromNumber(0))
	then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, v.PostOrigin.toNumber(self.origin))
	end

	if self.caption ~= nil and self.caption ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.caption)
	end

	if self.total_duration ~= nil then
		local buf = self.total_duration:encode()
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.content_language ~= nil and self.content_language ~= "" then
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.content_language)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function PostMetadata.decode(buf: buffer)
	local postMetadata = PostMetadata.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				postMetadata.origin = v.PostOrigin.fromNumber(varIntI32) or varIntI32
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				postMetadata.caption = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				postMetadata.total_duration = duration.Duration.decode(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				postMetadata.content_language = buffer.tostring(buf2)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return postMetadata
end

function PostMetadata:jsonEncode()
	local v2 = {}

	if
		self.origin ~= nil
		and (self.origin ~= nil and self.origin ~= 0 or self.origin ~= v.PostOrigin.fromNumber(0))
	then
		if typeof(self.origin) == "number" then
			v2.origin = self.origin
		else
			v2.origin = v.PostOrigin.toNumber(self.origin)
		end
	end

	if self.caption ~= nil and self.caption ~= "" then
		v2.caption = self.caption
	end

	if self.total_duration ~= nil then
		v2.totalDuration = self.total_duration:jsonEncode()
	end

	if self.content_language ~= nil and self.content_language ~= "" then
		v2.contentLanguage = self.content_language
	end

	return v2
end

function PostMetadata:jsonDecode()
	local postMetadata = PostMetadata.new()

	if self.origin ~= nil then
		if typeof(self.origin) == "number" then
			postMetadata.origin = v.PostOrigin.fromNumber(self.origin) or self.origin
		else
			postMetadata.origin = v.PostOrigin.fromName(self.origin) or self.origin
		end
	end

	if self.caption ~= nil then
		postMetadata.caption = self.caption
	end

	if self.total_duration ~= nil then
		postMetadata.total_duration = duration.Duration.jsonDecode(self.total_duration)
	end

	if self.totalDuration ~= nil then
		postMetadata.total_duration = duration.Duration.jsonDecode(self.totalDuration)
	end

	if self.content_language ~= nil then
		postMetadata.content_language = self.content_language
	end

	if self.contentLanguage ~= nil then
		postMetadata.content_language = self.contentLanguage
	end

	return postMetadata
end

PostMetadata.descriptor = {
	name = "PostMetadata",
	fullName = "roblox.posts.postasset.v1.PostMetadata",
}

v.PostMetadata = PostMetadata

typeRegistry.default:register(v.PostMetadata)

local Track = {}
Track.__index = Track

function Track.new(p)
	return setmetatable({
		type = if p == nil or p.type == nil then assert(v.TrackType.fromNumber(0), "Enum has no 0 default") else p.type,
		slots = if p == nil or p.slots == nil then {} else p.slots,
	}, Track)
end

function Track:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.type ~= nil and (self.type ~= nil and self.type ~= 0 or self.type ~= v.TrackType.fromNumber(0)) then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, v.TrackType.toNumber(self.type))
	end

	if self.slots ~= nil and #self.slots > 0 then
		for _, slot in self.slots do
			local buf = slot:encode()
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function Track.decode(buf: buffer)
	local track = Track.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				track.type = v.TrackType.fromNumber(varIntI32) or varIntI32
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				table.insert(track.slots, v.Slot.decode(buf2))
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return track
end

function Track:jsonEncode()
	local v2 = {}

	if self.type ~= nil and (self.type ~= nil and self.type ~= 0 or self.type ~= v.TrackType.fromNumber(0)) then
		if typeof(self.type) == "number" then
			v2.type = self.type
		else
			v2.type = v.TrackType.toNumber(self.type)
		end
	end

	if self.slots ~= nil and #self.slots > 0 then
		local slots = {}
		for _, slot in self.slots do
			table.insert(slots, slot:jsonEncode())
		end
		v2.slots = slots
	end

	return v2
end

function Track:jsonDecode()
	local track = Track.new()

	if self.type ~= nil then
		if typeof(self.type) == "number" then
			track.type = v.TrackType.fromNumber(self.type) or self.type
		else
			track.type = v.TrackType.fromName(self.type) or self.type
		end
	end

	if self.slots ~= nil then
		local slots = {}
		for _, slot in self.slots do
			table.insert(slots, v.Slot.jsonDecode(slot))
		end

		track.slots = slots
	end

	return track
end

Track.descriptor = {
	name = "Track",
	fullName = "roblox.posts.postasset.v1.Track",
}

v.Track = Track

typeRegistry.default:register(v.Track)

local Slot = {}
Slot.__index = Slot

function Slot.new(data)
	return setmetatable({
		slot_id = (data == nil or data.slot_id == nil) and "" or data.slot_id,
		time_range = if data == nil or data.time_range == nil then nil else data.time_range,
		content = if data == nil or data.content == nil then nil else data.content,
	}, Slot)
end

function Slot:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.slot_id ~= nil and self.slot_id ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.slot_id)
	end

	if self.time_range ~= nil then
		local buf = self.time_range:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.content ~= nil then
		if self.content.type == "visual" then
			local buf = self.content.value:encode()
			source, v2 = proto.writeTag(source, v2, 10, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.content.type == "audio" then
			local buf = self.content.value:encode()
			source, v2 = proto.writeTag(source, v2, 11, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.content.type == "experience_annotation" then
			local buf = self.content.value:encode()
			source, v2 = proto.writeTag(source, v2, 12, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.content.type == "avatar_annotation" then
			local buf = self.content.value:encode()
			source, v2 = proto.writeTag(source, v2, 13, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function Slot.decode(buf: buffer)
	local slot = Slot.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				slot.slot_id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				slot.time_range = v.TimeRange.decode(buf2)
			elseif tag == 10 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				slot.content = { type = "visual", value = v.VisualSlot.decode(buf2) }
			elseif tag == 11 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				slot.content = { type = "audio", value = v.AudioSlot.decode(buf2) }
			elseif tag == 12 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				slot.content = { type = "experience_annotation", value = v.ExperienceAnnotationSlot.decode(buf2) }
			elseif tag == 13 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				slot.content = { type = "avatar_annotation", value = v.AvatarAnnotationSlot.decode(buf2) }
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return slot
end

function Slot:jsonEncode()
	local v2 = {}

	if self.slot_id ~= nil and self.slot_id ~= "" then
		v2.slotId = self.slot_id
	end

	if self.time_range ~= nil then
		v2.timeRange = self.time_range:jsonEncode()
	end

	if self.content ~= nil then
		if self.content.type == "visual" then
			v2.visual = self.content.value:jsonEncode()
		elseif self.content.type == "audio" then
			v2.audio = self.content.value:jsonEncode()
		elseif self.content.type == "experience_annotation" then
			v2.experienceAnnotation = self.content.value:jsonEncode()
		elseif self.content.type == "avatar_annotation" then
			v2.avatarAnnotation = self.content.value:jsonEncode()
		end
	end

	return v2
end

function Slot:jsonDecode()
	local slot = Slot.new()

	if self.slot_id ~= nil then
		slot.slot_id = self.slot_id
	end

	if self.slotId ~= nil then
		slot.slot_id = self.slotId
	end

	if self.time_range ~= nil then
		slot.time_range = v.TimeRange.jsonDecode(self.time_range)
	end

	if self.timeRange ~= nil then
		slot.time_range = v.TimeRange.jsonDecode(self.timeRange)
	end

	if self.visual ~= nil then
		slot.content = { type = "visual", value = v.VisualSlot.jsonDecode(self.visual) }
	end

	if self.audio ~= nil then
		slot.content = { type = "audio", value = v.AudioSlot.jsonDecode(self.audio) }
	end

	if self.experience_annotation ~= nil then
		slot.content = {
			type = "experience_annotation",
			value = v.ExperienceAnnotationSlot.jsonDecode(self.experience_annotation),
		}
	end

	if self.experienceAnnotation ~= nil then
		slot.content = {
			type = "experience_annotation",
			value = v.ExperienceAnnotationSlot.jsonDecode(self.experienceAnnotation),
		}
	end

	if self.avatar_annotation ~= nil then
		slot.content = {
			type = "avatar_annotation",
			value = v.AvatarAnnotationSlot.jsonDecode(self.avatar_annotation),
		}
	end

	if self.avatarAnnotation ~= nil then
		slot.content = { type = "avatar_annotation", value = v.AvatarAnnotationSlot.jsonDecode(self.avatarAnnotation) }
	end

	return slot
end

Slot.descriptor = {
	name = "Slot",
	fullName = "roblox.posts.postasset.v1.Slot",
}

v.Slot = Slot

typeRegistry.default:register(v.Slot)

local VisualSlot = {}
VisualSlot.__index = VisualSlot

function VisualSlot.new(data)
	return setmetatable({
		z_index = if data == nil or data.z_index == nil then 0 else data.z_index,
		transform = if data == nil or data.transform == nil then nil else data.transform,
		content = if data == nil or data.content == nil then nil else data.content,
	}, VisualSlot)
end

function VisualSlot:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.z_index ~= nil and self.z_index ~= 0 then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.z_index)
	end

	if self.transform ~= nil then
		local buf = self.transform:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.content ~= nil then
		if self.content.type == "video" then
			local buf = self.content.value:encode()
			source, v2 = proto.writeTag(source, v2, 10, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.content.type == "image" then
			local buf = self.content.value:encode()
			source, v2 = proto.writeTag(source, v2, 11, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.content.type == "text_label" then
			local buf = self.content.value:encode()
			source, v2 = proto.writeTag(source, v2, 12, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.content.type == "scene" then
			local buf = self.content.value:encode()
			source, v2 = proto.writeTag(source, v2, 13, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function VisualSlot.decode(buf: buffer)
	local visualSlot = VisualSlot.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local z_index
				z_index, v2 = proto.readVarIntI32(buf, v2)
				visualSlot.z_index = z_index
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				visualSlot.transform = v.Transform.decode(buf2)
			elseif tag == 10 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				visualSlot.content = { type = "video", value = v.VideoSlot.decode(buf2) }
			elseif tag == 11 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				visualSlot.content = { type = "image", value = v.ImageSlot.decode(buf2) }
			elseif tag == 12 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				visualSlot.content = { type = "text_label", value = v.TextLabelSlot.decode(buf2) }
			elseif tag == 13 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				visualSlot.content = { type = "scene", value = v.SceneSlot.decode(buf2) }
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return visualSlot
end

function VisualSlot:jsonEncode()
	local v2 = {}

	if self.z_index ~= nil and self.z_index ~= 0 then
		v2.zIndex = self.z_index
	end

	if self.transform ~= nil then
		v2.transform = self.transform:jsonEncode()
	end

	if self.content ~= nil then
		if self.content.type == "video" then
			v2.video = self.content.value:jsonEncode()
		elseif self.content.type == "image" then
			v2.image = self.content.value:jsonEncode()
		elseif self.content.type == "text_label" then
			v2.textLabel = self.content.value:jsonEncode()
		elseif self.content.type == "scene" then
			v2.scene = self.content.value:jsonEncode()
		end
	end

	return v2
end

function VisualSlot:jsonDecode()
	local visualSlot = VisualSlot.new()

	if self.z_index ~= nil then
		visualSlot.z_index = self.z_index
	end

	if self.zIndex ~= nil then
		visualSlot.z_index = self.zIndex
	end

	if self.transform ~= nil then
		visualSlot.transform = v.Transform.jsonDecode(self.transform)
	end

	if self.video ~= nil then
		visualSlot.content = { type = "video", value = v.VideoSlot.jsonDecode(self.video) }
	end

	if self.image ~= nil then
		visualSlot.content = { type = "image", value = v.ImageSlot.jsonDecode(self.image) }
	end

	if self.text_label ~= nil then
		visualSlot.content = { type = "text_label", value = v.TextLabelSlot.jsonDecode(self.text_label) }
	end

	if self.textLabel ~= nil then
		visualSlot.content = { type = "text_label", value = v.TextLabelSlot.jsonDecode(self.textLabel) }
	end

	if self.scene ~= nil then
		visualSlot.content = { type = "scene", value = v.SceneSlot.jsonDecode(self.scene) }
	end

	return visualSlot
end

VisualSlot.descriptor = {
	name = "VisualSlot",
	fullName = "roblox.posts.postasset.v1.VisualSlot",
}

v.VisualSlot = VisualSlot

typeRegistry.default:register(v.VisualSlot)

local VideoSlot = {}
VideoSlot.__index = VideoSlot

function VideoSlot.new(p)
	return setmetatable({
		asset_id = if p == nil or p.asset_id == nil then 0 else p.asset_id,
		trim = if p == nil or p.trim == nil then nil else p.trim,
	}, VideoSlot)
end

function VideoSlot:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.asset_id ~= nil and self.asset_id ~= 0 then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.asset_id)
	end

	if self.trim ~= nil then
		local buf = self.trim:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function VideoSlot.decode(buf: buffer)
	local videoSlot = VideoSlot.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local asset_id
				asset_id, v2 = proto.readVarIntI64(buf, v2)
				videoSlot.asset_id = asset_id
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				videoSlot.trim = v.TimeRange.decode(buf2)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return videoSlot
end

function VideoSlot:jsonEncode()
	local v2 = {}

	if self.asset_id ~= nil and self.asset_id ~= 0 then
		v2.assetId = self.asset_id
	end

	if self.trim ~= nil then
		v2.trim = self.trim:jsonEncode()
	end

	return v2
end

function VideoSlot:jsonDecode()
	local videoSlot = VideoSlot.new()

	if self.asset_id ~= nil then
		videoSlot.asset_id = self.asset_id
	end

	if self.assetId ~= nil then
		videoSlot.asset_id = self.assetId
	end

	if self.trim ~= nil then
		videoSlot.trim = v.TimeRange.jsonDecode(self.trim)
	end

	return videoSlot
end

VideoSlot.descriptor = {
	name = "VideoSlot",
	fullName = "roblox.posts.postasset.v1.VideoSlot",
}

v.VideoSlot = VideoSlot

typeRegistry.default:register(v.VideoSlot)

local ImageSlot = {}
ImageSlot.__index = ImageSlot

function ImageSlot.new(p)
	return setmetatable({
		asset_id = if p == nil or p.asset_id == nil then 0 else p.asset_id,
	}, ImageSlot)
end

function ImageSlot:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.asset_id ~= nil and self.asset_id ~= 0 then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.asset_id)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ImageSlot.decode(buf: buffer)
	local imageSlot = ImageSlot.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local asset_id
				asset_id, v2 = proto.readVarIntI64(buf, v2)
				imageSlot.asset_id = asset_id
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			local varInt
			varInt, v2 = proto.readVarInt(buf, v2)

			v2 += varInt
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return imageSlot
end

function ImageSlot:jsonEncode()
	local v2 = {}

	if self.asset_id ~= nil and self.asset_id ~= 0 then
		v2.assetId = self.asset_id
	end

	return v2
end

function ImageSlot:jsonDecode()
	local imageSlot = ImageSlot.new()

	if self.asset_id ~= nil then
		imageSlot.asset_id = self.asset_id
	end

	if self.assetId ~= nil then
		imageSlot.asset_id = self.assetId
	end

	return imageSlot
end

ImageSlot.descriptor = {
	name = "ImageSlot",
	fullName = "roblox.posts.postasset.v1.ImageSlot",
}

v.ImageSlot = ImageSlot

typeRegistry.default:register(v.ImageSlot)

local TextLabelSlot = {}
TextLabelSlot.__index = TextLabelSlot

function TextLabelSlot.new(data)
	return setmetatable({
		text = (data == nil or data.text == nil) and "" or data.text,
		font = if data == nil or data.font == nil then nil else data.font,
		text_x_alignment = if data == nil or data.text_x_alignment == nil
			then assert(v.TextXAlignment.fromNumber(0), "Enum has no 0 default")
			else data.text_x_alignment,
		font_color = if data == nil or data.font_color == nil then nil else data.font_color,
		font_size = if data == nil or data.font_size == nil then 0 else data.font_size,
	}, TextLabelSlot)
end

function TextLabelSlot:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.text ~= nil and self.text ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.text)
	end

	if self.font ~= nil then
		local buf = self.font:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if
		self.text_x_alignment ~= nil
		and (
			self.text_x_alignment ~= nil and self.text_x_alignment ~= 0
			or self.text_x_alignment ~= v.TextXAlignment.fromNumber(0)
		)
	then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.varint)

		source, v2 = proto.writeVarInt(source, v2, v.TextXAlignment.toNumber(self.text_x_alignment))
	end

	if self.font_color ~= nil then
		local buf = self.font_color:encode()
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.font_size ~= nil and self.font_size ~= 0 then
		source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.i32)
		source, v2 = proto.writeFloat(source, v2, self.font_size)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function TextLabelSlot.decode(buf: buffer)
	local textLabelSlot = TextLabelSlot.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 3 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				textLabelSlot.text_x_alignment = v.TextXAlignment.fromNumber(varIntI32) or varIntI32
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				textLabelSlot.text = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				textLabelSlot.font = v.FontInfo.decode(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				textLabelSlot.font_color = v.Color3.decode(buf2)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			if tag == 5 then
				local font_size
				font_size, v2 = proto.readFloat(buf, v2)
				textLabelSlot.font_size = font_size
			else
				local _, v4 = proto.readFixed32(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return textLabelSlot
end

function TextLabelSlot:jsonEncode()
	local v2 = {}

	if self.text ~= nil and self.text ~= "" then
		v2.text = self.text
	end

	if self.font ~= nil then
		v2.font = self.font:jsonEncode()
	end

	if
		self.text_x_alignment ~= nil
		and (
			self.text_x_alignment ~= nil and self.text_x_alignment ~= 0
			or self.text_x_alignment ~= v.TextXAlignment.fromNumber(0)
		)
	then
		if typeof(self.text_x_alignment) == "number" then
			v2.textXAlignment = self.text_x_alignment
		else
			v2.textXAlignment = v.TextXAlignment.toNumber(self.text_x_alignment)
		end
	end

	if self.font_color ~= nil then
		v2.fontColor = self.font_color:jsonEncode()
	end

	if self.font_size ~= nil and self.font_size ~= 0 then
		v2.fontSize = proto.json.serializeNumber(self.font_size)
	end

	return v2
end

function TextLabelSlot:jsonDecode()
	local textLabelSlot = TextLabelSlot.new()

	if self.text ~= nil then
		textLabelSlot.text = self.text
	end

	if self.font ~= nil then
		textLabelSlot.font = v.FontInfo.jsonDecode(self.font)
	end

	if self.text_x_alignment ~= nil then
		if typeof(self.text_x_alignment) == "number" then
			textLabelSlot.text_x_alignment = v.TextXAlignment.fromNumber(self.text_x_alignment) or self.text_x_alignment
		else
			textLabelSlot.text_x_alignment = v.TextXAlignment.fromName(self.text_x_alignment) or self.text_x_alignment
		end
	end

	if self.textXAlignment ~= nil then
		if typeof(self.textXAlignment) == "number" then
			textLabelSlot.text_x_alignment = v.TextXAlignment.fromNumber(self.textXAlignment) or self.textXAlignment
		else
			textLabelSlot.text_x_alignment = v.TextXAlignment.fromName(self.textXAlignment) or self.textXAlignment
		end
	end

	if self.font_color ~= nil then
		textLabelSlot.font_color = v.Color3.jsonDecode(self.font_color)
	end

	if self.fontColor ~= nil then
		textLabelSlot.font_color = v.Color3.jsonDecode(self.fontColor)
	end

	if self.font_size ~= nil then
		textLabelSlot.font_size = proto.json.deserializeNumber(self.font_size)
	end

	if self.fontSize ~= nil then
		textLabelSlot.font_size = proto.json.deserializeNumber(self.fontSize)
	end

	return textLabelSlot
end

TextLabelSlot.descriptor = {
	name = "TextLabelSlot",
	fullName = "roblox.posts.postasset.v1.TextLabelSlot",
}

v.TextLabelSlot = TextLabelSlot

typeRegistry.default:register(v.TextLabelSlot)

local SceneSlot = {}
SceneSlot.__index = SceneSlot

function SceneSlot.new(p)
	return setmetatable({
		asset_id = if p == nil or p.asset_id == nil then 0 else p.asset_id,
		rbxm_data = if p == nil or p.rbxm_data == nil then buffer.create(0) else p.rbxm_data,
	}, SceneSlot)
end

function SceneSlot:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.asset_id ~= nil and self.asset_id ~= 0 then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.asset_id)
	end

	if self.rbxm_data ~= nil and buffer.len(self.rbxm_data) > 0 then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, self.rbxm_data, buffer.len(self.rbxm_data))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function SceneSlot.decode(buf: buffer)
	local sceneSlot = SceneSlot.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local asset_id
				asset_id, v2 = proto.readVarIntI64(buf, v2)
				sceneSlot.asset_id = asset_id
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local rbxm_data
				rbxm_data, v2 = proto.readBuffer(buf, v2)
				sceneSlot.rbxm_data = rbxm_data
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return sceneSlot
end

function SceneSlot:jsonEncode()
	local v2 = {}

	if self.asset_id ~= nil and self.asset_id ~= 0 then
		v2.assetId = self.asset_id
	end

	if self.rbxm_data ~= nil and buffer.len(self.rbxm_data) > 0 then
		v2.rbxmData = proto.json.serializeBuffer(self.rbxm_data)
	end

	return v2
end

function SceneSlot:jsonDecode()
	local sceneSlot = SceneSlot.new()

	if self.asset_id ~= nil then
		sceneSlot.asset_id = self.asset_id
	end

	if self.assetId ~= nil then
		sceneSlot.asset_id = self.assetId
	end

	if self.rbxm_data ~= nil then
		sceneSlot.rbxm_data = proto.json.deserializeBuffer(self.rbxm_data)
	end

	if self.rbxmData ~= nil then
		sceneSlot.rbxm_data = proto.json.deserializeBuffer(self.rbxmData)
	end

	return sceneSlot
end

SceneSlot.descriptor = {
	name = "SceneSlot",
	fullName = "roblox.posts.postasset.v1.SceneSlot",
}

v.SceneSlot = SceneSlot

typeRegistry.default:register(v.SceneSlot)

local AudioSlot = {}
AudioSlot.__index = AudioSlot

function AudioSlot.new(data)
	return setmetatable({
		asset_id = if data == nil or data.asset_id == nil then 0 else data.asset_id,
		trim = if data == nil or data.trim == nil then nil else data.trim,
		audio_type = if data == nil or data.audio_type == nil
			then assert(v.AudioType.fromNumber(0), "Enum has no 0 default")
			else data.audio_type,
		source_trim = if data == nil or data.source_trim == nil then nil else data.source_trim,
		context = if data == nil or data.context == nil then nil else data.context,
	}, AudioSlot)
end

function AudioSlot:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.asset_id ~= nil and self.asset_id ~= 0 then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.asset_id)
	end

	if self.trim ~= nil then
		local buf = self.trim:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if
		self.audio_type ~= nil
		and (self.audio_type ~= nil and self.audio_type ~= 0 or self.audio_type ~= v.AudioType.fromNumber(0))
	then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, v.AudioType.toNumber(self.audio_type))
	end

	if self.source_trim ~= nil then
		local buf = self.source_trim:encode()
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.context ~= nil and self.context.type == "tts" then
		local buf = self.context.value:encode()
		source, v2 = proto.writeTag(source, v2, 10, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function AudioSlot.decode(buf: buffer)
	local audioSlot = AudioSlot.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local asset_id
				asset_id, v2 = proto.readVarIntI64(buf, v2)
				audioSlot.asset_id = asset_id
			elseif tag == 3 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				audioSlot.audio_type = v.AudioType.fromNumber(varIntI32) or varIntI32
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				audioSlot.trim = v.TimeRange.decode(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				audioSlot.source_trim = v.TimeRange.decode(buf2)
			elseif tag == 10 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				audioSlot.context = { type = "tts", value = v.TtsAudioContext.decode(buf2) }
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return audioSlot
end

function AudioSlot:jsonEncode()
	local v2 = {}

	if self.asset_id ~= nil and self.asset_id ~= 0 then
		v2.assetId = self.asset_id
	end

	if self.trim ~= nil then
		v2.trim = self.trim:jsonEncode()
	end

	if
		self.audio_type ~= nil
		and (self.audio_type ~= nil and self.audio_type ~= 0 or self.audio_type ~= v.AudioType.fromNumber(0))
	then
		if typeof(self.audio_type) == "number" then
			v2.audioType = self.audio_type
		else
			v2.audioType = v.AudioType.toNumber(self.audio_type)
		end
	end

	if self.source_trim ~= nil then
		v2.sourceTrim = self.source_trim:jsonEncode()
	end

	if self.context ~= nil and self.context.type == "tts" then
		v2.tts = self.context.value:jsonEncode()
	end

	return v2
end

function AudioSlot:jsonDecode()
	local audioSlot = AudioSlot.new()

	if self.asset_id ~= nil then
		audioSlot.asset_id = self.asset_id
	end

	if self.assetId ~= nil then
		audioSlot.asset_id = self.assetId
	end

	if self.trim ~= nil then
		audioSlot.trim = v.TimeRange.jsonDecode(self.trim)
	end

	if self.audio_type ~= nil then
		if typeof(self.audio_type) == "number" then
			audioSlot.audio_type = v.AudioType.fromNumber(self.audio_type) or self.audio_type
		else
			audioSlot.audio_type = v.AudioType.fromName(self.audio_type) or self.audio_type
		end
	end

	if self.audioType ~= nil then
		if typeof(self.audioType) == "number" then
			audioSlot.audio_type = v.AudioType.fromNumber(self.audioType) or self.audioType
		else
			audioSlot.audio_type = v.AudioType.fromName(self.audioType) or self.audioType
		end
	end

	if self.source_trim ~= nil then
		audioSlot.source_trim = v.TimeRange.jsonDecode(self.source_trim)
	end

	if self.sourceTrim ~= nil then
		audioSlot.source_trim = v.TimeRange.jsonDecode(self.sourceTrim)
	end

	if self.tts ~= nil then
		audioSlot.context = { type = "tts", value = v.TtsAudioContext.jsonDecode(self.tts) }
	end

	return audioSlot
end

AudioSlot.descriptor = {
	name = "AudioSlot",
	fullName = "roblox.posts.postasset.v1.AudioSlot",
}

v.AudioSlot = AudioSlot

typeRegistry.default:register(v.AudioSlot)

local TtsAudioContext = {}
TtsAudioContext.__index = TtsAudioContext

function TtsAudioContext.new(data)
	return setmetatable({
		text = (data == nil or data.text == nil) and "" or data.text,
		voice_id = if data == nil or data.voice_id == nil then 0 else data.voice_id,
		pitch = if data == nil or data.pitch == nil then 0 else data.pitch,
		speed = if data == nil or data.speed == nil then 0 else data.speed,
	}, TtsAudioContext)
end

function TtsAudioContext:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.text ~= nil and self.text ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.text)
	end

	if self.voice_id ~= nil and self.voice_id ~= 0 then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.voice_id)
	end

	if self.pitch ~= nil and self.pitch ~= 0 then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.i64)
		source, v2 = proto.writeDouble(source, v2, self.pitch)
	end

	if self.speed ~= nil and self.speed ~= 0 then
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.i64)
		source, v2 = proto.writeDouble(source, v2, self.speed)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function TtsAudioContext.decode(buf: buffer)
	local ttsAudioContext = TtsAudioContext.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 2 then
				local voice_id
				voice_id, v2 = proto.readVarIntI64(buf, v2)
				ttsAudioContext.voice_id = voice_id
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				ttsAudioContext.text = buffer.tostring(buf2)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			if tag == 3 then
				local pitch
				pitch, v2 = proto.readDouble(buf, v2)
				ttsAudioContext.pitch = pitch
			elseif tag == 4 then
				local speed
				speed, v2 = proto.readDouble(buf, v2)
				ttsAudioContext.speed = speed
			else
				local _, v4 = proto.readFixed64(buf, v2)
				v2 = v4
			end
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return ttsAudioContext
end

function TtsAudioContext:jsonEncode()
	local v2 = {}

	if self.text ~= nil and self.text ~= "" then
		v2.text = self.text
	end

	if self.voice_id ~= nil and self.voice_id ~= 0 then
		v2.voiceId = self.voice_id
	end

	if self.pitch ~= nil and self.pitch ~= 0 then
		v2.pitch = proto.json.serializeNumber(self.pitch)
	end

	if self.speed ~= nil and self.speed ~= 0 then
		v2.speed = proto.json.serializeNumber(self.speed)
	end

	return v2
end

function TtsAudioContext:jsonDecode()
	local ttsAudioContext = TtsAudioContext.new()

	if self.text ~= nil then
		ttsAudioContext.text = self.text
	end

	if self.voice_id ~= nil then
		ttsAudioContext.voice_id = self.voice_id
	end

	if self.voiceId ~= nil then
		ttsAudioContext.voice_id = self.voiceId
	end

	if self.pitch ~= nil then
		ttsAudioContext.pitch = proto.json.deserializeNumber(self.pitch)
	end

	if self.speed ~= nil then
		ttsAudioContext.speed = proto.json.deserializeNumber(self.speed)
	end

	return ttsAudioContext
end

TtsAudioContext.descriptor = {
	name = "TtsAudioContext",
	fullName = "roblox.posts.postasset.v1.TtsAudioContext",
}

v.TtsAudioContext = TtsAudioContext

typeRegistry.default:register(v.TtsAudioContext)

local ExperienceAnnotationSlot = {}
ExperienceAnnotationSlot.__index = ExperienceAnnotationSlot

function ExperienceAnnotationSlot.new(p)
	return setmetatable({
		universe_id = if p == nil or p.universe_id == nil then 0 else p.universe_id,
		place_id = if p == nil or p.place_id == nil then 0 else p.place_id,
	}, ExperienceAnnotationSlot)
end

function ExperienceAnnotationSlot:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.universe_id ~= nil and self.universe_id ~= 0 then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.universe_id)
	end

	if self.place_id ~= nil and self.place_id ~= 0 then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.place_id)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ExperienceAnnotationSlot.decode(buf: buffer)
	local experienceAnnotationSlot = ExperienceAnnotationSlot.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local universe_id
				universe_id, v2 = proto.readVarIntI64(buf, v2)
				experienceAnnotationSlot.universe_id = universe_id
			elseif tag == 2 then
				local place_id
				place_id, v2 = proto.readVarIntI64(buf, v2)
				experienceAnnotationSlot.place_id = place_id
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			local varInt
			varInt, v2 = proto.readVarInt(buf, v2)

			v2 += varInt
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return experienceAnnotationSlot
end

function ExperienceAnnotationSlot:jsonEncode()
	local v2 = {}

	if self.universe_id ~= nil and self.universe_id ~= 0 then
		v2.universeId = self.universe_id
	end

	if self.place_id ~= nil and self.place_id ~= 0 then
		v2.placeId = self.place_id
	end

	return v2
end

function ExperienceAnnotationSlot:jsonDecode()
	local experienceAnnotationSlot = ExperienceAnnotationSlot.new()

	if self.universe_id ~= nil then
		experienceAnnotationSlot.universe_id = self.universe_id
	end

	if self.universeId ~= nil then
		experienceAnnotationSlot.universe_id = self.universeId
	end

	if self.place_id ~= nil then
		experienceAnnotationSlot.place_id = self.place_id
	end

	if self.placeId ~= nil then
		experienceAnnotationSlot.place_id = self.placeId
	end

	return experienceAnnotationSlot
end

ExperienceAnnotationSlot.descriptor = {
	name = "ExperienceAnnotationSlot",
	fullName = "roblox.posts.postasset.v1.ExperienceAnnotationSlot",
}

v.ExperienceAnnotationSlot = ExperienceAnnotationSlot

typeRegistry.default:register(v.ExperienceAnnotationSlot)

local AvatarAnnotationSlot = {}
AvatarAnnotationSlot.__index = AvatarAnnotationSlot

function AvatarAnnotationSlot.new(p)
	return setmetatable({
		outfit_id = if p == nil or p.outfit_id == nil then 0 else p.outfit_id,
	}, AvatarAnnotationSlot)
end

function AvatarAnnotationSlot:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.outfit_id ~= nil and self.outfit_id ~= 0 then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.outfit_id)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function AvatarAnnotationSlot.decode(buf: buffer)
	local avatarAnnotationSlot = AvatarAnnotationSlot.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local outfit_id
				outfit_id, v2 = proto.readVarIntI64(buf, v2)
				avatarAnnotationSlot.outfit_id = outfit_id
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			local varInt
			varInt, v2 = proto.readVarInt(buf, v2)

			v2 += varInt
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return avatarAnnotationSlot
end

function AvatarAnnotationSlot:jsonEncode()
	local v2 = {}

	if self.outfit_id ~= nil and self.outfit_id ~= 0 then
		v2.outfitId = self.outfit_id
	end

	return v2
end

function AvatarAnnotationSlot:jsonDecode()
	local avatarAnnotationSlot = AvatarAnnotationSlot.new()

	if self.outfit_id ~= nil then
		avatarAnnotationSlot.outfit_id = self.outfit_id
	end

	if self.outfitId ~= nil then
		avatarAnnotationSlot.outfit_id = self.outfitId
	end

	return avatarAnnotationSlot
end

AvatarAnnotationSlot.descriptor = {
	name = "AvatarAnnotationSlot",
	fullName = "roblox.posts.postasset.v1.AvatarAnnotationSlot",
}

v.AvatarAnnotationSlot = AvatarAnnotationSlot

typeRegistry.default:register(v.AvatarAnnotationSlot)

local TimeRange = {}
TimeRange.__index = TimeRange

function TimeRange.new(p)
	return setmetatable({
		offset_duration = if p == nil or p.offset_duration == nil then nil else p.offset_duration,
		duration = if p == nil or p.duration == nil then nil else p.duration,
	}, TimeRange)
end

function TimeRange:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.offset_duration ~= nil then
		local buf = self.offset_duration:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.duration ~= nil then
		local buf = self.duration:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function TimeRange.decode(buf: buffer)
	local timeRange = TimeRange.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				timeRange.offset_duration = duration.Duration.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				timeRange.duration = duration.Duration.decode(buf2)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return timeRange
end

function TimeRange:jsonEncode()
	local v2 = {}

	if self.offset_duration ~= nil then
		v2.offsetDuration = self.offset_duration:jsonEncode()
	end

	if self.duration ~= nil then
		v2.duration = self.duration:jsonEncode()
	end

	return v2
end

function TimeRange:jsonDecode()
	local timeRange = TimeRange.new()

	if self.offset_duration ~= nil then
		timeRange.offset_duration = duration.Duration.jsonDecode(self.offset_duration)
	end

	if self.offsetDuration ~= nil then
		timeRange.offset_duration = duration.Duration.jsonDecode(self.offsetDuration)
	end

	if self.duration ~= nil then
		timeRange.duration = duration.Duration.jsonDecode(self.duration)
	end

	return timeRange
end

TimeRange.descriptor = {
	name = "TimeRange",
	fullName = "roblox.posts.postasset.v1.TimeRange",
}

v.TimeRange = TimeRange

typeRegistry.default:register(v.TimeRange)

local Transform = {}
Transform.__index = Transform

function Transform.new(data)
	return setmetatable({
		position = if data == nil or data.position == nil then nil else data.position,
		rotation = if data == nil or data.rotation == nil then 0 else data.rotation,
		scale = if data == nil or data.scale == nil then 0 else data.scale,
	}, Transform)
end

function Transform:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.position ~= nil then
		local buf = self.position:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.rotation ~= nil and self.rotation ~= 0 then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.i32)
		source, v2 = proto.writeFloat(source, v2, self.rotation)
	end

	if self.scale ~= nil and self.scale ~= 0 then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.i32)
		source, v2 = proto.writeFloat(source, v2, self.scale)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function Transform.decode(buf: buffer)
	local transform = Transform.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				transform.position = v.Vec2.decode(buf2)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			if tag == 2 then
				local rotation
				rotation, v2 = proto.readFloat(buf, v2)
				transform.rotation = rotation
			elseif tag == 3 then
				local scale
				scale, v2 = proto.readFloat(buf, v2)
				transform.scale = scale
			else
				local _, v4 = proto.readFixed32(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return transform
end

function Transform:jsonEncode()
	local v2 = {}

	if self.position ~= nil then
		v2.position = self.position:jsonEncode()
	end

	if self.rotation ~= nil and self.rotation ~= 0 then
		v2.rotation = proto.json.serializeNumber(self.rotation)
	end

	if self.scale ~= nil and self.scale ~= 0 then
		v2.scale = proto.json.serializeNumber(self.scale)
	end

	return v2
end

function Transform:jsonDecode()
	local transform = Transform.new()

	if self.position ~= nil then
		transform.position = v.Vec2.jsonDecode(self.position)
	end

	if self.rotation ~= nil then
		transform.rotation = proto.json.deserializeNumber(self.rotation)
	end

	if self.scale ~= nil then
		transform.scale = proto.json.deserializeNumber(self.scale)
	end

	return transform
end

Transform.descriptor = {
	name = "Transform",
	fullName = "roblox.posts.postasset.v1.Transform",
}

v.Transform = Transform

typeRegistry.default:register(v.Transform)

local Vec2 = {}
Vec2.__index = Vec2

function Vec2.new(vector)
	return setmetatable({
		x = if vector == nil or vector.x == nil then 0 else vector.x,
		y = if vector == nil or vector.y == nil then 0 else vector.y,
	}, Vec2)
end

function Vec2:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.x ~= nil and self.x ~= 0 then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.i32)
		source, v2 = proto.writeFloat(source, v2, self.x)
	end

	if self.y ~= nil and self.y ~= 0 then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.i32)
		source, v2 = proto.writeFloat(source, v2, self.y)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function Vec2.decode(buf: buffer)
	local vec2 = Vec2.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			local varInt
			varInt, v2 = proto.readVarInt(buf, v2)

			v2 += varInt
		elseif v3 == proto.wireTypes.i32 then
			if tag == 1 then
				local x
				x, v2 = proto.readFloat(buf, v2)
				vec2.x = x
			elseif tag == 2 then
				local y
				y, v2 = proto.readFloat(buf, v2)
				vec2.y = y
			else
				local _, v4 = proto.readFixed32(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return vec2
end

function Vec2:jsonEncode()
	local v2 = {}

	if self.x ~= nil and self.x ~= 0 then
		v2.x = proto.json.serializeNumber(self.x)
	end

	if self.y ~= nil and self.y ~= 0 then
		v2.y = proto.json.serializeNumber(self.y)
	end

	return v2
end

function Vec2:jsonDecode()
	local vec2 = Vec2.new()

	if self.x ~= nil then
		vec2.x = proto.json.deserializeNumber(self.x)
	end

	if self.y ~= nil then
		vec2.y = proto.json.deserializeNumber(self.y)
	end

	return vec2
end

Vec2.descriptor = {
	name = "Vec2",
	fullName = "roblox.posts.postasset.v1.Vec2",
}

v.Vec2 = Vec2

typeRegistry.default:register(v.Vec2)

local Color3 = {}
Color3.__index = Color3

function Color3.new(data)
	return setmetatable({
		r = if data == nil or data.r == nil then 0 else data.r,
		g = if data == nil or data.g == nil then 0 else data.g,
		b = if data == nil or data.b == nil then 0 else data.b,
	}, Color3)
end

function Color3:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.r ~= nil and self.r ~= 0 then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.i32)
		source, v2 = proto.writeFloat(source, v2, self.r)
	end

	if self.g ~= nil and self.g ~= 0 then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.i32)
		source, v2 = proto.writeFloat(source, v2, self.g)
	end

	if self.b ~= nil and self.b ~= 0 then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.i32)
		source, v2 = proto.writeFloat(source, v2, self.b)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function Color3.decode(buf: buffer)
	local color3 = Color3.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			local varInt
			varInt, v2 = proto.readVarInt(buf, v2)

			v2 += varInt
		elseif v3 == proto.wireTypes.i32 then
			if tag == 1 then
				local r
				r, v2 = proto.readFloat(buf, v2)
				color3.r = r
			elseif tag == 2 then
				local g
				g, v2 = proto.readFloat(buf, v2)
				color3.g = g
			elseif tag == 3 then
				local b
				b, v2 = proto.readFloat(buf, v2)
				color3.b = b
			else
				local _, v4 = proto.readFixed32(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return color3
end

function Color3:jsonEncode()
	local v2 = {}

	if self.r ~= nil and self.r ~= 0 then
		v2.r = proto.json.serializeNumber(self.r)
	end

	if self.g ~= nil and self.g ~= 0 then
		v2.g = proto.json.serializeNumber(self.g)
	end

	if self.b ~= nil and self.b ~= 0 then
		v2.b = proto.json.serializeNumber(self.b)
	end

	return v2
end

function Color3:jsonDecode()
	local color3 = Color3.new()

	if self.r ~= nil then
		color3.r = proto.json.deserializeNumber(self.r)
	end

	if self.g ~= nil then
		color3.g = proto.json.deserializeNumber(self.g)
	end

	if self.b ~= nil then
		color3.b = proto.json.deserializeNumber(self.b)
	end

	return color3
end

Color3.descriptor = {
	name = "Color3",
	fullName = "roblox.posts.postasset.v1.Color3",
}

v.Color3 = Color3

typeRegistry.default:register(v.Color3)

local FontInfo = {}
FontInfo.__index = FontInfo

function FontInfo.new(p)
	return setmetatable({
		font_source = if p == nil or p.font_source == nil then nil else p.font_source,
	}, FontInfo)
end

function FontInfo:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.font_source ~= nil then
		if self.font_source.type == "enumerated_font" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)

			source, v2 = proto.writeVarInt(source, v2, v.EnumeratedFont.toNumber(self.font_source.value))
		elseif self.font_source.type == "family_asset_id" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.varint)
			source, v2 = proto.writeVarInt(source, v2, self.font_source.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function FontInfo.decode(buf: buffer)
	local fontInfo = FontInfo.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				fontInfo.font_source = {
					type = "enumerated_font",
					value = v.EnumeratedFont.fromNumber(varIntI32) or varIntI32,
				}
			elseif tag == 2 then
				local varIntI64
				varIntI64, v2 = proto.readVarIntI64(buf, v2)
				fontInfo.font_source = { type = "family_asset_id", value = varIntI64 }
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			local varInt
			varInt, v2 = proto.readVarInt(buf, v2)

			v2 += varInt
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return fontInfo
end

function FontInfo:jsonEncode()
	local v2 = {}

	if self.font_source ~= nil then
		if self.font_source.type == "enumerated_font" then
			if typeof(self.font_source.value) == "number" then
				v2.enumeratedFont = self.font_source.value
			else
				v2.enumeratedFont = v.EnumeratedFont.toNumber(self.font_source.value)
			end
		elseif self.font_source.type == "family_asset_id" then
			v2.familyAssetId = self.font_source.value
		end
	end

	return v2
end

function FontInfo.jsonDecode(data)
	local fontInfo = FontInfo.new()

	if data.enumerated_font ~= nil then
		fontInfo.font_source = {
			type = "enumerated_font",
			value = if typeof(data.enumerated_font) == "number"
				then v.EnumeratedFont.fromNumber(data.enumerated_font) or data.enumerated_font
				else v.EnumeratedFont.fromName(data.enumerated_font) or data.enumerated_font,
		}
	end

	if data.enumeratedFont ~= nil then
		fontInfo.font_source = {
			type = "enumerated_font",
			value = if typeof(data.enumeratedFont) == "number"
				then v.EnumeratedFont.fromNumber(data.enumeratedFont) or data.enumeratedFont
				else v.EnumeratedFont.fromName(data.enumeratedFont) or data.enumeratedFont,
		}
	end

	if data.family_asset_id ~= nil then
		fontInfo.font_source = { type = "family_asset_id", value = data.family_asset_id }
	end

	if data.familyAssetId ~= nil then
		fontInfo.font_source = { type = "family_asset_id", value = data.familyAssetId }
	end

	return fontInfo
end

FontInfo.descriptor = {
	name = "FontInfo",
	fullName = "roblox.posts.postasset.v1.FontInfo",
}

v.FontInfo = FontInfo

typeRegistry.default:register(v.FontInfo)

v.PostOrigin = {
	fromNumber = function(value: number): string?
		if value == 0 then
			return "POST_ORIGIN_INVALID"
		elseif value == 1 then
			return "POST_ORIGIN_CAPTURE_VIDEO"
		elseif value == 2 then
			return "POST_ORIGIN_CAPTURE_SCREENSHOT"
		elseif value == 3 then
			return "POST_ORIGIN_INFLUENCER_UPLOAD"
		elseif value == 4 then
			return "POST_ORIGIN_AVATAR"
		end
		return nil
	end,

	toNumber = function(origin)
		if origin == "POST_ORIGIN_INVALID" then
			return 0
		elseif origin == "POST_ORIGIN_CAPTURE_VIDEO" then
			return 1
		elseif origin == "POST_ORIGIN_CAPTURE_SCREENSHOT" then
			return 2
		elseif origin == "POST_ORIGIN_INFLUENCER_UPLOAD" then
			return 3
		elseif origin == "POST_ORIGIN_AVATAR" then
			return 4
		end
		return origin
	end,

	fromName = function(origin: string): string?
		if origin == "POST_ORIGIN_INVALID" then
			return "POST_ORIGIN_INVALID"
		elseif origin == "POST_ORIGIN_CAPTURE_VIDEO" then
			return "POST_ORIGIN_CAPTURE_VIDEO"
		elseif origin == "POST_ORIGIN_CAPTURE_SCREENSHOT" then
			return "POST_ORIGIN_CAPTURE_SCREENSHOT"
		elseif origin == "POST_ORIGIN_INFLUENCER_UPLOAD" then
			return "POST_ORIGIN_INFLUENCER_UPLOAD"
		elseif origin == "POST_ORIGIN_AVATAR" then
			return "POST_ORIGIN_AVATAR"
		end
		return nil
	end,
}

v.TrackType = {
	fromNumber = function(value: number): string?
		if value == 0 then
			return "TRACK_TYPE_INVALID"
		elseif value == 1 then
			return "TRACK_TYPE_VISUAL"
		elseif value == 2 then
			return "TRACK_TYPE_AUDIO"
		elseif value == 3 then
			return "TRACK_TYPE_ANNOTATION"
		end
		return nil
	end,

	toNumber = function(kind: string)
		if kind == "TRACK_TYPE_INVALID" then
			return 0
		elseif kind == "TRACK_TYPE_VISUAL" then
			return 1
		elseif kind == "TRACK_TYPE_AUDIO" then
			return 2
		elseif kind == "TRACK_TYPE_ANNOTATION" then
			return 3
		end
		return kind
	end,

	fromName = function(kind: string): string?
		if kind == "TRACK_TYPE_INVALID" then
			return "TRACK_TYPE_INVALID"
		elseif kind == "TRACK_TYPE_VISUAL" then
			return "TRACK_TYPE_VISUAL"
		elseif kind == "TRACK_TYPE_AUDIO" then
			return "TRACK_TYPE_AUDIO"
		elseif kind == "TRACK_TYPE_ANNOTATION" then
			return "TRACK_TYPE_ANNOTATION"
		end
		return nil
	end,
}

v.AudioType = {
	fromNumber = function(value: number): string?
		if value == 0 then
			return "AUDIO_TYPE_INVALID"
		elseif value == 1 then
			return "AUDIO_TYPE_MUSIC"
		elseif value == 2 then
			return "AUDIO_TYPE_TTS"
		elseif value == 3 then
			return "AUDIO_TYPE_VOICE_OVER"
		end
		return nil
	end,

	toNumber = function(audio_type)
		if audio_type == "AUDIO_TYPE_INVALID" then
			return 0
		elseif audio_type == "AUDIO_TYPE_MUSIC" then
			return 1
		elseif audio_type == "AUDIO_TYPE_TTS" then
			return 2
		elseif audio_type == "AUDIO_TYPE_VOICE_OVER" then
			return 3
		end
		return audio_type
	end,

	fromName = function(kind: string): string?
		if kind == "AUDIO_TYPE_INVALID" then
			return "AUDIO_TYPE_INVALID"
		elseif kind == "AUDIO_TYPE_MUSIC" then
			return "AUDIO_TYPE_MUSIC"
		elseif kind == "AUDIO_TYPE_TTS" then
			return "AUDIO_TYPE_TTS"
		elseif kind == "AUDIO_TYPE_VOICE_OVER" then
			return "AUDIO_TYPE_VOICE_OVER"
		end
		return nil
	end,
}

v.EnumeratedFont = {
	fromNumber = function(value: number): string?
		if value == 0 then
			return "ENUMERATED_FONT_INVALID"
		elseif value == 1 then
			return "ENUMERATED_FONT_GOTHAM_BOLD"
		elseif value == 2 then
			return "ENUMERATED_FONT_GOTHAM_BLACK"
		elseif value == 3 then
			return "ENUMERATED_FONT_SOURCE_SANS"
		elseif value == 4 then
			return "ENUMERATED_FONT_SOURCE_SANS_BOLD"
		elseif value == 5 then
			return "ENUMERATED_FONT_FREDOKA_ONE"
		elseif value == 6 then
			return "ENUMERATED_FONT_BANGERS"
		elseif value == 7 then
			return "ENUMERATED_FONT_BUILDER_SANS_MEDIUM"
		elseif value == 8 then
			return "ENUMERATED_FONT_LUCKIEST_GUY"
		elseif value == 9 then
			return "ENUMERATED_FONT_PERMANENT_MARKER"
		elseif value == 10 then
			return "ENUMERATED_FONT_CREEPSTER"
		elseif value == 11 then
			return "ENUMERATED_FONT_ARCADE"
		elseif value == 12 then
			return "ENUMERATED_FONT_SCI_FI"
		elseif value == 13 then
			return "ENUMERATED_FONT_INDIE_FLOWER"
		elseif value == 14 then
			return "ENUMERATED_FONT_GRENZE_GOTISCH"
		elseif value == 15 then
			return "ENUMERATED_FONT_SPECIAL_ELITE"
		end
		return nil
	end,

	toNumber = function(kind: string)
		if kind == "ENUMERATED_FONT_INVALID" then
			return 0
		elseif kind == "ENUMERATED_FONT_GOTHAM_BOLD" then
			return 1
		elseif kind == "ENUMERATED_FONT_GOTHAM_BLACK" then
			return 2
		elseif kind == "ENUMERATED_FONT_SOURCE_SANS" then
			return 3
		elseif kind == "ENUMERATED_FONT_SOURCE_SANS_BOLD" then
			return 4
		elseif kind == "ENUMERATED_FONT_FREDOKA_ONE" then
			return 5
		elseif kind == "ENUMERATED_FONT_BANGERS" then
			return 6
		elseif kind == "ENUMERATED_FONT_BUILDER_SANS_MEDIUM" then
			return 7
		elseif kind == "ENUMERATED_FONT_LUCKIEST_GUY" then
			return 8
		elseif kind == "ENUMERATED_FONT_PERMANENT_MARKER" then
			return 9
		elseif kind == "ENUMERATED_FONT_CREEPSTER" then
			return 10
		elseif kind == "ENUMERATED_FONT_ARCADE" then
			return 11
		elseif kind == "ENUMERATED_FONT_SCI_FI" then
			return 12
		elseif kind == "ENUMERATED_FONT_INDIE_FLOWER" then
			return 13
		elseif kind == "ENUMERATED_FONT_GRENZE_GOTISCH" then
			return 14
		elseif kind == "ENUMERATED_FONT_SPECIAL_ELITE" then
			return 15
		end
		return kind
	end,

	fromName = function(font: string): string?
		if font == "ENUMERATED_FONT_INVALID" then
			return "ENUMERATED_FONT_INVALID"
		elseif font == "ENUMERATED_FONT_GOTHAM_BOLD" then
			return "ENUMERATED_FONT_GOTHAM_BOLD"
		elseif font == "ENUMERATED_FONT_GOTHAM_BLACK" then
			return "ENUMERATED_FONT_GOTHAM_BLACK"
		elseif font == "ENUMERATED_FONT_SOURCE_SANS" then
			return "ENUMERATED_FONT_SOURCE_SANS"
		elseif font == "ENUMERATED_FONT_SOURCE_SANS_BOLD" then
			return "ENUMERATED_FONT_SOURCE_SANS_BOLD"
		elseif font == "ENUMERATED_FONT_FREDOKA_ONE" then
			return "ENUMERATED_FONT_FREDOKA_ONE"
		elseif font == "ENUMERATED_FONT_BANGERS" then
			return "ENUMERATED_FONT_BANGERS"
		elseif font == "ENUMERATED_FONT_BUILDER_SANS_MEDIUM" then
			return "ENUMERATED_FONT_BUILDER_SANS_MEDIUM"
		elseif font == "ENUMERATED_FONT_LUCKIEST_GUY" then
			return "ENUMERATED_FONT_LUCKIEST_GUY"
		elseif font == "ENUMERATED_FONT_PERMANENT_MARKER" then
			return "ENUMERATED_FONT_PERMANENT_MARKER"
		elseif font == "ENUMERATED_FONT_CREEPSTER" then
			return "ENUMERATED_FONT_CREEPSTER"
		elseif font == "ENUMERATED_FONT_ARCADE" then
			return "ENUMERATED_FONT_ARCADE"
		elseif font == "ENUMERATED_FONT_SCI_FI" then
			return "ENUMERATED_FONT_SCI_FI"
		elseif font == "ENUMERATED_FONT_INDIE_FLOWER" then
			return "ENUMERATED_FONT_INDIE_FLOWER"
		elseif font == "ENUMERATED_FONT_GRENZE_GOTISCH" then
			return "ENUMERATED_FONT_GRENZE_GOTISCH"
		elseif font == "ENUMERATED_FONT_SPECIAL_ELITE" then
			return "ENUMERATED_FONT_SPECIAL_ELITE"
		end
		return nil
	end,
}

v.TextXAlignment = {
	fromNumber = function(value: number): string?
		if value == 0 then
			return "TEXT_X_ALIGNMENT_INVALID"
		elseif value == 1 then
			return "TEXT_X_ALIGNMENT_LEFT"
		elseif value == 2 then
			return "TEXT_X_ALIGNMENT_CENTER"
		elseif value == 3 then
			return "TEXT_X_ALIGNMENT_RIGHT"
		end
		return nil
	end,

	toNumber = function(text_x_alignment)
		if text_x_alignment == "TEXT_X_ALIGNMENT_INVALID" then
			return 0
		elseif text_x_alignment == "TEXT_X_ALIGNMENT_LEFT" then
			return 1
		elseif text_x_alignment == "TEXT_X_ALIGNMENT_CENTER" then
			return 2
		elseif text_x_alignment == "TEXT_X_ALIGNMENT_RIGHT" then
			return 3
		end
		return text_x_alignment
	end,

	fromName = function(kind: string): string?
		if kind == "TEXT_X_ALIGNMENT_INVALID" then
			return "TEXT_X_ALIGNMENT_INVALID"
		elseif kind == "TEXT_X_ALIGNMENT_LEFT" then
			return "TEXT_X_ALIGNMENT_LEFT"
		elseif kind == "TEXT_X_ALIGNMENT_CENTER" then
			return "TEXT_X_ALIGNMENT_CENTER"
		elseif kind == "TEXT_X_ALIGNMENT_RIGHT" then
			return "TEXT_X_ALIGNMENT_RIGHT"
		end
		return nil
	end,
}

return {
	Post = v.Post,
	PostMetadata = v.PostMetadata,
	Track = v.Track,
	Slot = v.Slot,
	VisualSlot = v.VisualSlot,
	VideoSlot = v.VideoSlot,
	ImageSlot = v.ImageSlot,
	TextLabelSlot = v.TextLabelSlot,
	SceneSlot = v.SceneSlot,
	AudioSlot = v.AudioSlot,
	TtsAudioContext = v.TtsAudioContext,
	ExperienceAnnotationSlot = v.ExperienceAnnotationSlot,
	AvatarAnnotationSlot = v.AvatarAnnotationSlot,
	TimeRange = v.TimeRange,
	Transform = v.Transform,
	Vec2 = v.Vec2,
	Color3 = v.Color3,
	FontInfo = v.FontInfo,
	PostOrigin = v.PostOrigin,
	TrackType = v.TrackType,
	AudioType = v.AudioType,
	EnumeratedFont = v.EnumeratedFont,
	TextXAlignment = v.TextXAlignment,
}