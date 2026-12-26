local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = {}

local timestamp = require(script.Parent.Parent.Parent.Parent.Parent.google.protobuf.timestamp)
local custom_options = require(script.Parent.custom_options)

local BadgeData = {}
BadgeData.__index = BadgeData

function BadgeData.new(data)
	return setmetatable({
		id = if data == nil or data.id == nil then 0 else data.id,
		display_name = (data == nil or data.display_name == nil) and "" or data.display_name,
		display_icon_image_id =
			if data == nil or data.display_icon_image_id == nil then 0 else data.display_icon_image_id,
		display_description = (data == nil or data.display_description == nil) and "" or data.display_description,
		total_awarded_count = if data == nil or data.total_awarded_count == nil then 0 else data.total_awarded_count,
		past_day_awarded_count =
			if data == nil or data.past_day_awarded_count == nil then 0 else data.past_day_awarded_count,
		rarity = (data == nil or data.rarity == nil) and "" or data.rarity,
		badge_type_label = (data == nil or data.badge_type_label == nil) and "" or data.badge_type_label,
		created_time = if data == nil or data.created_time == nil then nil else data.created_time,
		updated_time = if data == nil or data.updated_time == nil then nil else data.updated_time,
		is_earned_by_user = data ~= nil and data.is_earned_by_user ~= nil and data.is_earned_by_user,
		awarded_time = if data == nil or data.awarded_time == nil then nil else data.awarded_time,
	}, BadgeData)
end

function BadgeData:encode(): buffer
	local source = buffer.create(0)
	local v = 0

	if self.id ~= nil and self.id ~= 0 then
		source, v = proto.writeTag(source, v, 1, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.id)
	end

	if self.display_name ~= nil and self.display_name ~= "" then
		source, v = proto.writeTag(source, v, 2, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.display_name)
	end

	if self.display_icon_image_id ~= nil and self.display_icon_image_id ~= 0 then
		source, v = proto.writeTag(source, v, 3, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.display_icon_image_id)
	end

	if self.display_description ~= nil and self.display_description ~= "" then
		source, v = proto.writeTag(source, v, 4, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.display_description)
	end

	if self.total_awarded_count ~= nil and self.total_awarded_count ~= 0 then
		source, v = proto.writeTag(source, v, 5, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.total_awarded_count)
	end

	if self.past_day_awarded_count ~= nil and self.past_day_awarded_count ~= 0 then
		source, v = proto.writeTag(source, v, 6, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.past_day_awarded_count)
	end

	if self.rarity ~= nil and self.rarity ~= "" then
		source, v = proto.writeTag(source, v, 7, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.rarity)
	end

	if self.badge_type_label ~= nil and self.badge_type_label ~= "" then
		source, v = proto.writeTag(source, v, 8, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.badge_type_label)
	end

	if self.created_time ~= nil then
		local buf = self.created_time:encode()
		source, v = proto.writeTag(source, v, 9, proto.wireTypes.lengthDelimited)
		source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
	end

	if self.updated_time ~= nil then
		local buf = self.updated_time:encode()
		source, v = proto.writeTag(source, v, 10, proto.wireTypes.lengthDelimited)
		source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
	end

	if self.is_earned_by_user then
		source, v = proto.writeTag(source, v, 11, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, if self.is_earned_by_user then 1 else 0)
	end

	if self.awarded_time ~= nil then
		local buf = self.awarded_time:encode()
		source, v = proto.writeTag(source, v, 12, proto.wireTypes.lengthDelimited)
		source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
	end

	local buf = buffer.create(v)
	buffer.copy(buf, 0, source, 0, v)
	return buf
end

function BadgeData.decode(buf: buffer)
	local badgeData = BadgeData.new()
	local v = 0

	while v < buffer.len(buf) do
		local tag, v2
		tag, v2, v = proto.readTag(buf, v)

		if v2 == proto.wireTypes.varint then
			if tag == 1 then
				local id
				id, v = proto.readVarIntI64(buf, v)
				badgeData.id = id
			elseif tag == 3 then
				local display_icon_image_id
				display_icon_image_id, v = proto.readVarIntI64(buf, v)
				badgeData.display_icon_image_id = display_icon_image_id
			elseif tag == 5 then
				local total_awarded_count
				total_awarded_count, v = proto.readVarIntI64(buf, v)
				badgeData.total_awarded_count = total_awarded_count
			elseif tag == 6 then
				local past_day_awarded_count
				past_day_awarded_count, v = proto.readVarIntI64(buf, v)
				badgeData.past_day_awarded_count = past_day_awarded_count
			elseif tag == 11 then
				local varInt
				varInt, v = proto.readVarInt(buf, v)
				badgeData.is_earned_by_user = varInt ~= 0
			else
				local _, v3 = proto.readVarInt(buf, v)
				v = v3
			end
		elseif v2 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				badgeData.display_name = buffer.tostring(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				badgeData.display_description = buffer.tostring(buf2)
			elseif tag == 7 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				badgeData.rarity = buffer.tostring(buf2)
			elseif tag == 8 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				badgeData.badge_type_label = buffer.tostring(buf2)
			elseif tag == 9 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				badgeData.created_time = timestamp.Timestamp.decode(buf2)
			elseif tag == 10 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				badgeData.updated_time = timestamp.Timestamp.decode(buf2)
			elseif tag == 12 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				badgeData.awarded_time = timestamp.Timestamp.decode(buf2)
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

	return badgeData
end

function BadgeData:jsonEncode()
	local v = {}

	if self.id ~= nil and self.id ~= 0 then
		v.id = self.id
	end

	if self.display_name ~= nil and self.display_name ~= "" then
		v.displayName = self.display_name
	end

	if self.display_icon_image_id ~= nil and self.display_icon_image_id ~= 0 then
		v.displayIconImageId = self.display_icon_image_id
	end

	if self.display_description ~= nil and self.display_description ~= "" then
		v.displayDescription = self.display_description
	end

	if self.total_awarded_count ~= nil and self.total_awarded_count ~= 0 then
		v.totalAwardedCount = self.total_awarded_count
	end

	if self.past_day_awarded_count ~= nil and self.past_day_awarded_count ~= 0 then
		v.pastDayAwardedCount = self.past_day_awarded_count
	end

	if self.rarity ~= nil and self.rarity ~= "" then
		v.rarity = self.rarity
	end

	if self.badge_type_label ~= nil and self.badge_type_label ~= "" then
		v.badgeTypeLabel = self.badge_type_label
	end

	if self.created_time ~= nil then
		v.createdTime = self.created_time:jsonEncode()
	end

	if self.updated_time ~= nil then
		v.updatedTime = self.updated_time:jsonEncode()
	end

	if self.is_earned_by_user then
		v.isEarnedByUser = self.is_earned_by_user
	end

	if self.awarded_time ~= nil then
		v.awardedTime = self.awarded_time:jsonEncode()
	end

	return v
end

function BadgeData:jsonDecode()
	local badgeData = BadgeData.new()

	if self.id ~= nil then
		badgeData.id = self.id
	end

	if self.display_name ~= nil then
		badgeData.display_name = self.display_name
	end

	if self.displayName ~= nil then
		badgeData.display_name = self.displayName
	end

	if self.display_icon_image_id ~= nil then
		badgeData.display_icon_image_id = self.display_icon_image_id
	end

	if self.displayIconImageId ~= nil then
		badgeData.display_icon_image_id = self.displayIconImageId
	end

	if self.display_description ~= nil then
		badgeData.display_description = self.display_description
	end

	if self.displayDescription ~= nil then
		badgeData.display_description = self.displayDescription
	end

	if self.total_awarded_count ~= nil then
		badgeData.total_awarded_count = self.total_awarded_count
	end

	if self.totalAwardedCount ~= nil then
		badgeData.total_awarded_count = self.totalAwardedCount
	end

	if self.past_day_awarded_count ~= nil then
		badgeData.past_day_awarded_count = self.past_day_awarded_count
	end

	if self.pastDayAwardedCount ~= nil then
		badgeData.past_day_awarded_count = self.pastDayAwardedCount
	end

	if self.rarity ~= nil then
		badgeData.rarity = self.rarity
	end

	if self.badge_type_label ~= nil then
		badgeData.badge_type_label = self.badge_type_label
	end

	if self.badgeTypeLabel ~= nil then
		badgeData.badge_type_label = self.badgeTypeLabel
	end

	if self.created_time ~= nil then
		badgeData.created_time = timestamp.Timestamp.jsonDecode(self.created_time)
	end

	if self.createdTime ~= nil then
		badgeData.created_time = timestamp.Timestamp.jsonDecode(self.createdTime)
	end

	if self.updated_time ~= nil then
		badgeData.updated_time = timestamp.Timestamp.jsonDecode(self.updated_time)
	end

	if self.updatedTime ~= nil then
		badgeData.updated_time = timestamp.Timestamp.jsonDecode(self.updatedTime)
	end

	if self.is_earned_by_user ~= nil then
		badgeData.is_earned_by_user = self.is_earned_by_user
	end

	if self.isEarnedByUser ~= nil then
		badgeData.is_earned_by_user = self.isEarnedByUser
	end

	if self.awarded_time ~= nil then
		badgeData.awarded_time = timestamp.Timestamp.jsonDecode(self.awarded_time)
	end

	if self.awardedTime ~= nil then
		badgeData.awarded_time = timestamp.Timestamp.jsonDecode(self.awardedTime)
	end

	return badgeData
end

BadgeData.descriptor = {
	name = "BadgeData",
	fullName = "roblox.apppageplatform.shared.v1beta1.BadgeData",
}

v.BadgeData = BadgeData

typeRegistry.default:register(v.BadgeData)

return { BadgeData = v.BadgeData }