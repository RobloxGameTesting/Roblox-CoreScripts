local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local client_capabilities = require(script.Parent.Parent.Parent.shared.v1beta1.client_capabilities)

local hydration_content = require(script.Parent.Parent.Parent.shared.v1beta1.hydration_content)

local template_entry = require(script.Parent.Parent.Parent.shared.v1beta1.template_entry)
local page_entry = require(script.Parent.Parent.Parent.shared.v1beta1.page_entry)

local page_entry_content = require(script.Parent.Parent.Parent.shared.v1beta1.page_entry_content)

local BadgesSeeAllRequest = {}
BadgesSeeAllRequest.__index = BadgesSeeAllRequest

function BadgesSeeAllRequest.new(data)
	return setmetatable({
		universe_id = if data == nil or data.universe_id == nil then 0 else data.universe_id,
		user_id = if data == nil or data.user_id == nil then 0 else data.user_id,
		page_size = if data == nil or data.page_size == nil then 0 else data.page_size,
		cursor = (data == nil or data.cursor == nil) and "" or data.cursor,
		page_entry_format = if data == nil or data.page_entry_format == nil
			then assert(page_entry_content.PageEntryFormat.fromNumber(0), "Enum has no 0 default")
			else data.page_entry_format,
		client_capabilities = if data == nil or data.client_capabilities == nil then nil else data.client_capabilities,
	}, BadgesSeeAllRequest)
end

function BadgesSeeAllRequest:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.universe_id ~= nil and self.universe_id ~= 0 then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.universe_id)
	end

	if self.user_id ~= nil and self.user_id ~= 0 then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.user_id)
	end

	if self.page_size ~= nil and self.page_size ~= 0 then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.page_size)
	end

	if self.cursor ~= nil and self.cursor ~= "" then
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.cursor)
	end

	if
		self.page_entry_format ~= nil
		and (
			self.page_entry_format ~= nil and self.page_entry_format ~= 0
			or self.page_entry_format ~= page_entry_content.PageEntryFormat.fromNumber(0)
		)
	then
		source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(
			source,
			v2,
			page_entry_content.PageEntryFormat.toNumber(self.page_entry_format)
		)
	end

	if self.client_capabilities ~= nil then
		local buf = self.client_capabilities:encode()
		source, v2 = proto.writeTag(source, v2, 6, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function BadgesSeeAllRequest.decode(buf: buffer)
	local badgesSeeAllRequest = BadgesSeeAllRequest.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local universe_id
				universe_id, v2 = proto.readVarIntI64(buf, v2)
				badgesSeeAllRequest.universe_id = universe_id
			elseif tag == 2 then
				local user_id
				user_id, v2 = proto.readVarIntI64(buf, v2)
				badgesSeeAllRequest.user_id = user_id
			elseif tag == 3 then
				local page_size
				page_size, v2 = proto.readVarIntI32(buf, v2)
				badgesSeeAllRequest.page_size = page_size
			elseif tag == 5 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				badgesSeeAllRequest.page_entry_format = page_entry_content.PageEntryFormat.fromNumber(varIntI32)
					or varIntI32
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				badgesSeeAllRequest.cursor = buffer.tostring(buf2)
			elseif tag == 6 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				badgesSeeAllRequest.client_capabilities = client_capabilities.ClientCapabilities.decode(buf2)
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

	return badgesSeeAllRequest
end

function BadgesSeeAllRequest:jsonEncode()
	local v2 = {}

	if self.universe_id ~= nil and self.universe_id ~= 0 then
		v2.universeId = self.universe_id
	end

	if self.user_id ~= nil and self.user_id ~= 0 then
		v2.userId = self.user_id
	end

	if self.page_size ~= nil and self.page_size ~= 0 then
		v2.pageSize = self.page_size
	end

	if self.cursor ~= nil and self.cursor ~= "" then
		v2.cursor = self.cursor
	end

	if
		self.page_entry_format ~= nil
		and (
			self.page_entry_format ~= nil and self.page_entry_format ~= 0
			or self.page_entry_format ~= page_entry_content.PageEntryFormat.fromNumber(0)
		)
	then
		if typeof(self.page_entry_format) == "number" then
			v2.pageEntryFormat = self.page_entry_format
		else
			v2.pageEntryFormat = page_entry_content.PageEntryFormat.toNumber(self.page_entry_format)
		end
	end

	if self.client_capabilities ~= nil then
		v2.clientCapabilities = self.client_capabilities:jsonEncode()
	end

	return v2
end

function BadgesSeeAllRequest:jsonDecode()
	local badgesSeeAllRequest = BadgesSeeAllRequest.new()

	if self.universe_id ~= nil then
		badgesSeeAllRequest.universe_id = self.universe_id
	end

	if self.universeId ~= nil then
		badgesSeeAllRequest.universe_id = self.universeId
	end

	if self.user_id ~= nil then
		badgesSeeAllRequest.user_id = self.user_id
	end

	if self.userId ~= nil then
		badgesSeeAllRequest.user_id = self.userId
	end

	if self.page_size ~= nil then
		badgesSeeAllRequest.page_size = self.page_size
	end

	if self.pageSize ~= nil then
		badgesSeeAllRequest.page_size = self.pageSize
	end

	if self.cursor ~= nil then
		badgesSeeAllRequest.cursor = self.cursor
	end

	if self.page_entry_format ~= nil then
		if typeof(self.page_entry_format) == "number" then
			badgesSeeAllRequest.page_entry_format = page_entry_content.PageEntryFormat.fromNumber(
				self.page_entry_format
			) or self.page_entry_format
		else
			badgesSeeAllRequest.page_entry_format = page_entry_content.PageEntryFormat.fromName(
				self.page_entry_format
			) or self.page_entry_format
		end
	end

	if self.pageEntryFormat ~= nil then
		if typeof(self.pageEntryFormat) == "number" then
			badgesSeeAllRequest.page_entry_format = page_entry_content.PageEntryFormat.fromNumber(
				self.pageEntryFormat
			) or self.pageEntryFormat
		else
			badgesSeeAllRequest.page_entry_format = page_entry_content.PageEntryFormat.fromName(
				self.pageEntryFormat
			) or self.pageEntryFormat
		end
	end

	if self.client_capabilities ~= nil then
		badgesSeeAllRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.client_capabilities
		)
	end

	if self.clientCapabilities ~= nil then
		badgesSeeAllRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.clientCapabilities
		)
	end

	return badgesSeeAllRequest
end

BadgesSeeAllRequest.descriptor = {
	name = "BadgesSeeAllRequest",
	fullName = "roblox.apppageplatform.badges.v1beta1.BadgesSeeAllRequest",
}

v.BadgesSeeAllRequest = BadgesSeeAllRequest

typeRegistry.default:register(v.BadgesSeeAllRequest)

local Pagination = {}
Pagination.__index = Pagination

function Pagination.new(data)
	return setmetatable({
		page_size = if data == nil or data.page_size == nil then 0 else data.page_size,
		next_cursor = (data == nil or data.next_cursor == nil) and "" or data.next_cursor,
		prev_cursor = (data == nil or data.prev_cursor == nil) and "" or data.prev_cursor,
		total = if data == nil or data.total == nil then 0 else data.total,
	}, Pagination)
end

function Pagination:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.page_size ~= nil and self.page_size ~= 0 then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.page_size)
	end

	if self.next_cursor ~= nil and self.next_cursor ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.next_cursor)
	end

	if self.prev_cursor ~= nil and self.prev_cursor ~= "" then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.prev_cursor)
	end

	if self.total ~= nil and self.total ~= 0 then
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.total)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function Pagination.decode(buf: buffer)
	local pagination = Pagination.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local page_size
				page_size, v2 = proto.readVarIntI32(buf, v2)
				pagination.page_size = page_size
			elseif tag == 4 then
				local total
				total, v2 = proto.readVarIntI64(buf, v2)
				pagination.total = total
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				pagination.next_cursor = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				pagination.prev_cursor = buffer.tostring(buf2)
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

	return pagination
end

function Pagination:jsonEncode()
	local v2 = {}

	if self.page_size ~= nil and self.page_size ~= 0 then
		v2.pageSize = self.page_size
	end

	if self.next_cursor ~= nil and self.next_cursor ~= "" then
		v2.nextCursor = self.next_cursor
	end

	if self.prev_cursor ~= nil and self.prev_cursor ~= "" then
		v2.prevCursor = self.prev_cursor
	end

	if self.total ~= nil and self.total ~= 0 then
		v2.total = self.total
	end

	return v2
end

function Pagination:jsonDecode()
	local pagination = Pagination.new()

	if self.page_size ~= nil then
		pagination.page_size = self.page_size
	end

	if self.pageSize ~= nil then
		pagination.page_size = self.pageSize
	end

	if self.next_cursor ~= nil then
		pagination.next_cursor = self.next_cursor
	end

	if self.nextCursor ~= nil then
		pagination.next_cursor = self.nextCursor
	end

	if self.prev_cursor ~= nil then
		pagination.prev_cursor = self.prev_cursor
	end

	if self.prevCursor ~= nil then
		pagination.prev_cursor = self.prevCursor
	end

	if self.total ~= nil then
		pagination.total = self.total
	end

	return pagination
end

Pagination.descriptor = {
	name = "Pagination",
	fullName = "roblox.apppageplatform.badges.v1beta1.Pagination",
}

v.Pagination = Pagination

typeRegistry.default:register(v.Pagination)

local BadgesGridPageEntry = {}
BadgesGridPageEntry.__index = BadgesGridPageEntry

function BadgesGridPageEntry.new(data)
	return setmetatable({
		section_title = (data == nil or data.section_title == nil) and "" or data.section_title,
		badges = if data == nil or data.badges == nil then {} else data.badges,
		collection_id = (data == nil or data.collection_id == nil) and "" or data.collection_id,
		collection_position = (data == nil or data.collection_position == nil) and "" or data.collection_position,
		universe_id = (data == nil or data.universe_id == nil) and "" or data.universe_id,
	}, BadgesGridPageEntry)
end

function BadgesGridPageEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.section_title ~= nil and self.section_title ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.section_title)
	end

	if self.badges ~= nil and #self.badges > 0 then
		for _, badge in self.badges do
			local buf = badge:encode()
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	if self.collection_id ~= nil and self.collection_id ~= "" then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.collection_id)
	end

	if self.collection_position ~= nil and self.collection_position ~= "" then
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.collection_position)
	end

	if self.universe_id ~= nil and self.universe_id ~= "" then
		source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.universe_id)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function BadgesGridPageEntry.decode(buf: buffer)
	local badgesGridPageEntry = BadgesGridPageEntry.new()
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
				badgesGridPageEntry.section_title = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				table.insert(badgesGridPageEntry.badges, v.BadgesGridPageEntry_BadgeInputData.decode(buf2))
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				badgesGridPageEntry.collection_id = buffer.tostring(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				badgesGridPageEntry.collection_position = buffer.tostring(buf2)
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				badgesGridPageEntry.universe_id = buffer.tostring(buf2)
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

	return badgesGridPageEntry
end

function BadgesGridPageEntry:jsonEncode()
	local v2 = {}

	if self.section_title ~= nil and self.section_title ~= "" then
		v2.sectionTitle = self.section_title
	end

	if self.badges ~= nil and #self.badges > 0 then
		local badges = {}
		for _, badge in self.badges do
			table.insert(badges, badge:jsonEncode())
		end
		v2.badges = badges
	end

	if self.collection_id ~= nil and self.collection_id ~= "" then
		v2.collectionId = self.collection_id
	end

	if self.collection_position ~= nil and self.collection_position ~= "" then
		v2.collectionPosition = self.collection_position
	end

	if self.universe_id ~= nil and self.universe_id ~= "" then
		v2.universeId = self.universe_id
	end

	return v2
end

function BadgesGridPageEntry:jsonDecode()
	local badgesGridPageEntry = BadgesGridPageEntry.new()

	if self.section_title ~= nil then
		badgesGridPageEntry.section_title = self.section_title
	end

	if self.sectionTitle ~= nil then
		badgesGridPageEntry.section_title = self.sectionTitle
	end

	if self.badges ~= nil then
		local badges = {}
		for _, badge in self.badges do
			table.insert(badges, v.BadgesGridPageEntry_BadgeInputData.jsonDecode(badge))
		end

		badgesGridPageEntry.badges = badges
	end

	if self.collection_id ~= nil then
		badgesGridPageEntry.collection_id = self.collection_id
	end

	if self.collectionId ~= nil then
		badgesGridPageEntry.collection_id = self.collectionId
	end

	if self.collection_position ~= nil then
		badgesGridPageEntry.collection_position = self.collection_position
	end

	if self.collectionPosition ~= nil then
		badgesGridPageEntry.collection_position = self.collectionPosition
	end

	if self.universe_id ~= nil then
		badgesGridPageEntry.universe_id = self.universe_id
	end

	if self.universeId ~= nil then
		badgesGridPageEntry.universe_id = self.universeId
	end

	return badgesGridPageEntry
end

BadgesGridPageEntry.descriptor = {
	name = "BadgesGridPageEntry",
	fullName = "roblox.apppageplatform.badges.v1beta1.BadgesGridPageEntry",
}

v.BadgesGridPageEntry = BadgesGridPageEntry

typeRegistry.default:register(v.BadgesGridPageEntry)

local BadgesGridPageEntry_BadgeInputData = {}
BadgesGridPageEntry_BadgeInputData.__index = BadgesGridPageEntry_BadgeInputData

function BadgesGridPageEntry_BadgeInputData.new(p)
	return setmetatable({
		badge_id = (p == nil or p.badge_id == nil) and "" or p.badge_id,
	}, BadgesGridPageEntry_BadgeInputData)
end

function BadgesGridPageEntry_BadgeInputData:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.badge_id ~= nil and self.badge_id ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.badge_id)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function BadgesGridPageEntry_BadgeInputData.decode(buf: buffer)
	local badgesGridPageEntry_BadgeInputData = BadgesGridPageEntry_BadgeInputData.new()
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
				badgesGridPageEntry_BadgeInputData.badge_id = buffer.tostring(buf2)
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

	return badgesGridPageEntry_BadgeInputData
end

function BadgesGridPageEntry_BadgeInputData:jsonEncode()
	local v2 = {}

	if self.badge_id ~= nil and self.badge_id ~= "" then
		v2.badgeId = self.badge_id
	end

	return v2
end

function BadgesGridPageEntry_BadgeInputData:jsonDecode()
	local badgesGridPageEntry_BadgeInputData = BadgesGridPageEntry_BadgeInputData.new()

	if self.badge_id ~= nil then
		badgesGridPageEntry_BadgeInputData.badge_id = self.badge_id
	end

	if self.badgeId ~= nil then
		badgesGridPageEntry_BadgeInputData.badge_id = self.badgeId
	end

	return badgesGridPageEntry_BadgeInputData
end

BadgesGridPageEntry_BadgeInputData.descriptor = {
	name = "BadgesGridPageEntry_BadgeInputData",
	fullName = "roblox.apppageplatform.badges.v1beta1.BadgeInputData",
}

v.BadgesGridPageEntry_BadgeInputData = BadgesGridPageEntry_BadgeInputData

typeRegistry.default:register(v.BadgesGridPageEntry_BadgeInputData)

local BadgesSeeAllPageEntry = {}
BadgesSeeAllPageEntry.__index = BadgesSeeAllPageEntry

function BadgesSeeAllPageEntry.new(p)
	return setmetatable({
		page_entry = if p == nil or p.page_entry == nil then nil else p.page_entry,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, BadgesSeeAllPageEntry)
end

function BadgesSeeAllPageEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.page_entry ~= nil then
		local buf = self.page_entry:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.kind ~= nil and self.kind.type == "badges_grid" then
		local buf = self.kind.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function BadgesSeeAllPageEntry.decode(buf: buffer)
	local badgesSeeAllPageEntry = BadgesSeeAllPageEntry.new()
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
				badgesSeeAllPageEntry.page_entry = page_entry.PageEntry.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				badgesSeeAllPageEntry.kind = { type = "badges_grid", value = v.BadgesGridPageEntry.decode(buf2) }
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

	return badgesSeeAllPageEntry
end

function BadgesSeeAllPageEntry:jsonEncode()
	local v2 = {}

	if self.page_entry ~= nil then
		v2.pageEntry = self.page_entry:jsonEncode()
	end

	if self.kind ~= nil and self.kind.type == "badges_grid" then
		v2.badgesGrid = self.kind.value:jsonEncode()
	end

	return v2
end

function BadgesSeeAllPageEntry:jsonDecode()
	local badgesSeeAllPageEntry = BadgesSeeAllPageEntry.new()

	if self.page_entry ~= nil then
		badgesSeeAllPageEntry.page_entry = page_entry.PageEntry.jsonDecode(self.page_entry)
	end

	if self.pageEntry ~= nil then
		badgesSeeAllPageEntry.page_entry = page_entry.PageEntry.jsonDecode(self.pageEntry)
	end

	if self.badges_grid ~= nil then
		badgesSeeAllPageEntry.kind = {
			type = "badges_grid",
			value = v.BadgesGridPageEntry.jsonDecode(self.badges_grid),
		}
	end

	if self.badgesGrid ~= nil then
		badgesSeeAllPageEntry.kind = { type = "badges_grid", value = v.BadgesGridPageEntry.jsonDecode(self.badgesGrid) }
	end

	return badgesSeeAllPageEntry
end

BadgesSeeAllPageEntry.descriptor = {
	name = "BadgesSeeAllPageEntry",
	fullName = "roblox.apppageplatform.badges.v1beta1.BadgesSeeAllPageEntry",
}

v.BadgesSeeAllPageEntry = BadgesSeeAllPageEntry

typeRegistry.default:register(v.BadgesSeeAllPageEntry)

local BadgesSeeAllResponse = {}
BadgesSeeAllResponse.__index = BadgesSeeAllResponse

function BadgesSeeAllResponse.new(data)
	return setmetatable({
		page_entries = if data == nil or data.page_entries == nil then {} else data.page_entries,
		hydration_data = if data == nil or data.hydration_data == nil then nil else data.hydration_data,
		templates = if data == nil or data.templates == nil then {} else data.templates,
		pagination = if data == nil or data.pagination == nil then nil else data.pagination,
	}, BadgesSeeAllResponse)
end

function BadgesSeeAllResponse:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.page_entries ~= nil and #self.page_entries > 0 then
		for _, page_entry in self.page_entries do
			local buf = page_entry:encode()
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	if self.hydration_data ~= nil then
		local buf = self.hydration_data:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.templates ~= nil and next(self.templates) ~= nil then
		for k, template in self.templates do
			local buf = buffer.create(0)

			local v3, v4 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeString(v3, v4, k)
			local templateBuf = template:encode()
			v3, v4 = proto.writeTag(v3, v4, 2, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeBuffer(v3, v4, templateBuf, buffer.len(templateBuf))
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v3, v4)
		end
	end

	if self.pagination ~= nil then
		local buf = self.pagination:encode()
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function BadgesSeeAllResponse.decode(buf: buffer)
	local badgesSeeAllResponse = BadgesSeeAllResponse.new()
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
				table.insert(badgesSeeAllResponse.page_entries, v.BadgesSeeAllPageEntry.decode(buf2))
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				badgesSeeAllResponse.hydration_data = hydration_content.HydrationContent.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.BadgesSeeAllResponse_TemplatesEntry.decode(buf2)

				local templateEntry = template_entry.TemplateEntry.new()

				badgesSeeAllResponse.templates[decoded.key or ""] = decoded.value or templateEntry
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				badgesSeeAllResponse.pagination = v.Pagination.decode(buf2)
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

	return badgesSeeAllResponse
end

function BadgesSeeAllResponse:jsonEncode()
	local v2 = {}

	if self.page_entries ~= nil and #self.page_entries > 0 then
		local pageEntries = {}
		for _, page_entry in self.page_entries do
			table.insert(pageEntries, page_entry:jsonEncode())
		end
		v2.pageEntries = pageEntries
	end

	if self.hydration_data ~= nil then
		v2.hydrationData = self.hydration_data:jsonEncode()
	end

	if self.templates ~= nil and next(self.templates) ~= nil then
		local templates = {}
		for k, template in self.templates do
			templates[k] = template:jsonEncode()
		end
		v2.templates = templates
	end

	if self.pagination ~= nil then
		v2.pagination = self.pagination:jsonEncode()
	end

	return v2
end

function BadgesSeeAllResponse:jsonDecode()
	local badgesSeeAllResponse = BadgesSeeAllResponse.new()

	if self.page_entries ~= nil then
		local page_entries = {}
		for _, page_entry in self.page_entries do
			table.insert(page_entries, v.BadgesSeeAllPageEntry.jsonDecode(page_entry))
		end

		badgesSeeAllResponse.page_entries = page_entries
	end

	if self.pageEntries ~= nil then
		local page_entries = {}
		for _, pageEntry in self.pageEntries do
			table.insert(page_entries, v.BadgesSeeAllPageEntry.jsonDecode(pageEntry))
		end

		badgesSeeAllResponse.page_entries = page_entries
	end

	if self.hydration_data ~= nil then
		badgesSeeAllResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydration_data
		)
	end

	if self.hydrationData ~= nil then
		badgesSeeAllResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydrationData
		)
	end

	if self.templates ~= nil then
		local templates = {}
		for k, template in self.templates do
			templates[k] = template_entry.TemplateEntry.jsonDecode(template)
		end

		badgesSeeAllResponse.templates = templates
	end

	if self.pagination ~= nil then
		badgesSeeAllResponse.pagination = v.Pagination.jsonDecode(self.pagination)
	end

	return badgesSeeAllResponse
end

BadgesSeeAllResponse.descriptor = {
	name = "BadgesSeeAllResponse",
	fullName = "roblox.apppageplatform.badges.v1beta1.BadgesSeeAllResponse",
}

v.BadgesSeeAllResponse = BadgesSeeAllResponse

typeRegistry.default:register(v.BadgesSeeAllResponse)

local BadgesSeeAllResponse_TemplatesEntry = {}
BadgesSeeAllResponse_TemplatesEntry.__index = BadgesSeeAllResponse_TemplatesEntry

function BadgesSeeAllResponse_TemplatesEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, BadgesSeeAllResponse_TemplatesEntry)
end

function BadgesSeeAllResponse_TemplatesEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function BadgesSeeAllResponse_TemplatesEntry.decode(buf: buffer)
	local badgesSeeAllResponse_TemplatesEntry = BadgesSeeAllResponse_TemplatesEntry.new()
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
				badgesSeeAllResponse_TemplatesEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				badgesSeeAllResponse_TemplatesEntry.value = template_entry.TemplateEntry.decode(buf2)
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

	return badgesSeeAllResponse_TemplatesEntry
end

function BadgesSeeAllResponse_TemplatesEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function BadgesSeeAllResponse_TemplatesEntry:jsonDecode()
	local badgesSeeAllResponse_TemplatesEntry = BadgesSeeAllResponse_TemplatesEntry.new()

	if self.key ~= nil then
		badgesSeeAllResponse_TemplatesEntry.key = self.key
	end

	if self.value ~= nil then
		badgesSeeAllResponse_TemplatesEntry.value = template_entry.TemplateEntry.jsonDecode(self.value)
	end

	return badgesSeeAllResponse_TemplatesEntry
end

BadgesSeeAllResponse_TemplatesEntry.descriptor = {
	name = "BadgesSeeAllResponse_TemplatesEntry",
	fullName = "roblox.apppageplatform.badges.v1beta1.TemplatesEntry",
}

v.BadgesSeeAllResponse_TemplatesEntry = BadgesSeeAllResponse_TemplatesEntry

typeRegistry.default:register(v.BadgesSeeAllResponse_TemplatesEntry)

local BadgesSeeAllV2Response = {}
BadgesSeeAllV2Response.__index = BadgesSeeAllV2Response

function BadgesSeeAllV2Response.new(data)
	return setmetatable({
		page_entries = if data == nil or data.page_entries == nil then {} else data.page_entries,
		hydration_data = if data == nil or data.hydration_data == nil then nil else data.hydration_data,
		templates = if data == nil or data.templates == nil then {} else data.templates,
		pagination = if data == nil or data.pagination == nil then nil else data.pagination,
	}, BadgesSeeAllV2Response)
end

function BadgesSeeAllV2Response:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.page_entries ~= nil and #self.page_entries > 0 then
		for _, page_entry in self.page_entries do
			local buf = page_entry:encode()
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	if self.hydration_data ~= nil then
		local buf = self.hydration_data:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.templates ~= nil and next(self.templates) ~= nil then
		for k, template in self.templates do
			local buf = buffer.create(0)

			local v3, v4 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeString(v3, v4, k)
			local templateBuf = template:encode()
			v3, v4 = proto.writeTag(v3, v4, 2, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeBuffer(v3, v4, templateBuf, buffer.len(templateBuf))
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v3, v4)
		end
	end

	if self.pagination ~= nil then
		local buf = self.pagination:encode()
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function BadgesSeeAllV2Response.decode(buf: buffer)
	local badgesSeeAllV2Response = BadgesSeeAllV2Response.new()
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
				table.insert(
					badgesSeeAllV2Response.page_entries,
					page_entry_content.UniversalPageEntry.decode(buf2)
				)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				badgesSeeAllV2Response.hydration_data = hydration_content.HydrationContent.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.BadgesSeeAllV2Response_TemplatesEntry.decode(buf2)

				local templateEntry = template_entry.TemplateEntry.new()

				badgesSeeAllV2Response.templates[decoded.key or ""] = decoded.value or templateEntry
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				badgesSeeAllV2Response.pagination = v.Pagination.decode(buf2)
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

	return badgesSeeAllV2Response
end

function BadgesSeeAllV2Response:jsonEncode()
	local v2 = {}

	if self.page_entries ~= nil and #self.page_entries > 0 then
		local pageEntries = {}
		for _, page_entry in self.page_entries do
			table.insert(pageEntries, page_entry:jsonEncode())
		end
		v2.pageEntries = pageEntries
	end

	if self.hydration_data ~= nil then
		v2.hydrationData = self.hydration_data:jsonEncode()
	end

	if self.templates ~= nil and next(self.templates) ~= nil then
		local templates = {}
		for k, template in self.templates do
			templates[k] = template:jsonEncode()
		end
		v2.templates = templates
	end

	if self.pagination ~= nil then
		v2.pagination = self.pagination:jsonEncode()
	end

	return v2
end

function BadgesSeeAllV2Response:jsonDecode()
	local badgesSeeAllV2Response = BadgesSeeAllV2Response.new()

	if self.page_entries ~= nil then
		local page_entries = {}
		for _, page_entry in self.page_entries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(page_entry)
			)
		end

		badgesSeeAllV2Response.page_entries = page_entries
	end

	if self.pageEntries ~= nil then
		local page_entries = {}
		for _, pageEntry in self.pageEntries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(pageEntry)
			)
		end

		badgesSeeAllV2Response.page_entries = page_entries
	end

	if self.hydration_data ~= nil then
		badgesSeeAllV2Response.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydration_data
		)
	end

	if self.hydrationData ~= nil then
		badgesSeeAllV2Response.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydrationData
		)
	end

	if self.templates ~= nil then
		local templates = {}
		for k, template in self.templates do
			templates[k] = template_entry.TemplateEntry.jsonDecode(template)
		end

		badgesSeeAllV2Response.templates = templates
	end

	if self.pagination ~= nil then
		badgesSeeAllV2Response.pagination = v.Pagination.jsonDecode(self.pagination)
	end

	return badgesSeeAllV2Response
end

BadgesSeeAllV2Response.descriptor = {
	name = "BadgesSeeAllV2Response",
	fullName = "roblox.apppageplatform.badges.v1beta1.BadgesSeeAllV2Response",
}

v.BadgesSeeAllV2Response = BadgesSeeAllV2Response

typeRegistry.default:register(v.BadgesSeeAllV2Response)

local BadgesSeeAllV2Response_TemplatesEntry = {}
BadgesSeeAllV2Response_TemplatesEntry.__index = BadgesSeeAllV2Response_TemplatesEntry

function BadgesSeeAllV2Response_TemplatesEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, BadgesSeeAllV2Response_TemplatesEntry)
end

function BadgesSeeAllV2Response_TemplatesEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function BadgesSeeAllV2Response_TemplatesEntry.decode(buf: buffer)
	local badgesSeeAllV2Response_TemplatesEntry = BadgesSeeAllV2Response_TemplatesEntry.new()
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
				badgesSeeAllV2Response_TemplatesEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				badgesSeeAllV2Response_TemplatesEntry.value = template_entry.TemplateEntry.decode(buf2)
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

	return badgesSeeAllV2Response_TemplatesEntry
end

function BadgesSeeAllV2Response_TemplatesEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function BadgesSeeAllV2Response_TemplatesEntry:jsonDecode()
	local badgesSeeAllV2Response_TemplatesEntry = BadgesSeeAllV2Response_TemplatesEntry.new()

	if self.key ~= nil then
		badgesSeeAllV2Response_TemplatesEntry.key = self.key
	end

	if self.value ~= nil then
		badgesSeeAllV2Response_TemplatesEntry.value = template_entry.TemplateEntry.jsonDecode(self.value)
	end

	return badgesSeeAllV2Response_TemplatesEntry
end

BadgesSeeAllV2Response_TemplatesEntry.descriptor = {
	name = "BadgesSeeAllV2Response_TemplatesEntry",
	fullName = "roblox.apppageplatform.badges.v1beta1.TemplatesEntry",
}

v.BadgesSeeAllV2Response_TemplatesEntry = BadgesSeeAllV2Response_TemplatesEntry

typeRegistry.default:register(v.BadgesSeeAllV2Response_TemplatesEntry)

return {
	BadgesSeeAllRequest = v.BadgesSeeAllRequest,
	Pagination = v.Pagination,
	BadgesGridPageEntry = v.BadgesGridPageEntry,
	BadgesGridPageEntry_BadgeInputData = v.BadgesGridPageEntry_BadgeInputData,
	BadgesSeeAllPageEntry = v.BadgesSeeAllPageEntry,
	BadgesSeeAllResponse = v.BadgesSeeAllResponse,
	BadgesSeeAllV2Response = v.BadgesSeeAllV2Response,
}