local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local hydration_content = require(script.Parent.Parent.Parent.shared.v1beta1.hydration_content)

local template_entry = require(script.Parent.Parent.Parent.shared.v1beta1.template_entry)

local page_entry_content = require(script.Parent.Parent.Parent.shared.v1beta1.page_entry_content)

local ExperienceEventDetailsPageRequest = {}
ExperienceEventDetailsPageRequest.__index = ExperienceEventDetailsPageRequest

function ExperienceEventDetailsPageRequest.new(p)
	return setmetatable({
		event_id = if p == nil or p.event_id == nil then 0 else p.event_id,
		user_id = if p == nil or p.user_id == nil then 0 else p.user_id,
	}, ExperienceEventDetailsPageRequest)
end

function ExperienceEventDetailsPageRequest:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.event_id ~= nil and self.event_id ~= 0 then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.event_id)
	end

	if self.user_id ~= nil and self.user_id ~= 0 then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.user_id)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ExperienceEventDetailsPageRequest.decode(buf: buffer)
	local experienceEventDetailsPageRequest = ExperienceEventDetailsPageRequest.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local event_id
				event_id, v2 = proto.readVarIntI64(buf, v2)
				experienceEventDetailsPageRequest.event_id = event_id
			elseif tag == 2 then
				local user_id
				user_id, v2 = proto.readVarIntI64(buf, v2)
				experienceEventDetailsPageRequest.user_id = user_id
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

	return experienceEventDetailsPageRequest
end

function ExperienceEventDetailsPageRequest:jsonEncode()
	local v2 = {}

	if self.event_id ~= nil and self.event_id ~= 0 then
		v2.eventId = self.event_id
	end

	if self.user_id ~= nil and self.user_id ~= 0 then
		v2.userId = self.user_id
	end

	return v2
end

function ExperienceEventDetailsPageRequest:jsonDecode()
	local experienceEventDetailsPageRequest = ExperienceEventDetailsPageRequest.new()

	if self.event_id ~= nil then
		experienceEventDetailsPageRequest.event_id = self.event_id
	end

	if self.eventId ~= nil then
		experienceEventDetailsPageRequest.event_id = self.eventId
	end

	if self.user_id ~= nil then
		experienceEventDetailsPageRequest.user_id = self.user_id
	end

	if self.userId ~= nil then
		experienceEventDetailsPageRequest.user_id = self.userId
	end

	return experienceEventDetailsPageRequest
end

ExperienceEventDetailsPageRequest.descriptor = {
	name = "ExperienceEventDetailsPageRequest",
	fullName = "roblox.apppageplatform.experienceevents.v1beta1.ExperienceEventDetailsPageRequest",
}

v.ExperienceEventDetailsPageRequest = ExperienceEventDetailsPageRequest

typeRegistry.default:register(v.ExperienceEventDetailsPageRequest)

local ExperienceEventDetailsPageResponse = {}
ExperienceEventDetailsPageResponse.__index = ExperienceEventDetailsPageResponse

function ExperienceEventDetailsPageResponse.new(data)
	return setmetatable({
		page_entries = if data == nil or data.page_entries == nil then {} else data.page_entries,
		hydration_data = if data == nil or data.hydration_data == nil then nil else data.hydration_data,
		templates = if data == nil or data.templates == nil then {} else data.templates,
		localized_literals = if data == nil or data.localized_literals == nil then {} else data.localized_literals,
	}, ExperienceEventDetailsPageResponse)
end

function ExperienceEventDetailsPageResponse:encode(): buffer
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

	if self.localized_literals ~= nil and next(self.localized_literals) ~= nil then
		for k, localized_literal in self.localized_literals do
			local buf = buffer.create(0)

			local v3, v4 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeString(v3, v4, k)
			v3, v4 = proto.writeTag(v3, v4, 2, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeString(v3, v4, localized_literal)
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v3, v4)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ExperienceEventDetailsPageResponse.decode(buf: buffer)
	local experienceEventDetailsPageResponse = ExperienceEventDetailsPageResponse.new()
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
					experienceEventDetailsPageResponse.page_entries,
					page_entry_content.UniversalPageEntry.decode(buf2)
				)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				experienceEventDetailsPageResponse.hydration_data = hydration_content.HydrationContent.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.ExperienceEventDetailsPageResponse_TemplatesEntry.decode(buf2)

				local templateEntry = template_entry.TemplateEntry.new()

				experienceEventDetailsPageResponse.templates[decoded.key or ""] = decoded.value or templateEntry
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.ExperienceEventDetailsPageResponse_LocalizedLiteralsEntry.decode(buf2)

				experienceEventDetailsPageResponse.localized_literals[decoded.key or ""] = decoded.value or ""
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

	return experienceEventDetailsPageResponse
end

function ExperienceEventDetailsPageResponse:jsonEncode()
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

	if self.localized_literals ~= nil and next(self.localized_literals) ~= nil then
		local localizedLiterals = {}
		for k, localized_literal in self.localized_literals do
			localizedLiterals[k] = localized_literal
		end
		v2.localizedLiterals = localizedLiterals
	end

	return v2
end

function ExperienceEventDetailsPageResponse:jsonDecode()
	local experienceEventDetailsPageResponse = ExperienceEventDetailsPageResponse.new()

	if self.page_entries ~= nil then
		local page_entries = {}
		for _, page_entry in self.page_entries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(page_entry)
			)
		end

		experienceEventDetailsPageResponse.page_entries = page_entries
	end

	if self.pageEntries ~= nil then
		local page_entries = {}
		for _, pageEntry in self.pageEntries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(pageEntry)
			)
		end

		experienceEventDetailsPageResponse.page_entries = page_entries
	end

	if self.hydration_data ~= nil then
		experienceEventDetailsPageResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydration_data
		)
	end

	if self.hydrationData ~= nil then
		experienceEventDetailsPageResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydrationData
		)
	end

	if self.templates ~= nil then
		local templates = {}
		for k, template in self.templates do
			templates[k] = template_entry.TemplateEntry.jsonDecode(template)
		end

		experienceEventDetailsPageResponse.templates = templates
	end

	if self.localized_literals ~= nil then
		local localized_literals = {}
		for k, localized_literal in self.localized_literals do
			localized_literals[k] = localized_literal
		end

		experienceEventDetailsPageResponse.localized_literals = localized_literals
	end

	if self.localizedLiterals ~= nil then
		local localized_literals = {}
		for k, localizedLiteral in self.localizedLiterals do
			localized_literals[k] = localizedLiteral
		end

		experienceEventDetailsPageResponse.localized_literals = localized_literals
	end

	return experienceEventDetailsPageResponse
end

ExperienceEventDetailsPageResponse.descriptor = {
	name = "ExperienceEventDetailsPageResponse",
	fullName = "roblox.apppageplatform.experienceevents.v1beta1.ExperienceEventDetailsPageResponse",
}

v.ExperienceEventDetailsPageResponse = ExperienceEventDetailsPageResponse

typeRegistry.default:register(v.ExperienceEventDetailsPageResponse)

local ExperienceEventDetailsPageResponse_TemplatesEntry = {}
ExperienceEventDetailsPageResponse_TemplatesEntry.__index = ExperienceEventDetailsPageResponse_TemplatesEntry

function ExperienceEventDetailsPageResponse_TemplatesEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, ExperienceEventDetailsPageResponse_TemplatesEntry)
end

function ExperienceEventDetailsPageResponse_TemplatesEntry:encode(): buffer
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

function ExperienceEventDetailsPageResponse_TemplatesEntry.decode(buf: buffer)
	local experienceEventDetailsPageResponse_TemplatesEntry = ExperienceEventDetailsPageResponse_TemplatesEntry.new()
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
				experienceEventDetailsPageResponse_TemplatesEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				experienceEventDetailsPageResponse_TemplatesEntry.value = template_entry.TemplateEntry.decode(buf2)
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

	return experienceEventDetailsPageResponse_TemplatesEntry
end

function ExperienceEventDetailsPageResponse_TemplatesEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function ExperienceEventDetailsPageResponse_TemplatesEntry:jsonDecode()
	local experienceEventDetailsPageResponse_TemplatesEntry = ExperienceEventDetailsPageResponse_TemplatesEntry.new()

	if self.key ~= nil then
		experienceEventDetailsPageResponse_TemplatesEntry.key = self.key
	end

	if self.value ~= nil then
		experienceEventDetailsPageResponse_TemplatesEntry.value = template_entry.TemplateEntry.jsonDecode(self.value)
	end

	return experienceEventDetailsPageResponse_TemplatesEntry
end

ExperienceEventDetailsPageResponse_TemplatesEntry.descriptor = {
	name = "ExperienceEventDetailsPageResponse_TemplatesEntry",
	fullName = "roblox.apppageplatform.experienceevents.v1beta1.TemplatesEntry",
}

v.ExperienceEventDetailsPageResponse_TemplatesEntry = ExperienceEventDetailsPageResponse_TemplatesEntry

typeRegistry.default:register(v.ExperienceEventDetailsPageResponse_TemplatesEntry)

local ExperienceEventDetailsPageResponse_LocalizedLiteralsEntry = {}
ExperienceEventDetailsPageResponse_LocalizedLiteralsEntry.__index = ExperienceEventDetailsPageResponse_LocalizedLiteralsEntry

function ExperienceEventDetailsPageResponse_LocalizedLiteralsEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, ExperienceEventDetailsPageResponse_LocalizedLiteralsEntry)
end

function ExperienceEventDetailsPageResponse_LocalizedLiteralsEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil and self.value ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.value)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ExperienceEventDetailsPageResponse_LocalizedLiteralsEntry.decode(buf: buffer)
	local experienceEventDetailsPageResponse_LocalizedLiteralsEntry = ExperienceEventDetailsPageResponse_LocalizedLiteralsEntry.new()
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
				experienceEventDetailsPageResponse_LocalizedLiteralsEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				experienceEventDetailsPageResponse_LocalizedLiteralsEntry.value = buffer.tostring(buf2)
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

	return experienceEventDetailsPageResponse_LocalizedLiteralsEntry
end

function ExperienceEventDetailsPageResponse_LocalizedLiteralsEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function ExperienceEventDetailsPageResponse_LocalizedLiteralsEntry:jsonDecode()
	local experienceEventDetailsPageResponse_LocalizedLiteralsEntry = ExperienceEventDetailsPageResponse_LocalizedLiteralsEntry.new()

	if self.key ~= nil then
		experienceEventDetailsPageResponse_LocalizedLiteralsEntry.key = self.key
	end

	if self.value ~= nil then
		experienceEventDetailsPageResponse_LocalizedLiteralsEntry.value = self.value
	end

	return experienceEventDetailsPageResponse_LocalizedLiteralsEntry
end

ExperienceEventDetailsPageResponse_LocalizedLiteralsEntry.descriptor = {
	name = "ExperienceEventDetailsPageResponse_LocalizedLiteralsEntry",
	fullName = "roblox.apppageplatform.experienceevents.v1beta1.LocalizedLiteralsEntry",
}

v.ExperienceEventDetailsPageResponse_LocalizedLiteralsEntry = ExperienceEventDetailsPageResponse_LocalizedLiteralsEntry

typeRegistry.default:register(v.ExperienceEventDetailsPageResponse_LocalizedLiteralsEntry)

return {
	ExperienceEventDetailsPageRequest = v.ExperienceEventDetailsPageRequest,
	ExperienceEventDetailsPageResponse = v.ExperienceEventDetailsPageResponse,
}