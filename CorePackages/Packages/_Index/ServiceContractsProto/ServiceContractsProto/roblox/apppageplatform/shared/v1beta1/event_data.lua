local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = {}

local custom_options = require(script.Parent.custom_options)

local EventData = {}
EventData.__index = EventData

function EventData.new(data)
	return setmetatable({
		id = (data == nil or data.id == nil) and "" or data.id,
		title = (data == nil or data.title == nil) and "" or data.title,
		subtitle = (data == nil or data.subtitle == nil) and "" or data.subtitle,
		event_start = (data == nil or data.event_start == nil) and "" or data.event_start,
		event_end = (data == nil or data.event_end == nil) and "" or data.event_end,
		user_rsvp = data ~= nil and data.user_rsvp ~= nil and data.user_rsvp,
		media_asset_id = if data == nil or data.media_asset_id == nil then 0 else data.media_asset_id,
		description = (data == nil or data.description == nil) and "" or data.description,
		rsvp_count = if data == nil or data.rsvp_count == nil then 0 else data.rsvp_count,
		place_id = (data == nil or data.place_id == nil) and "" or data.place_id,
	}, EventData)
end

function EventData:encode(): buffer
	local source = buffer.create(0)
	local v = 0

	if self.id ~= nil and self.id ~= "" then
		source, v = proto.writeTag(source, v, 1, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.id)
	end

	if self.title ~= nil and self.title ~= "" then
		source, v = proto.writeTag(source, v, 2, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.title)
	end

	if self.subtitle ~= nil and self.subtitle ~= "" then
		source, v = proto.writeTag(source, v, 3, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.subtitle)
	end

	if self.event_start ~= nil and self.event_start ~= "" then
		source, v = proto.writeTag(source, v, 4, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.event_start)
	end

	if self.event_end ~= nil and self.event_end ~= "" then
		source, v = proto.writeTag(source, v, 5, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.event_end)
	end

	if self.user_rsvp then
		source, v = proto.writeTag(source, v, 6, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, if self.user_rsvp then 1 else 0)
	end

	if self.media_asset_id ~= nil and self.media_asset_id ~= 0 then
		source, v = proto.writeTag(source, v, 7, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.media_asset_id)
	end

	if self.description ~= nil and self.description ~= "" then
		source, v = proto.writeTag(source, v, 8, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.description)
	end

	if self.rsvp_count ~= nil and self.rsvp_count ~= 0 then
		source, v = proto.writeTag(source, v, 9, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.rsvp_count)
	end

	if self.place_id ~= nil and self.place_id ~= "" then
		source, v = proto.writeTag(source, v, 10, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.place_id)
	end

	local buf = buffer.create(v)
	buffer.copy(buf, 0, source, 0, v)
	return buf
end

function EventData.decode(buf: buffer)
	local eventData = EventData.new()
	local v = 0

	while v < buffer.len(buf) do
		local tag, v2
		tag, v2, v = proto.readTag(buf, v)

		if v2 == proto.wireTypes.varint then
			if tag == 6 then
				local varInt
				varInt, v = proto.readVarInt(buf, v)
				eventData.user_rsvp = varInt ~= 0
			elseif tag == 7 then
				local media_asset_id
				media_asset_id, v = proto.readVarIntI64(buf, v)
				eventData.media_asset_id = media_asset_id
			elseif tag == 9 then
				local rsvp_count
				rsvp_count, v = proto.readVarIntI64(buf, v)
				eventData.rsvp_count = rsvp_count
			else
				local _, v3 = proto.readVarInt(buf, v)
				v = v3
			end
		elseif v2 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				eventData.id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				eventData.title = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				eventData.subtitle = buffer.tostring(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				eventData.event_start = buffer.tostring(buf2)
			elseif tag == 5 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				eventData.event_end = buffer.tostring(buf2)
			elseif tag == 8 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				eventData.description = buffer.tostring(buf2)
			elseif tag == 10 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				eventData.place_id = buffer.tostring(buf2)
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

	return eventData
end

function EventData:jsonEncode()
	local v = {}

	if self.id ~= nil and self.id ~= "" then
		v.id = self.id
	end

	if self.title ~= nil and self.title ~= "" then
		v.title = self.title
	end

	if self.subtitle ~= nil and self.subtitle ~= "" then
		v.subtitle = self.subtitle
	end

	if self.event_start ~= nil and self.event_start ~= "" then
		v.eventStart = self.event_start
	end

	if self.event_end ~= nil and self.event_end ~= "" then
		v.eventEnd = self.event_end
	end

	if self.user_rsvp then
		v.userRsvp = self.user_rsvp
	end

	if self.media_asset_id ~= nil and self.media_asset_id ~= 0 then
		v.mediaAssetId = self.media_asset_id
	end

	if self.description ~= nil and self.description ~= "" then
		v.description = self.description
	end

	if self.rsvp_count ~= nil and self.rsvp_count ~= 0 then
		v.rsvpCount = self.rsvp_count
	end

	if self.place_id ~= nil and self.place_id ~= "" then
		v.placeId = self.place_id
	end

	return v
end

function EventData:jsonDecode()
	local eventData = EventData.new()

	if self.id ~= nil then
		eventData.id = self.id
	end

	if self.title ~= nil then
		eventData.title = self.title
	end

	if self.subtitle ~= nil then
		eventData.subtitle = self.subtitle
	end

	if self.event_start ~= nil then
		eventData.event_start = self.event_start
	end

	if self.eventStart ~= nil then
		eventData.event_start = self.eventStart
	end

	if self.event_end ~= nil then
		eventData.event_end = self.event_end
	end

	if self.eventEnd ~= nil then
		eventData.event_end = self.eventEnd
	end

	if self.user_rsvp ~= nil then
		eventData.user_rsvp = self.user_rsvp
	end

	if self.userRsvp ~= nil then
		eventData.user_rsvp = self.userRsvp
	end

	if self.media_asset_id ~= nil then
		eventData.media_asset_id = self.media_asset_id
	end

	if self.mediaAssetId ~= nil then
		eventData.media_asset_id = self.mediaAssetId
	end

	if self.description ~= nil then
		eventData.description = self.description
	end

	if self.rsvp_count ~= nil then
		eventData.rsvp_count = self.rsvp_count
	end

	if self.rsvpCount ~= nil then
		eventData.rsvp_count = self.rsvpCount
	end

	if self.place_id ~= nil then
		eventData.place_id = self.place_id
	end

	if self.placeId ~= nil then
		eventData.place_id = self.placeId
	end

	return eventData
end

EventData.descriptor = {
	name = "EventData",
	fullName = "roblox.apppageplatform.shared.v1beta1.EventData",
}

v.EventData = EventData

typeRegistry.default:register(v.EventData)

return { EventData = v.EventData }