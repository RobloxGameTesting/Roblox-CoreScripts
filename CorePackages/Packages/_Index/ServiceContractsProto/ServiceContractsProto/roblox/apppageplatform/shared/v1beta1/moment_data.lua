local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local MomentData = {}
MomentData.__index = MomentData

function MomentData.new(data)
	return setmetatable({
		moment_id = if data == nil or data.moment_id == nil then nil else data.moment_id,
		asset_id = if data == nil or data.asset_id == nil then nil else data.asset_id,
		creator_id = if data == nil or data.creator_id == nil then nil else data.creator_id,
		status = if data == nil or data.status == nil then nil else data.status,
		metadata = if data == nil or data.metadata == nil then nil else data.metadata,
	}, MomentData)
end

function MomentData:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.moment_id ~= nil then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.moment_id)
	end

	if self.asset_id ~= nil then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.asset_id)
	end

	if self.creator_id ~= nil then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.creator_id)
	end

	if self.status ~= nil then
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.status)
	end

	if self.metadata ~= nil then
		local buf = self.metadata:encode()
		source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function MomentData.decode(buf: buffer)
	local momentData = MomentData.new()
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
				momentData.moment_id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				momentData.asset_id = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				momentData.creator_id = buffer.tostring(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				momentData.status = buffer.tostring(buf2)
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				momentData.metadata = v.MomentData_MomentMetadata.decode(buf2)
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

	return momentData
end

function MomentData:jsonEncode()
	local v2 = {}

	if self.moment_id ~= nil then
		v2.momentId = self.moment_id
	end

	if self.asset_id ~= nil then
		v2.assetId = self.asset_id
	end

	if self.creator_id ~= nil then
		v2.creatorId = self.creator_id
	end

	if self.status ~= nil then
		v2.status = self.status
	end

	if self.metadata ~= nil then
		v2.metadata = self.metadata:jsonEncode()
	end

	return v2
end

function MomentData:jsonDecode()
	local momentData = MomentData.new()

	if self.moment_id ~= nil then
		momentData.moment_id = self.moment_id
	end

	if self.momentId ~= nil then
		momentData.moment_id = self.momentId
	end

	if self.asset_id ~= nil then
		momentData.asset_id = self.asset_id
	end

	if self.assetId ~= nil then
		momentData.asset_id = self.assetId
	end

	if self.creator_id ~= nil then
		momentData.creator_id = self.creator_id
	end

	if self.creatorId ~= nil then
		momentData.creator_id = self.creatorId
	end

	if self.status ~= nil then
		momentData.status = self.status
	end

	if self.metadata ~= nil then
		momentData.metadata = v.MomentData_MomentMetadata.jsonDecode(self.metadata)
	end

	return momentData
end

MomentData.descriptor = {
	name = "MomentData",
	fullName = "roblox.apppageplatform.shared.v1beta1.MomentData",
}

v.MomentData = MomentData

typeRegistry.default:register(v.MomentData)

local MomentData_MomentMetadata = {}
MomentData_MomentMetadata.__index = MomentData_MomentMetadata

function MomentData_MomentMetadata.new(data)
	return setmetatable({
		asset_total_duration_seconds =
			if data == nil or data.asset_total_duration_seconds == nil then nil else data.asset_total_duration_seconds,
		capture_type = if data == nil or data.capture_type == nil then nil else data.capture_type,
		description = if data == nil or data.description == nil then nil else data.description,
		capture_universe_id = if data == nil or data.capture_universe_id == nil then nil else data.capture_universe_id,
		capture_place_id = if data == nil or data.capture_place_id == nil then nil else data.capture_place_id,
		edits = if data == nil or data.edits == nil then nil else data.edits,
	}, MomentData_MomentMetadata)
end

function MomentData_MomentMetadata:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.asset_total_duration_seconds ~= nil then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.i32)
		source, v2 = proto.writeFloat(source, v2, self.asset_total_duration_seconds)
	end

	if self.capture_type ~= nil then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.capture_type)
	end

	if self.description ~= nil then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.description)
	end

	if self.capture_universe_id ~= nil then
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.capture_universe_id)
	end

	if self.capture_place_id ~= nil then
		source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.capture_place_id)
	end

	if self.edits ~= nil then
		local buf = self.edits:encode()
		source, v2 = proto.writeTag(source, v2, 6, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function MomentData_MomentMetadata.decode(buf: buffer)
	local momentData_MomentMetadata = MomentData_MomentMetadata.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				momentData_MomentMetadata.capture_type = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				momentData_MomentMetadata.description = buffer.tostring(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				momentData_MomentMetadata.capture_universe_id = buffer.tostring(buf2)
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				momentData_MomentMetadata.capture_place_id = buffer.tostring(buf2)
			elseif tag == 6 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				momentData_MomentMetadata.edits = v.MomentData_MomentMetadata_MomentEdits.decode(buf2)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			if tag == 1 then
				local asset_total_duration_seconds
				asset_total_duration_seconds, v2 = proto.readFloat(buf, v2)
				momentData_MomentMetadata.asset_total_duration_seconds = asset_total_duration_seconds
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

	return momentData_MomentMetadata
end

function MomentData_MomentMetadata:jsonEncode()
	local v2 = {}

	if self.asset_total_duration_seconds ~= nil then
		v2.assetTotalDurationSeconds = proto.json.serializeNumber(self.asset_total_duration_seconds)
	end

	if self.capture_type ~= nil then
		v2.captureType = self.capture_type
	end

	if self.description ~= nil then
		v2.description = self.description
	end

	if self.capture_universe_id ~= nil then
		v2.captureUniverseId = self.capture_universe_id
	end

	if self.capture_place_id ~= nil then
		v2.capturePlaceId = self.capture_place_id
	end

	if self.edits ~= nil then
		v2.edits = self.edits:jsonEncode()
	end

	return v2
end

function MomentData_MomentMetadata:jsonDecode()
	local momentData_MomentMetadata = MomentData_MomentMetadata.new()

	if self.asset_total_duration_seconds ~= nil then
		momentData_MomentMetadata.asset_total_duration_seconds = proto.json.deserializeNumber(self.asset_total_duration_seconds)
	end

	if self.assetTotalDurationSeconds ~= nil then
		momentData_MomentMetadata.asset_total_duration_seconds = proto.json.deserializeNumber(self.assetTotalDurationSeconds)
	end

	if self.capture_type ~= nil then
		momentData_MomentMetadata.capture_type = self.capture_type
	end

	if self.captureType ~= nil then
		momentData_MomentMetadata.capture_type = self.captureType
	end

	if self.description ~= nil then
		momentData_MomentMetadata.description = self.description
	end

	if self.capture_universe_id ~= nil then
		momentData_MomentMetadata.capture_universe_id = self.capture_universe_id
	end

	if self.captureUniverseId ~= nil then
		momentData_MomentMetadata.capture_universe_id = self.captureUniverseId
	end

	if self.capture_place_id ~= nil then
		momentData_MomentMetadata.capture_place_id = self.capture_place_id
	end

	if self.capturePlaceId ~= nil then
		momentData_MomentMetadata.capture_place_id = self.capturePlaceId
	end

	if self.edits ~= nil then
		momentData_MomentMetadata.edits = v.MomentData_MomentMetadata_MomentEdits.jsonDecode(self.edits)
	end

	return momentData_MomentMetadata
end

MomentData_MomentMetadata.descriptor = {
	name = "MomentData_MomentMetadata",
	fullName = "roblox.apppageplatform.shared.v1beta1.MomentMetadata",
}

v.MomentData_MomentMetadata = MomentData_MomentMetadata

typeRegistry.default:register(v.MomentData_MomentMetadata)

local MomentData_MomentMetadata_MomentEdits = {}
MomentData_MomentMetadata_MomentEdits.__index = MomentData_MomentMetadata_MomentEdits

function MomentData_MomentMetadata_MomentEdits.new(data)
	return setmetatable({
		music = if data == nil or data.music == nil then nil else data.music,
		trim = if data == nil or data.trim == nil then nil else data.trim,
		text_overlays = if data == nil or data.text_overlays == nil then {} else data.text_overlays,
	}, MomentData_MomentMetadata_MomentEdits)
end

function MomentData_MomentMetadata_MomentEdits:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.music ~= nil then
		local buf = self.music:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.trim ~= nil then
		local buf = self.trim:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.text_overlays ~= nil and #self.text_overlays > 0 then
		for _, text_overlay in self.text_overlays do
			local buf = text_overlay:encode()
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function MomentData_MomentMetadata_MomentEdits.decode(buf: buffer)
	local momentData_MomentMetadata_MomentEdits = MomentData_MomentMetadata_MomentEdits.new()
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
				momentData_MomentMetadata_MomentEdits.music = v.MomentData_MomentMetadata_MomentEdits_MusicEdit.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				momentData_MomentMetadata_MomentEdits.trim = v.MomentData_MomentMetadata_MomentEdits_TrimEdit.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				table.insert(
					momentData_MomentMetadata_MomentEdits.text_overlays,
					v.MomentData_MomentMetadata_MomentEdits_TextOverlay.decode(buf2)
				)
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

	return momentData_MomentMetadata_MomentEdits
end

function MomentData_MomentMetadata_MomentEdits:jsonEncode()
	local v2 = {}

	if self.music ~= nil then
		v2.music = self.music:jsonEncode()
	end

	if self.trim ~= nil then
		v2.trim = self.trim:jsonEncode()
	end

	if self.text_overlays ~= nil and #self.text_overlays > 0 then
		local textOverlays = {}
		for _, text_overlay in self.text_overlays do
			table.insert(textOverlays, text_overlay:jsonEncode())
		end
		v2.textOverlays = textOverlays
	end

	return v2
end

function MomentData_MomentMetadata_MomentEdits:jsonDecode()
	local momentData_MomentMetadata_MomentEdits = MomentData_MomentMetadata_MomentEdits.new()

	if self.music ~= nil then
		momentData_MomentMetadata_MomentEdits.music = v.MomentData_MomentMetadata_MomentEdits_MusicEdit.jsonDecode(self.music)
	end

	if self.trim ~= nil then
		momentData_MomentMetadata_MomentEdits.trim = v.MomentData_MomentMetadata_MomentEdits_TrimEdit.jsonDecode(self.trim)
	end

	if self.text_overlays ~= nil then
		local text_overlays = {}
		for _, text_overlay in self.text_overlays do
			table.insert(text_overlays, v.MomentData_MomentMetadata_MomentEdits_TextOverlay.jsonDecode(text_overlay))
		end

		momentData_MomentMetadata_MomentEdits.text_overlays = text_overlays
	end

	if self.textOverlays ~= nil then
		local text_overlays = {}
		for _, textOverlay in self.textOverlays do
			table.insert(text_overlays, v.MomentData_MomentMetadata_MomentEdits_TextOverlay.jsonDecode(textOverlay))
		end

		momentData_MomentMetadata_MomentEdits.text_overlays = text_overlays
	end

	return momentData_MomentMetadata_MomentEdits
end

MomentData_MomentMetadata_MomentEdits.descriptor = {
	name = "MomentData_MomentMetadata_MomentEdits",
	fullName = "roblox.apppageplatform.shared.v1beta1.MomentEdits",
}

v.MomentData_MomentMetadata_MomentEdits = MomentData_MomentMetadata_MomentEdits

typeRegistry.default:register(v.MomentData_MomentMetadata_MomentEdits)

local MomentData_MomentMetadata_MomentEdits_MusicEdit = {}
MomentData_MomentMetadata_MomentEdits_MusicEdit.__index = MomentData_MomentMetadata_MomentEdits_MusicEdit

function MomentData_MomentMetadata_MomentEdits_MusicEdit.new(p)
	return setmetatable({
		asset_id = if p == nil or p.asset_id == nil then nil else p.asset_id,
		start_time_seconds = if p == nil or p.start_time_seconds == nil then nil else p.start_time_seconds,
	}, MomentData_MomentMetadata_MomentEdits_MusicEdit)
end

function MomentData_MomentMetadata_MomentEdits_MusicEdit:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.asset_id ~= nil then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.asset_id)
	end

	if self.start_time_seconds ~= nil then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.i32)
		source, v2 = proto.writeFloat(source, v2, self.start_time_seconds)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function MomentData_MomentMetadata_MomentEdits_MusicEdit.decode(buf: buffer)
	local momentData_MomentMetadata_MomentEdits_MusicEdit = MomentData_MomentMetadata_MomentEdits_MusicEdit.new()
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
				momentData_MomentMetadata_MomentEdits_MusicEdit.asset_id = buffer.tostring(buf2)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			if tag == 2 then
				local start_time_seconds
				start_time_seconds, v2 = proto.readFloat(buf, v2)
				momentData_MomentMetadata_MomentEdits_MusicEdit.start_time_seconds = start_time_seconds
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

	return momentData_MomentMetadata_MomentEdits_MusicEdit
end

function MomentData_MomentMetadata_MomentEdits_MusicEdit:jsonEncode()
	local v2 = {}

	if self.asset_id ~= nil then
		v2.assetId = self.asset_id
	end

	if self.start_time_seconds ~= nil then
		v2.startTimeSeconds = proto.json.serializeNumber(self.start_time_seconds)
	end

	return v2
end

function MomentData_MomentMetadata_MomentEdits_MusicEdit:jsonDecode()
	local momentData_MomentMetadata_MomentEdits_MusicEdit = MomentData_MomentMetadata_MomentEdits_MusicEdit.new()

	if self.asset_id ~= nil then
		momentData_MomentMetadata_MomentEdits_MusicEdit.asset_id = self.asset_id
	end

	if self.assetId ~= nil then
		momentData_MomentMetadata_MomentEdits_MusicEdit.asset_id = self.assetId
	end

	if self.start_time_seconds ~= nil then
		momentData_MomentMetadata_MomentEdits_MusicEdit.start_time_seconds = proto.json.deserializeNumber(self.start_time_seconds)
	end

	if self.startTimeSeconds ~= nil then
		momentData_MomentMetadata_MomentEdits_MusicEdit.start_time_seconds = proto.json.deserializeNumber(self.startTimeSeconds)
	end

	return momentData_MomentMetadata_MomentEdits_MusicEdit
end

MomentData_MomentMetadata_MomentEdits_MusicEdit.descriptor = {
	name = "MomentData_MomentMetadata_MomentEdits_MusicEdit",
	fullName = "roblox.apppageplatform.shared.v1beta1.MusicEdit",
}

v.MomentData_MomentMetadata_MomentEdits_MusicEdit = MomentData_MomentMetadata_MomentEdits_MusicEdit

typeRegistry.default:register(v.MomentData_MomentMetadata_MomentEdits_MusicEdit)

local MomentData_MomentMetadata_MomentEdits_TrimEdit = {}
MomentData_MomentMetadata_MomentEdits_TrimEdit.__index = MomentData_MomentMetadata_MomentEdits_TrimEdit

function MomentData_MomentMetadata_MomentEdits_TrimEdit.new(p)
	return setmetatable({
		start_time_seconds = if p == nil or p.start_time_seconds == nil then nil else p.start_time_seconds,
		end_time_seconds = if p == nil or p.end_time_seconds == nil then nil else p.end_time_seconds,
	}, MomentData_MomentMetadata_MomentEdits_TrimEdit)
end

function MomentData_MomentMetadata_MomentEdits_TrimEdit:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.start_time_seconds ~= nil then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.i32)
		source, v2 = proto.writeFloat(source, v2, self.start_time_seconds)
	end

	if self.end_time_seconds ~= nil then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.i32)
		source, v2 = proto.writeFloat(source, v2, self.end_time_seconds)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function MomentData_MomentMetadata_MomentEdits_TrimEdit.decode(buf: buffer)
	local momentData_MomentMetadata_MomentEdits_TrimEdit = MomentData_MomentMetadata_MomentEdits_TrimEdit.new()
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
				local start_time_seconds
				start_time_seconds, v2 = proto.readFloat(buf, v2)
				momentData_MomentMetadata_MomentEdits_TrimEdit.start_time_seconds = start_time_seconds
			elseif tag == 2 then
				local end_time_seconds
				end_time_seconds, v2 = proto.readFloat(buf, v2)
				momentData_MomentMetadata_MomentEdits_TrimEdit.end_time_seconds = end_time_seconds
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

	return momentData_MomentMetadata_MomentEdits_TrimEdit
end

function MomentData_MomentMetadata_MomentEdits_TrimEdit:jsonEncode()
	local v2 = {}

	if self.start_time_seconds ~= nil then
		v2.startTimeSeconds = proto.json.serializeNumber(self.start_time_seconds)
	end

	if self.end_time_seconds ~= nil then
		v2.endTimeSeconds = proto.json.serializeNumber(self.end_time_seconds)
	end

	return v2
end

function MomentData_MomentMetadata_MomentEdits_TrimEdit:jsonDecode()
	local momentData_MomentMetadata_MomentEdits_TrimEdit = MomentData_MomentMetadata_MomentEdits_TrimEdit.new()

	if self.start_time_seconds ~= nil then
		momentData_MomentMetadata_MomentEdits_TrimEdit.start_time_seconds = proto.json.deserializeNumber(self.start_time_seconds)
	end

	if self.startTimeSeconds ~= nil then
		momentData_MomentMetadata_MomentEdits_TrimEdit.start_time_seconds = proto.json.deserializeNumber(self.startTimeSeconds)
	end

	if self.end_time_seconds ~= nil then
		momentData_MomentMetadata_MomentEdits_TrimEdit.end_time_seconds = proto.json.deserializeNumber(self.end_time_seconds)
	end

	if self.endTimeSeconds ~= nil then
		momentData_MomentMetadata_MomentEdits_TrimEdit.end_time_seconds = proto.json.deserializeNumber(self.endTimeSeconds)
	end

	return momentData_MomentMetadata_MomentEdits_TrimEdit
end

MomentData_MomentMetadata_MomentEdits_TrimEdit.descriptor = {
	name = "MomentData_MomentMetadata_MomentEdits_TrimEdit",
	fullName = "roblox.apppageplatform.shared.v1beta1.TrimEdit",
}

v.MomentData_MomentMetadata_MomentEdits_TrimEdit = MomentData_MomentMetadata_MomentEdits_TrimEdit

typeRegistry.default:register(v.MomentData_MomentMetadata_MomentEdits_TrimEdit)

local MomentData_MomentMetadata_MomentEdits_TextOverlay = {}
MomentData_MomentMetadata_MomentEdits_TextOverlay.__index = MomentData_MomentMetadata_MomentEdits_TextOverlay

function MomentData_MomentMetadata_MomentEdits_TextOverlay.new(data)
	return setmetatable({
		position = if data == nil or data.position == nil then {} else data.position,
		rotation = if data == nil or data.rotation == nil then nil else data.rotation,
		scale = if data == nil or data.scale == nil then nil else data.scale,
		text = if data == nil or data.text == nil then nil else data.text,
		style = if data == nil or data.style == nil then nil else data.style,
		z_index = if data == nil or data.z_index == nil then nil else data.z_index,
	}, MomentData_MomentMetadata_MomentEdits_TextOverlay)
end

function MomentData_MomentMetadata_MomentEdits_TextOverlay:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.position ~= nil and #self.position > 0 then
		local buf = buffer.create(0)
		local v3 = 0

		for _, v4 in self.position do
			buf, v3 = proto.writeFloat(buf, v3, v4)
		end

		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, v3)
	end

	if self.rotation ~= nil then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.i32)
		source, v2 = proto.writeFloat(source, v2, self.rotation)
	end

	if self.scale ~= nil then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.i32)
		source, v2 = proto.writeFloat(source, v2, self.scale)
	end

	if self.text ~= nil then
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.text)
	end

	if self.style ~= nil then
		local buf = self.style:encode()
		source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.z_index ~= nil then
		source, v2 = proto.writeTag(source, v2, 6, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.z_index)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function MomentData_MomentMetadata_MomentEdits_TextOverlay.decode(buf: buffer)
	local momentData_MomentMetadata_MomentEdits_TextOverlay = MomentData_MomentMetadata_MomentEdits_TextOverlay.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 6 then
				local z_index
				z_index, v2 = proto.readVarIntI32(buf, v2)
				momentData_MomentMetadata_MomentEdits_TextOverlay.z_index = z_index
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				local sum = v2 + varInt

				while sum > v2 do
					local float
					float, v2 = proto.readFloat(buf, v2)
					table.insert(momentData_MomentMetadata_MomentEdits_TextOverlay.position, float)
				end
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				momentData_MomentMetadata_MomentEdits_TextOverlay.text = buffer.tostring(buf2)
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				momentData_MomentMetadata_MomentEdits_TextOverlay.style = v.MomentData_MomentMetadata_MomentEdits_TextOverlay_Style.decode(buf2)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			if tag == 1 then
				local float
				float, v2 = proto.readFloat(buf, v2)
				table.insert(momentData_MomentMetadata_MomentEdits_TextOverlay.position, float)
			elseif tag == 2 then
				local rotation
				rotation, v2 = proto.readFloat(buf, v2)
				momentData_MomentMetadata_MomentEdits_TextOverlay.rotation = rotation
			elseif tag == 3 then
				local scale
				scale, v2 = proto.readFloat(buf, v2)
				momentData_MomentMetadata_MomentEdits_TextOverlay.scale = scale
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

	return momentData_MomentMetadata_MomentEdits_TextOverlay
end

function MomentData_MomentMetadata_MomentEdits_TextOverlay:jsonEncode()
	local v2 = {}

	if self.position ~= nil and #self.position > 0 then
		local position = {}
		for _, v3 in self.position do
			table.insert(position, proto.json.serializeNumber(v3))
		end
		v2.position = position
	end

	if self.rotation ~= nil then
		v2.rotation = proto.json.serializeNumber(self.rotation)
	end

	if self.scale ~= nil then
		v2.scale = proto.json.serializeNumber(self.scale)
	end

	if self.text ~= nil then
		v2.text = self.text
	end

	if self.style ~= nil then
		v2.style = self.style:jsonEncode()
	end

	if self.z_index ~= nil then
		v2.zIndex = self.z_index
	end

	return v2
end

function MomentData_MomentMetadata_MomentEdits_TextOverlay:jsonDecode()
	local momentData_MomentMetadata_MomentEdits_TextOverlay = MomentData_MomentMetadata_MomentEdits_TextOverlay.new()

	if self.position ~= nil then
		local position = {}
		for _, v2 in self.position do
			table.insert(position, proto.json.deserializeNumber(v2))
		end

		momentData_MomentMetadata_MomentEdits_TextOverlay.position = position
	end

	if self.rotation ~= nil then
		momentData_MomentMetadata_MomentEdits_TextOverlay.rotation = proto.json.deserializeNumber(self.rotation)
	end

	if self.scale ~= nil then
		momentData_MomentMetadata_MomentEdits_TextOverlay.scale = proto.json.deserializeNumber(self.scale)
	end

	if self.text ~= nil then
		momentData_MomentMetadata_MomentEdits_TextOverlay.text = self.text
	end

	if self.style ~= nil then
		momentData_MomentMetadata_MomentEdits_TextOverlay.style = v.MomentData_MomentMetadata_MomentEdits_TextOverlay_Style.jsonDecode(self.style)
	end

	if self.z_index ~= nil then
		momentData_MomentMetadata_MomentEdits_TextOverlay.z_index = self.z_index
	end

	if self.zIndex ~= nil then
		momentData_MomentMetadata_MomentEdits_TextOverlay.z_index = self.zIndex
	end

	return momentData_MomentMetadata_MomentEdits_TextOverlay
end

MomentData_MomentMetadata_MomentEdits_TextOverlay.descriptor = {
	name = "MomentData_MomentMetadata_MomentEdits_TextOverlay",
	fullName = "roblox.apppageplatform.shared.v1beta1.TextOverlay",
}

v.MomentData_MomentMetadata_MomentEdits_TextOverlay = MomentData_MomentMetadata_MomentEdits_TextOverlay

typeRegistry.default:register(v.MomentData_MomentMetadata_MomentEdits_TextOverlay)

local MomentData_MomentMetadata_MomentEdits_TextOverlay_Style = {}
MomentData_MomentMetadata_MomentEdits_TextOverlay_Style.__index = MomentData_MomentMetadata_MomentEdits_TextOverlay_Style

function MomentData_MomentMetadata_MomentEdits_TextOverlay_Style.new(data)
	return setmetatable({
		font = if data == nil or data.font == nil then nil else data.font,
		font_color = if data == nil or data.font_color == nil then {} else data.font_color,
		font_size = if data == nil or data.font_size == nil then nil else data.font_size,
		text_x_alignment = if data == nil or data.text_x_alignment == nil then nil else data.text_x_alignment,
	}, MomentData_MomentMetadata_MomentEdits_TextOverlay_Style)
end

function MomentData_MomentMetadata_MomentEdits_TextOverlay_Style:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.font ~= nil then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.font)
	end

	if self.font_color ~= nil and #self.font_color > 0 then
		local buf = buffer.create(0)
		local v3 = 0

		for _, v4 in self.font_color do
			buf, v3 = proto.writeFloat(buf, v3, v4)
		end

		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, v3)
	end

	if self.font_size ~= nil then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.i32)
		source, v2 = proto.writeFloat(source, v2, self.font_size)
	end

	if self.text_x_alignment ~= nil then
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.text_x_alignment)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function MomentData_MomentMetadata_MomentEdits_TextOverlay_Style.decode(buf: buffer)
	local momentData_MomentMetadata_MomentEdits_TextOverlay_Style = MomentData_MomentMetadata_MomentEdits_TextOverlay_Style.new()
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
				momentData_MomentMetadata_MomentEdits_TextOverlay_Style.font = buffer.tostring(buf2)
			elseif tag == 2 then
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				local sum = v2 + varInt

				while sum > v2 do
					local float
					float, v2 = proto.readFloat(buf, v2)
					table.insert(momentData_MomentMetadata_MomentEdits_TextOverlay_Style.font_color, float)
				end
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				momentData_MomentMetadata_MomentEdits_TextOverlay_Style.text_x_alignment = buffer.tostring(buf2)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			if tag == 2 then
				local float
				float, v2 = proto.readFloat(buf, v2)
				table.insert(momentData_MomentMetadata_MomentEdits_TextOverlay_Style.font_color, float)
			elseif tag == 3 then
				local font_size
				font_size, v2 = proto.readFloat(buf, v2)
				momentData_MomentMetadata_MomentEdits_TextOverlay_Style.font_size = font_size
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

	return momentData_MomentMetadata_MomentEdits_TextOverlay_Style
end

function MomentData_MomentMetadata_MomentEdits_TextOverlay_Style:jsonEncode()
	local v2 = {}

	if self.font ~= nil then
		v2.font = self.font
	end

	if self.font_color ~= nil and #self.font_color > 0 then
		local fontColor = {}
		for _, v3 in self.font_color do
			table.insert(fontColor, proto.json.serializeNumber(v3))
		end
		v2.fontColor = fontColor
	end

	if self.font_size ~= nil then
		v2.fontSize = proto.json.serializeNumber(self.font_size)
	end

	if self.text_x_alignment ~= nil then
		v2.textXAlignment = self.text_x_alignment
	end

	return v2
end

function MomentData_MomentMetadata_MomentEdits_TextOverlay_Style:jsonDecode()
	local momentData_MomentMetadata_MomentEdits_TextOverlay_Style = MomentData_MomentMetadata_MomentEdits_TextOverlay_Style.new()

	if self.font ~= nil then
		momentData_MomentMetadata_MomentEdits_TextOverlay_Style.font = self.font
	end

	if self.font_color ~= nil then
		local font_color = {}
		for _, v2 in self.font_color do
			table.insert(font_color, proto.json.deserializeNumber(v2))
		end

		momentData_MomentMetadata_MomentEdits_TextOverlay_Style.font_color = font_color
	end

	if self.fontColor ~= nil then
		local font_color = {}
		for _, v2 in self.fontColor do
			table.insert(font_color, proto.json.deserializeNumber(v2))
		end

		momentData_MomentMetadata_MomentEdits_TextOverlay_Style.font_color = font_color
	end

	if self.font_size ~= nil then
		momentData_MomentMetadata_MomentEdits_TextOverlay_Style.font_size = proto.json.deserializeNumber(self.font_size)
	end

	if self.fontSize ~= nil then
		momentData_MomentMetadata_MomentEdits_TextOverlay_Style.font_size = proto.json.deserializeNumber(self.fontSize)
	end

	if self.text_x_alignment ~= nil then
		momentData_MomentMetadata_MomentEdits_TextOverlay_Style.text_x_alignment = self.text_x_alignment
	end

	if self.textXAlignment ~= nil then
		momentData_MomentMetadata_MomentEdits_TextOverlay_Style.text_x_alignment = self.textXAlignment
	end

	return momentData_MomentMetadata_MomentEdits_TextOverlay_Style
end

MomentData_MomentMetadata_MomentEdits_TextOverlay_Style.descriptor = {
	name = "MomentData_MomentMetadata_MomentEdits_TextOverlay_Style",
	fullName = "roblox.apppageplatform.shared.v1beta1.Style",
}

v.MomentData_MomentMetadata_MomentEdits_TextOverlay_Style = MomentData_MomentMetadata_MomentEdits_TextOverlay_Style

typeRegistry.default:register(v.MomentData_MomentMetadata_MomentEdits_TextOverlay_Style)

return {
	MomentData = v.MomentData,
	MomentData_MomentMetadata = v.MomentData_MomentMetadata,
	MomentData_MomentMetadata_MomentEdits = v.MomentData_MomentMetadata_MomentEdits,
	MomentData_MomentMetadata_MomentEdits_MusicEdit = v.MomentData_MomentMetadata_MomentEdits_MusicEdit,
	MomentData_MomentMetadata_MomentEdits_TrimEdit = v.MomentData_MomentMetadata_MomentEdits_TrimEdit,
	MomentData_MomentMetadata_MomentEdits_TextOverlay = v.MomentData_MomentMetadata_MomentEdits_TextOverlay,
	MomentData_MomentMetadata_MomentEdits_TextOverlay_Style = v.MomentData_MomentMetadata_MomentEdits_TextOverlay_Style,
}