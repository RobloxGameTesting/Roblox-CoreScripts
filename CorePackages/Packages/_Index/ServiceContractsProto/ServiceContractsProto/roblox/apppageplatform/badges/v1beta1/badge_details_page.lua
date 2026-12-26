local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local client_capabilities = require(script.Parent.Parent.Parent.shared.v1beta1.client_capabilities)

local hydration_content = require(script.Parent.Parent.Parent.shared.v1beta1.hydration_content)
local page_entry = require(script.Parent.Parent.Parent.shared.v1beta1.page_entry)

local template_entry = require(script.Parent.Parent.Parent.shared.v1beta1.template_entry)

local page_entry_content = require(script.Parent.Parent.Parent.shared.v1beta1.page_entry_content)

local BadgeDetailsPageRequest = {}
BadgeDetailsPageRequest.__index = BadgeDetailsPageRequest

function BadgeDetailsPageRequest.new(data)
	return setmetatable({
		badge_id = if data == nil or data.badge_id == nil then 0 else data.badge_id,
		user_id = if data == nil or data.user_id == nil then 0 else data.user_id,
		page_entry_format = if data == nil or data.page_entry_format == nil
			then assert(page_entry_content.PageEntryFormat.fromNumber(0), "Enum has no 0 default")
			else data.page_entry_format,
		client_capabilities = if data == nil or data.client_capabilities == nil then nil else data.client_capabilities,
	}, BadgeDetailsPageRequest)
end

function BadgeDetailsPageRequest:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.badge_id ~= nil and self.badge_id ~= 0 then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.badge_id)
	end

	if self.user_id ~= nil and self.user_id ~= 0 then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.user_id)
	end

	if
		self.page_entry_format ~= nil
		and (
			self.page_entry_format ~= nil and self.page_entry_format ~= 0
			or self.page_entry_format ~= page_entry_content.PageEntryFormat.fromNumber(0)
		)
	then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(
			source,
			v2,
			page_entry_content.PageEntryFormat.toNumber(self.page_entry_format)
		)
	end

	if self.client_capabilities ~= nil then
		local buf = self.client_capabilities:encode()
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function BadgeDetailsPageRequest.decode(buf: buffer)
	local badgeDetailsPageRequest = BadgeDetailsPageRequest.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local badge_id
				badge_id, v2 = proto.readVarIntI64(buf, v2)
				badgeDetailsPageRequest.badge_id = badge_id
			elseif tag == 2 then
				local user_id
				user_id, v2 = proto.readVarIntI64(buf, v2)
				badgeDetailsPageRequest.user_id = user_id
			elseif tag == 3 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				badgeDetailsPageRequest.page_entry_format = page_entry_content.PageEntryFormat.fromNumber(varIntI32)
					or varIntI32
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				badgeDetailsPageRequest.client_capabilities = client_capabilities.ClientCapabilities.decode(buf2)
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

	return badgeDetailsPageRequest
end

function BadgeDetailsPageRequest:jsonEncode()
	local v2 = {}

	if self.badge_id ~= nil and self.badge_id ~= 0 then
		v2.badgeId = self.badge_id
	end

	if self.user_id ~= nil and self.user_id ~= 0 then
		v2.userId = self.user_id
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

function BadgeDetailsPageRequest:jsonDecode()
	local badgeDetailsPageRequest = BadgeDetailsPageRequest.new()

	if self.badge_id ~= nil then
		badgeDetailsPageRequest.badge_id = self.badge_id
	end

	if self.badgeId ~= nil then
		badgeDetailsPageRequest.badge_id = self.badgeId
	end

	if self.user_id ~= nil then
		badgeDetailsPageRequest.user_id = self.user_id
	end

	if self.userId ~= nil then
		badgeDetailsPageRequest.user_id = self.userId
	end

	if self.page_entry_format ~= nil then
		if typeof(self.page_entry_format) == "number" then
			badgeDetailsPageRequest.page_entry_format = page_entry_content.PageEntryFormat.fromNumber(
				self.page_entry_format
			) or self.page_entry_format
		else
			badgeDetailsPageRequest.page_entry_format = page_entry_content.PageEntryFormat.fromName(
				self.page_entry_format
			) or self.page_entry_format
		end
	end

	if self.pageEntryFormat ~= nil then
		if typeof(self.pageEntryFormat) == "number" then
			badgeDetailsPageRequest.page_entry_format = page_entry_content.PageEntryFormat.fromNumber(
				self.pageEntryFormat
			) or self.pageEntryFormat
		else
			badgeDetailsPageRequest.page_entry_format = page_entry_content.PageEntryFormat.fromName(
				self.pageEntryFormat
			) or self.pageEntryFormat
		end
	end

	if self.client_capabilities ~= nil then
		badgeDetailsPageRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.client_capabilities
		)
	end

	if self.clientCapabilities ~= nil then
		badgeDetailsPageRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.clientCapabilities
		)
	end

	return badgeDetailsPageRequest
end

BadgeDetailsPageRequest.descriptor = {
	name = "BadgeDetailsPageRequest",
	fullName = "roblox.apppageplatform.badges.v1beta1.BadgeDetailsPageRequest",
}

v.BadgeDetailsPageRequest = BadgeDetailsPageRequest

typeRegistry.default:register(v.BadgeDetailsPageRequest)

local BadgeDetailsPageResponse = {}
BadgeDetailsPageResponse.__index = BadgeDetailsPageResponse

function BadgeDetailsPageResponse.new(data)
	return setmetatable({
		page_entries = if data == nil or data.page_entries == nil then {} else data.page_entries,
		hydration_data = if data == nil or data.hydration_data == nil then nil else data.hydration_data,
		templates = if data == nil or data.templates == nil then {} else data.templates,
	}, BadgeDetailsPageResponse)
end

function BadgeDetailsPageResponse:encode(): buffer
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

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function BadgeDetailsPageResponse.decode(buf: buffer)
	local badgeDetailsPageResponse = BadgeDetailsPageResponse.new()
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
				table.insert(badgeDetailsPageResponse.page_entries, v.BadgeDetailsPageEntry.decode(buf2))
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				badgeDetailsPageResponse.hydration_data = hydration_content.HydrationContent.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.BadgeDetailsPageResponse_TemplatesEntry.decode(buf2)

				local templateEntry = template_entry.TemplateEntry.new()

				badgeDetailsPageResponse.templates[decoded.key or ""] = decoded.value or templateEntry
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

	return badgeDetailsPageResponse
end

function BadgeDetailsPageResponse:jsonEncode()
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

	return v2
end

function BadgeDetailsPageResponse:jsonDecode()
	local badgeDetailsPageResponse = BadgeDetailsPageResponse.new()

	if self.page_entries ~= nil then
		local page_entries = {}
		for _, page_entry in self.page_entries do
			table.insert(page_entries, v.BadgeDetailsPageEntry.jsonDecode(page_entry))
		end

		badgeDetailsPageResponse.page_entries = page_entries
	end

	if self.pageEntries ~= nil then
		local page_entries = {}
		for _, pageEntry in self.pageEntries do
			table.insert(page_entries, v.BadgeDetailsPageEntry.jsonDecode(pageEntry))
		end

		badgeDetailsPageResponse.page_entries = page_entries
	end

	if self.hydration_data ~= nil then
		badgeDetailsPageResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydration_data
		)
	end

	if self.hydrationData ~= nil then
		badgeDetailsPageResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydrationData
		)
	end

	if self.templates ~= nil then
		local templates = {}
		for k, template in self.templates do
			templates[k] = template_entry.TemplateEntry.jsonDecode(template)
		end

		badgeDetailsPageResponse.templates = templates
	end

	return badgeDetailsPageResponse
end

BadgeDetailsPageResponse.descriptor = {
	name = "BadgeDetailsPageResponse",
	fullName = "roblox.apppageplatform.badges.v1beta1.BadgeDetailsPageResponse",
}

v.BadgeDetailsPageResponse = BadgeDetailsPageResponse

typeRegistry.default:register(v.BadgeDetailsPageResponse)

local BadgeDetailsPageResponse_TemplatesEntry = {}
BadgeDetailsPageResponse_TemplatesEntry.__index = BadgeDetailsPageResponse_TemplatesEntry

function BadgeDetailsPageResponse_TemplatesEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, BadgeDetailsPageResponse_TemplatesEntry)
end

function BadgeDetailsPageResponse_TemplatesEntry:encode(): buffer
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

function BadgeDetailsPageResponse_TemplatesEntry.decode(buf: buffer)
	local badgeDetailsPageResponse_TemplatesEntry = BadgeDetailsPageResponse_TemplatesEntry.new()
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
				badgeDetailsPageResponse_TemplatesEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				badgeDetailsPageResponse_TemplatesEntry.value = template_entry.TemplateEntry.decode(buf2)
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

	return badgeDetailsPageResponse_TemplatesEntry
end

function BadgeDetailsPageResponse_TemplatesEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function BadgeDetailsPageResponse_TemplatesEntry:jsonDecode()
	local badgeDetailsPageResponse_TemplatesEntry = BadgeDetailsPageResponse_TemplatesEntry.new()

	if self.key ~= nil then
		badgeDetailsPageResponse_TemplatesEntry.key = self.key
	end

	if self.value ~= nil then
		badgeDetailsPageResponse_TemplatesEntry.value = template_entry.TemplateEntry.jsonDecode(self.value)
	end

	return badgeDetailsPageResponse_TemplatesEntry
end

BadgeDetailsPageResponse_TemplatesEntry.descriptor = {
	name = "BadgeDetailsPageResponse_TemplatesEntry",
	fullName = "roblox.apppageplatform.badges.v1beta1.TemplatesEntry",
}

v.BadgeDetailsPageResponse_TemplatesEntry = BadgeDetailsPageResponse_TemplatesEntry

typeRegistry.default:register(v.BadgeDetailsPageResponse_TemplatesEntry)

local BadgeDetailsPageV2Response = {}
BadgeDetailsPageV2Response.__index = BadgeDetailsPageV2Response

function BadgeDetailsPageV2Response.new(data)
	return setmetatable({
		page_entries = if data == nil or data.page_entries == nil then {} else data.page_entries,
		hydration_data = if data == nil or data.hydration_data == nil then nil else data.hydration_data,
		templates = if data == nil or data.templates == nil then {} else data.templates,
	}, BadgeDetailsPageV2Response)
end

function BadgeDetailsPageV2Response:encode(): buffer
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

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function BadgeDetailsPageV2Response.decode(buf: buffer)
	local badgeDetailsPageV2Response = BadgeDetailsPageV2Response.new()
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
					badgeDetailsPageV2Response.page_entries,
					page_entry_content.UniversalPageEntry.decode(buf2)
				)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				badgeDetailsPageV2Response.hydration_data = hydration_content.HydrationContent.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.BadgeDetailsPageV2Response_TemplatesEntry.decode(buf2)

				local templateEntry = template_entry.TemplateEntry.new()

				badgeDetailsPageV2Response.templates[decoded.key or ""] = decoded.value or templateEntry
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

	return badgeDetailsPageV2Response
end

function BadgeDetailsPageV2Response:jsonEncode()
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

	return v2
end

function BadgeDetailsPageV2Response:jsonDecode()
	local badgeDetailsPageV2Response = BadgeDetailsPageV2Response.new()

	if self.page_entries ~= nil then
		local page_entries = {}
		for _, page_entry in self.page_entries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(page_entry)
			)
		end

		badgeDetailsPageV2Response.page_entries = page_entries
	end

	if self.pageEntries ~= nil then
		local page_entries = {}
		for _, pageEntry in self.pageEntries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(pageEntry)
			)
		end

		badgeDetailsPageV2Response.page_entries = page_entries
	end

	if self.hydration_data ~= nil then
		badgeDetailsPageV2Response.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydration_data
		)
	end

	if self.hydrationData ~= nil then
		badgeDetailsPageV2Response.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydrationData
		)
	end

	if self.templates ~= nil then
		local templates = {}
		for k, template in self.templates do
			templates[k] = template_entry.TemplateEntry.jsonDecode(template)
		end

		badgeDetailsPageV2Response.templates = templates
	end

	return badgeDetailsPageV2Response
end

BadgeDetailsPageV2Response.descriptor = {
	name = "BadgeDetailsPageV2Response",
	fullName = "roblox.apppageplatform.badges.v1beta1.BadgeDetailsPageV2Response",
}

v.BadgeDetailsPageV2Response = BadgeDetailsPageV2Response

typeRegistry.default:register(v.BadgeDetailsPageV2Response)

local BadgeDetailsPageV2Response_TemplatesEntry = {}
BadgeDetailsPageV2Response_TemplatesEntry.__index = BadgeDetailsPageV2Response_TemplatesEntry

function BadgeDetailsPageV2Response_TemplatesEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, BadgeDetailsPageV2Response_TemplatesEntry)
end

function BadgeDetailsPageV2Response_TemplatesEntry:encode(): buffer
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

function BadgeDetailsPageV2Response_TemplatesEntry.decode(buf: buffer)
	local badgeDetailsPageV2Response_TemplatesEntry = BadgeDetailsPageV2Response_TemplatesEntry.new()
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
				badgeDetailsPageV2Response_TemplatesEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				badgeDetailsPageV2Response_TemplatesEntry.value = template_entry.TemplateEntry.decode(buf2)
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

	return badgeDetailsPageV2Response_TemplatesEntry
end

function BadgeDetailsPageV2Response_TemplatesEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function BadgeDetailsPageV2Response_TemplatesEntry:jsonDecode()
	local badgeDetailsPageV2Response_TemplatesEntry = BadgeDetailsPageV2Response_TemplatesEntry.new()

	if self.key ~= nil then
		badgeDetailsPageV2Response_TemplatesEntry.key = self.key
	end

	if self.value ~= nil then
		badgeDetailsPageV2Response_TemplatesEntry.value = template_entry.TemplateEntry.jsonDecode(self.value)
	end

	return badgeDetailsPageV2Response_TemplatesEntry
end

BadgeDetailsPageV2Response_TemplatesEntry.descriptor = {
	name = "BadgeDetailsPageV2Response_TemplatesEntry",
	fullName = "roblox.apppageplatform.badges.v1beta1.TemplatesEntry",
}

v.BadgeDetailsPageV2Response_TemplatesEntry = BadgeDetailsPageV2Response_TemplatesEntry

typeRegistry.default:register(v.BadgeDetailsPageV2Response_TemplatesEntry)

local BadgeDetailsPageEntry = {}
BadgeDetailsPageEntry.__index = BadgeDetailsPageEntry

function BadgeDetailsPageEntry.new(p)
	return setmetatable({
		page_entry = if p == nil or p.page_entry == nil then nil else p.page_entry,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, BadgeDetailsPageEntry)
end

function BadgeDetailsPageEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.page_entry ~= nil then
		local buf = self.page_entry:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.kind ~= nil and self.kind.type == "badge_details" then
		local buf = self.kind.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function BadgeDetailsPageEntry.decode(buf: buffer)
	local badgeDetailsPageEntry = BadgeDetailsPageEntry.new()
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
				badgeDetailsPageEntry.page_entry = page_entry.PageEntry.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				badgeDetailsPageEntry.kind = { type = "badge_details", value = v.BadgeDetailsContent.decode(buf2) }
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

	return badgeDetailsPageEntry
end

function BadgeDetailsPageEntry:jsonEncode()
	local v2 = {}

	if self.page_entry ~= nil then
		v2.pageEntry = self.page_entry:jsonEncode()
	end

	if self.kind ~= nil and self.kind.type == "badge_details" then
		v2.badgeDetails = self.kind.value:jsonEncode()
	end

	return v2
end

function BadgeDetailsPageEntry:jsonDecode()
	local badgeDetailsPageEntry = BadgeDetailsPageEntry.new()

	if self.page_entry ~= nil then
		badgeDetailsPageEntry.page_entry = page_entry.PageEntry.jsonDecode(self.page_entry)
	end

	if self.pageEntry ~= nil then
		badgeDetailsPageEntry.page_entry = page_entry.PageEntry.jsonDecode(self.pageEntry)
	end

	if self.badge_details ~= nil then
		badgeDetailsPageEntry.kind = {
			type = "badge_details",
			value = v.BadgeDetailsContent.jsonDecode(self.badge_details),
		}
	end

	if self.badgeDetails ~= nil then
		badgeDetailsPageEntry.kind = {
			type = "badge_details",
			value = v.BadgeDetailsContent.jsonDecode(self.badgeDetails),
		}
	end

	return badgeDetailsPageEntry
end

BadgeDetailsPageEntry.descriptor = {
	name = "BadgeDetailsPageEntry",
	fullName = "roblox.apppageplatform.badges.v1beta1.BadgeDetailsPageEntry",
}

v.BadgeDetailsPageEntry = BadgeDetailsPageEntry

typeRegistry.default:register(v.BadgeDetailsPageEntry)

local BadgeDetailsContent = {}
BadgeDetailsContent.__index = BadgeDetailsContent

function BadgeDetailsContent.new(data)
	return setmetatable({
		badge_id = (data == nil or data.badge_id == nil) and "" or data.badge_id,
		universe_id = (data == nil or data.universe_id == nil) and "" or data.universe_id,
		localized_literals = if data == nil or data.localized_literals == nil then nil else data.localized_literals,
		creator_key = (data == nil or data.creator_key == nil) and "" or data.creator_key,
	}, BadgeDetailsContent)
end

function BadgeDetailsContent:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.badge_id ~= nil and self.badge_id ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.badge_id)
	end

	if self.universe_id ~= nil and self.universe_id ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.universe_id)
	end

	if self.localized_literals ~= nil then
		local buf = self.localized_literals:encode()
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.creator_key ~= nil and self.creator_key ~= "" then
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.creator_key)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function BadgeDetailsContent.decode(buf: buffer)
	local badgeDetailsContent = BadgeDetailsContent.new()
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
				badgeDetailsContent.badge_id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				badgeDetailsContent.universe_id = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				badgeDetailsContent.localized_literals = v.BadgeDetailsContent_LocalizedLiterals.decode(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				badgeDetailsContent.creator_key = buffer.tostring(buf2)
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

	return badgeDetailsContent
end

function BadgeDetailsContent:jsonEncode()
	local v2 = {}

	if self.badge_id ~= nil and self.badge_id ~= "" then
		v2.badgeId = self.badge_id
	end

	if self.universe_id ~= nil and self.universe_id ~= "" then
		v2.universeId = self.universe_id
	end

	if self.localized_literals ~= nil then
		v2.localizedLiterals = self.localized_literals:jsonEncode()
	end

	if self.creator_key ~= nil and self.creator_key ~= "" then
		v2.creatorKey = self.creator_key
	end

	return v2
end

function BadgeDetailsContent:jsonDecode()
	local badgeDetailsContent = BadgeDetailsContent.new()

	if self.badge_id ~= nil then
		badgeDetailsContent.badge_id = self.badge_id
	end

	if self.badgeId ~= nil then
		badgeDetailsContent.badge_id = self.badgeId
	end

	if self.universe_id ~= nil then
		badgeDetailsContent.universe_id = self.universe_id
	end

	if self.universeId ~= nil then
		badgeDetailsContent.universe_id = self.universeId
	end

	if self.localized_literals ~= nil then
		badgeDetailsContent.localized_literals = v.BadgeDetailsContent_LocalizedLiterals.jsonDecode(self.localized_literals)
	end

	if self.localizedLiterals ~= nil then
		badgeDetailsContent.localized_literals = v.BadgeDetailsContent_LocalizedLiterals.jsonDecode(self.localizedLiterals)
	end

	if self.creator_key ~= nil then
		badgeDetailsContent.creator_key = self.creator_key
	end

	if self.creatorKey ~= nil then
		badgeDetailsContent.creator_key = self.creatorKey
	end

	return badgeDetailsContent
end

BadgeDetailsContent.descriptor = {
	name = "BadgeDetailsContent",
	fullName = "roblox.apppageplatform.badges.v1beta1.BadgeDetailsContent",
}

v.BadgeDetailsContent = BadgeDetailsContent

typeRegistry.default:register(v.BadgeDetailsContent)

local BadgeDetailsContent_LocalizedLiterals = {}
BadgeDetailsContent_LocalizedLiterals.__index = BadgeDetailsContent_LocalizedLiterals

function BadgeDetailsContent_LocalizedLiterals.new(data)
	return setmetatable({
		info_table = if data == nil or data.info_table == nil then nil else data.info_table,
		action_module = if data == nil or data.action_module == nil then nil else data.action_module,
		overflow_menu = if data == nil or data.overflow_menu == nil then nil else data.overflow_menu,
	}, BadgeDetailsContent_LocalizedLiterals)
end

function BadgeDetailsContent_LocalizedLiterals:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.info_table ~= nil then
		local buf = self.info_table:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.action_module ~= nil then
		local buf = self.action_module:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.overflow_menu ~= nil then
		local buf = self.overflow_menu:encode()
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function BadgeDetailsContent_LocalizedLiterals.decode(buf: buffer)
	local badgeDetailsContent_LocalizedLiterals = BadgeDetailsContent_LocalizedLiterals.new()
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
				badgeDetailsContent_LocalizedLiterals.info_table = v.BadgeDetailsContent_LocalizedLiterals_InfoTable.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				badgeDetailsContent_LocalizedLiterals.action_module = v.BadgeDetailsContent_LocalizedLiterals_ActionModule.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				badgeDetailsContent_LocalizedLiterals.overflow_menu = v.BadgeDetailsContent_LocalizedLiterals_OverflowMenu.decode(buf2)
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

	return badgeDetailsContent_LocalizedLiterals
end

function BadgeDetailsContent_LocalizedLiterals:jsonEncode()
	local v2 = {}

	if self.info_table ~= nil then
		v2.infoTable = self.info_table:jsonEncode()
	end

	if self.action_module ~= nil then
		v2.actionModule = self.action_module:jsonEncode()
	end

	if self.overflow_menu ~= nil then
		v2.overflowMenu = self.overflow_menu:jsonEncode()
	end

	return v2
end

function BadgeDetailsContent_LocalizedLiterals:jsonDecode()
	local badgeDetailsContent_LocalizedLiterals = BadgeDetailsContent_LocalizedLiterals.new()

	if self.info_table ~= nil then
		badgeDetailsContent_LocalizedLiterals.info_table = v.BadgeDetailsContent_LocalizedLiterals_InfoTable.jsonDecode(self.info_table)
	end

	if self.infoTable ~= nil then
		badgeDetailsContent_LocalizedLiterals.info_table = v.BadgeDetailsContent_LocalizedLiterals_InfoTable.jsonDecode(self.infoTable)
	end

	if self.action_module ~= nil then
		badgeDetailsContent_LocalizedLiterals.action_module = v.BadgeDetailsContent_LocalizedLiterals_ActionModule.jsonDecode(self.action_module)
	end

	if self.actionModule ~= nil then
		badgeDetailsContent_LocalizedLiterals.action_module = v.BadgeDetailsContent_LocalizedLiterals_ActionModule.jsonDecode(self.actionModule)
	end

	if self.overflow_menu ~= nil then
		badgeDetailsContent_LocalizedLiterals.overflow_menu = v.BadgeDetailsContent_LocalizedLiterals_OverflowMenu.jsonDecode(self.overflow_menu)
	end

	if self.overflowMenu ~= nil then
		badgeDetailsContent_LocalizedLiterals.overflow_menu = v.BadgeDetailsContent_LocalizedLiterals_OverflowMenu.jsonDecode(self.overflowMenu)
	end

	return badgeDetailsContent_LocalizedLiterals
end

BadgeDetailsContent_LocalizedLiterals.descriptor = {
	name = "BadgeDetailsContent_LocalizedLiterals",
	fullName = "roblox.apppageplatform.badges.v1beta1.LocalizedLiterals",
}

v.BadgeDetailsContent_LocalizedLiterals = BadgeDetailsContent_LocalizedLiterals

typeRegistry.default:register(v.BadgeDetailsContent_LocalizedLiterals)

local BadgeDetailsContent_LocalizedLiterals_InfoTable = {}
BadgeDetailsContent_LocalizedLiterals_InfoTable.__index = BadgeDetailsContent_LocalizedLiterals_InfoTable

function BadgeDetailsContent_LocalizedLiterals_InfoTable.new(data)
	return setmetatable({
		type_label = (data == nil or data.type_label == nil) and "" or data.type_label,
		earned_label = (data == nil or data.earned_label == nil) and "" or data.earned_label,
		updated_label = (data == nil or data.updated_label == nil) and "" or data.updated_label,
		experience_label = (data == nil or data.experience_label == nil) and "" or data.experience_label,
		rarity_label = (data == nil or data.rarity_label == nil) and "" or data.rarity_label,
		won_yesterday_label = (data == nil or data.won_yesterday_label == nil) and "" or data.won_yesterday_label,
		won_ever_label = (data == nil or data.won_ever_label == nil) and "" or data.won_ever_label,
	}, BadgeDetailsContent_LocalizedLiterals_InfoTable)
end

function BadgeDetailsContent_LocalizedLiterals_InfoTable:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.type_label ~= nil and self.type_label ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.type_label)
	end

	if self.earned_label ~= nil and self.earned_label ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.earned_label)
	end

	if self.updated_label ~= nil and self.updated_label ~= "" then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.updated_label)
	end

	if self.experience_label ~= nil and self.experience_label ~= "" then
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.experience_label)
	end

	if self.rarity_label ~= nil and self.rarity_label ~= "" then
		source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.rarity_label)
	end

	if self.won_yesterday_label ~= nil and self.won_yesterday_label ~= "" then
		source, v2 = proto.writeTag(source, v2, 6, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.won_yesterday_label)
	end

	if self.won_ever_label ~= nil and self.won_ever_label ~= "" then
		source, v2 = proto.writeTag(source, v2, 7, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.won_ever_label)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function BadgeDetailsContent_LocalizedLiterals_InfoTable.decode(buf: buffer)
	local badgeDetailsContent_LocalizedLiterals_InfoTable = BadgeDetailsContent_LocalizedLiterals_InfoTable.new()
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
				badgeDetailsContent_LocalizedLiterals_InfoTable.type_label = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				badgeDetailsContent_LocalizedLiterals_InfoTable.earned_label = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				badgeDetailsContent_LocalizedLiterals_InfoTable.updated_label = buffer.tostring(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				badgeDetailsContent_LocalizedLiterals_InfoTable.experience_label = buffer.tostring(buf2)
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				badgeDetailsContent_LocalizedLiterals_InfoTable.rarity_label = buffer.tostring(buf2)
			elseif tag == 6 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				badgeDetailsContent_LocalizedLiterals_InfoTable.won_yesterday_label = buffer.tostring(buf2)
			elseif tag == 7 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				badgeDetailsContent_LocalizedLiterals_InfoTable.won_ever_label = buffer.tostring(buf2)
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

	return badgeDetailsContent_LocalizedLiterals_InfoTable
end

function BadgeDetailsContent_LocalizedLiterals_InfoTable:jsonEncode()
	local v2 = {}

	if self.type_label ~= nil and self.type_label ~= "" then
		v2.typeLabel = self.type_label
	end

	if self.earned_label ~= nil and self.earned_label ~= "" then
		v2.earnedLabel = self.earned_label
	end

	if self.updated_label ~= nil and self.updated_label ~= "" then
		v2.updatedLabel = self.updated_label
	end

	if self.experience_label ~= nil and self.experience_label ~= "" then
		v2.experienceLabel = self.experience_label
	end

	if self.rarity_label ~= nil and self.rarity_label ~= "" then
		v2.rarityLabel = self.rarity_label
	end

	if self.won_yesterday_label ~= nil and self.won_yesterday_label ~= "" then
		v2.wonYesterdayLabel = self.won_yesterday_label
	end

	if self.won_ever_label ~= nil and self.won_ever_label ~= "" then
		v2.wonEverLabel = self.won_ever_label
	end

	return v2
end

function BadgeDetailsContent_LocalizedLiterals_InfoTable:jsonDecode()
	local badgeDetailsContent_LocalizedLiterals_InfoTable = BadgeDetailsContent_LocalizedLiterals_InfoTable.new()

	if self.type_label ~= nil then
		badgeDetailsContent_LocalizedLiterals_InfoTable.type_label = self.type_label
	end

	if self.typeLabel ~= nil then
		badgeDetailsContent_LocalizedLiterals_InfoTable.type_label = self.typeLabel
	end

	if self.earned_label ~= nil then
		badgeDetailsContent_LocalizedLiterals_InfoTable.earned_label = self.earned_label
	end

	if self.earnedLabel ~= nil then
		badgeDetailsContent_LocalizedLiterals_InfoTable.earned_label = self.earnedLabel
	end

	if self.updated_label ~= nil then
		badgeDetailsContent_LocalizedLiterals_InfoTable.updated_label = self.updated_label
	end

	if self.updatedLabel ~= nil then
		badgeDetailsContent_LocalizedLiterals_InfoTable.updated_label = self.updatedLabel
	end

	if self.experience_label ~= nil then
		badgeDetailsContent_LocalizedLiterals_InfoTable.experience_label = self.experience_label
	end

	if self.experienceLabel ~= nil then
		badgeDetailsContent_LocalizedLiterals_InfoTable.experience_label = self.experienceLabel
	end

	if self.rarity_label ~= nil then
		badgeDetailsContent_LocalizedLiterals_InfoTable.rarity_label = self.rarity_label
	end

	if self.rarityLabel ~= nil then
		badgeDetailsContent_LocalizedLiterals_InfoTable.rarity_label = self.rarityLabel
	end

	if self.won_yesterday_label ~= nil then
		badgeDetailsContent_LocalizedLiterals_InfoTable.won_yesterday_label = self.won_yesterday_label
	end

	if self.wonYesterdayLabel ~= nil then
		badgeDetailsContent_LocalizedLiterals_InfoTable.won_yesterday_label = self.wonYesterdayLabel
	end

	if self.won_ever_label ~= nil then
		badgeDetailsContent_LocalizedLiterals_InfoTable.won_ever_label = self.won_ever_label
	end

	if self.wonEverLabel ~= nil then
		badgeDetailsContent_LocalizedLiterals_InfoTable.won_ever_label = self.wonEverLabel
	end

	return badgeDetailsContent_LocalizedLiterals_InfoTable
end

BadgeDetailsContent_LocalizedLiterals_InfoTable.descriptor = {
	name = "BadgeDetailsContent_LocalizedLiterals_InfoTable",
	fullName = "roblox.apppageplatform.badges.v1beta1.InfoTable",
}

v.BadgeDetailsContent_LocalizedLiterals_InfoTable = BadgeDetailsContent_LocalizedLiterals_InfoTable

typeRegistry.default:register(v.BadgeDetailsContent_LocalizedLiterals_InfoTable)

local BadgeDetailsContent_LocalizedLiterals_ActionModule = {}
BadgeDetailsContent_LocalizedLiterals_ActionModule.__index = BadgeDetailsContent_LocalizedLiterals_ActionModule

function BadgeDetailsContent_LocalizedLiterals_ActionModule.new(p)
	return setmetatable({
		share = (p == nil or p.share == nil) and "" or p.share,
		report = (p == nil or p.report == nil) and "" or p.report,
	}, BadgeDetailsContent_LocalizedLiterals_ActionModule)
end

function BadgeDetailsContent_LocalizedLiterals_ActionModule:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.share ~= nil and self.share ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.share)
	end

	if self.report ~= nil and self.report ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.report)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function BadgeDetailsContent_LocalizedLiterals_ActionModule.decode(buf: buffer)
	local badgeDetailsContent_LocalizedLiterals_ActionModule = BadgeDetailsContent_LocalizedLiterals_ActionModule.new()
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
				badgeDetailsContent_LocalizedLiterals_ActionModule.share = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				badgeDetailsContent_LocalizedLiterals_ActionModule.report = buffer.tostring(buf2)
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

	return badgeDetailsContent_LocalizedLiterals_ActionModule
end

function BadgeDetailsContent_LocalizedLiterals_ActionModule:jsonEncode()
	local v2 = {}

	if self.share ~= nil and self.share ~= "" then
		v2.share = self.share
	end

	if self.report ~= nil and self.report ~= "" then
		v2.report = self.report
	end

	return v2
end

function BadgeDetailsContent_LocalizedLiterals_ActionModule:jsonDecode()
	local badgeDetailsContent_LocalizedLiterals_ActionModule = BadgeDetailsContent_LocalizedLiterals_ActionModule.new()

	if self.share ~= nil then
		badgeDetailsContent_LocalizedLiterals_ActionModule.share = self.share
	end

	if self.report ~= nil then
		badgeDetailsContent_LocalizedLiterals_ActionModule.report = self.report
	end

	return badgeDetailsContent_LocalizedLiterals_ActionModule
end

BadgeDetailsContent_LocalizedLiterals_ActionModule.descriptor = {
	name = "BadgeDetailsContent_LocalizedLiterals_ActionModule",
	fullName = "roblox.apppageplatform.badges.v1beta1.ActionModule",
}

v.BadgeDetailsContent_LocalizedLiterals_ActionModule = BadgeDetailsContent_LocalizedLiterals_ActionModule

typeRegistry.default:register(v.BadgeDetailsContent_LocalizedLiterals_ActionModule)

local BadgeDetailsContent_LocalizedLiterals_OverflowMenu = {}
BadgeDetailsContent_LocalizedLiterals_OverflowMenu.__index = BadgeDetailsContent_LocalizedLiterals_OverflowMenu

function BadgeDetailsContent_LocalizedLiterals_OverflowMenu.new(p)
	return setmetatable({
		report = (p == nil or p.report == nil) and "" or p.report,
		remove = (p == nil or p.remove == nil) and "" or p.remove,
	}, BadgeDetailsContent_LocalizedLiterals_OverflowMenu)
end

function BadgeDetailsContent_LocalizedLiterals_OverflowMenu:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.report ~= nil and self.report ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.report)
	end

	if self.remove ~= nil and self.remove ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.remove)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function BadgeDetailsContent_LocalizedLiterals_OverflowMenu.decode(buf: buffer)
	local badgeDetailsContent_LocalizedLiterals_OverflowMenu = BadgeDetailsContent_LocalizedLiterals_OverflowMenu.new()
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
				badgeDetailsContent_LocalizedLiterals_OverflowMenu.report = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				badgeDetailsContent_LocalizedLiterals_OverflowMenu.remove = buffer.tostring(buf2)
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

	return badgeDetailsContent_LocalizedLiterals_OverflowMenu
end

function BadgeDetailsContent_LocalizedLiterals_OverflowMenu:jsonEncode()
	local v2 = {}

	if self.report ~= nil and self.report ~= "" then
		v2.report = self.report
	end

	if self.remove ~= nil and self.remove ~= "" then
		v2.remove = self.remove
	end

	return v2
end

function BadgeDetailsContent_LocalizedLiterals_OverflowMenu:jsonDecode()
	local badgeDetailsContent_LocalizedLiterals_OverflowMenu = BadgeDetailsContent_LocalizedLiterals_OverflowMenu.new()

	if self.report ~= nil then
		badgeDetailsContent_LocalizedLiterals_OverflowMenu.report = self.report
	end

	if self.remove ~= nil then
		badgeDetailsContent_LocalizedLiterals_OverflowMenu.remove = self.remove
	end

	return badgeDetailsContent_LocalizedLiterals_OverflowMenu
end

BadgeDetailsContent_LocalizedLiterals_OverflowMenu.descriptor = {
	name = "BadgeDetailsContent_LocalizedLiterals_OverflowMenu",
	fullName = "roblox.apppageplatform.badges.v1beta1.OverflowMenu",
}

v.BadgeDetailsContent_LocalizedLiterals_OverflowMenu = BadgeDetailsContent_LocalizedLiterals_OverflowMenu

typeRegistry.default:register(v.BadgeDetailsContent_LocalizedLiterals_OverflowMenu)

return {
	BadgeDetailsPageRequest = v.BadgeDetailsPageRequest,
	BadgeDetailsPageResponse = v.BadgeDetailsPageResponse,
	BadgeDetailsPageV2Response = v.BadgeDetailsPageV2Response,
	BadgeDetailsPageEntry = v.BadgeDetailsPageEntry,
	BadgeDetailsContent = v.BadgeDetailsContent,
	BadgeDetailsContent_LocalizedLiterals = v.BadgeDetailsContent_LocalizedLiterals,
	BadgeDetailsContent_LocalizedLiterals_InfoTable = v.BadgeDetailsContent_LocalizedLiterals_InfoTable,
	BadgeDetailsContent_LocalizedLiterals_ActionModule = v.BadgeDetailsContent_LocalizedLiterals_ActionModule,
	BadgeDetailsContent_LocalizedLiterals_OverflowMenu = v.BadgeDetailsContent_LocalizedLiterals_OverflowMenu,
}