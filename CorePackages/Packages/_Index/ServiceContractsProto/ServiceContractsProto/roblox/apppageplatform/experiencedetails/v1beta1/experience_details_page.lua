local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local hydration_content = require(script.Parent.Parent.Parent.shared.v1beta1.hydration_content)

local template_entry = require(script.Parent.Parent.Parent.shared.v1beta1.template_entry)

local page_entry_content = require(script.Parent.Parent.Parent.shared.v1beta1.page_entry_content)

local client_capabilities = require(script.Parent.Parent.Parent.shared.v1beta1.client_capabilities)

local ExperienceDetailsPageRequest = {}
ExperienceDetailsPageRequest.__index = ExperienceDetailsPageRequest

function ExperienceDetailsPageRequest.new(p)
	return setmetatable({
		cached_roblox_component_to_template_id = if p == nil or p.cached_roblox_component_to_template_id == nil
			then {}
			else p.cached_roblox_component_to_template_id,
		client_capabilities = if p == nil or p.client_capabilities == nil then nil else p.client_capabilities,
	}, ExperienceDetailsPageRequest)
end

function ExperienceDetailsPageRequest:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if
		self.cached_roblox_component_to_template_id ~= nil
		and next(self.cached_roblox_component_to_template_id) ~= nil
	then
		for k, v3 in self.cached_roblox_component_to_template_id do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, v3)
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.client_capabilities ~= nil then
		local buf = self.client_capabilities:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ExperienceDetailsPageRequest.decode(buf: buffer)
	local experienceDetailsPageRequest = ExperienceDetailsPageRequest.new()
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

				local decoded = v.ExperienceDetailsPageRequest_CachedRobloxComponentToTemplateIdEntry.decode(buf2)

				experienceDetailsPageRequest.cached_roblox_component_to_template_id[decoded.key or ""] = decoded.value
					or ""
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				experienceDetailsPageRequest.client_capabilities = client_capabilities.ClientCapabilities.decode(buf2)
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

	return experienceDetailsPageRequest
end

function ExperienceDetailsPageRequest:jsonEncode()
	local v2 = {}

	if
		self.cached_roblox_component_to_template_id ~= nil
		and next(self.cached_roblox_component_to_template_id) ~= nil
	then
		local cachedRobloxComponentToTemplateId = {}
		for k, v3 in self.cached_roblox_component_to_template_id do
			cachedRobloxComponentToTemplateId[k] = v3
		end
		v2.cachedRobloxComponentToTemplateId = cachedRobloxComponentToTemplateId
	end

	if self.client_capabilities ~= nil then
		v2.clientCapabilities = self.client_capabilities:jsonEncode()
	end

	return v2
end

function ExperienceDetailsPageRequest:jsonDecode()
	local experienceDetailsPageRequest = ExperienceDetailsPageRequest.new()

	if self.cached_roblox_component_to_template_id ~= nil then
		local cached_roblox_component_to_template_id = {}
		for k, v2 in self.cached_roblox_component_to_template_id do
			cached_roblox_component_to_template_id[k] = v2
		end

		experienceDetailsPageRequest.cached_roblox_component_to_template_id = cached_roblox_component_to_template_id
	end

	if self.cachedRobloxComponentToTemplateId ~= nil then
		local cached_roblox_component_to_template_id = {}
		for k, v2 in self.cachedRobloxComponentToTemplateId do
			cached_roblox_component_to_template_id[k] = v2
		end

		experienceDetailsPageRequest.cached_roblox_component_to_template_id = cached_roblox_component_to_template_id
	end

	if self.client_capabilities ~= nil then
		experienceDetailsPageRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.client_capabilities
		)
	end

	if self.clientCapabilities ~= nil then
		experienceDetailsPageRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.clientCapabilities
		)
	end

	return experienceDetailsPageRequest
end

ExperienceDetailsPageRequest.descriptor = {
	name = "ExperienceDetailsPageRequest",
	fullName = "roblox.apppageplatform.experiencedetails.v1beta1.ExperienceDetailsPageRequest",
}

v.ExperienceDetailsPageRequest = ExperienceDetailsPageRequest

typeRegistry.default:register(v.ExperienceDetailsPageRequest)

local ExperienceDetailsPageRequest_CachedRobloxComponentToTemplateIdEntry = {}
ExperienceDetailsPageRequest_CachedRobloxComponentToTemplateIdEntry.__index = ExperienceDetailsPageRequest_CachedRobloxComponentToTemplateIdEntry

function ExperienceDetailsPageRequest_CachedRobloxComponentToTemplateIdEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, ExperienceDetailsPageRequest_CachedRobloxComponentToTemplateIdEntry)
end

function ExperienceDetailsPageRequest_CachedRobloxComponentToTemplateIdEntry:encode(): buffer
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

function ExperienceDetailsPageRequest_CachedRobloxComponentToTemplateIdEntry.decode(buf: buffer)
	local experienceDetailsPageRequest_CachedRobloxComponentToTemplateIdEntry = ExperienceDetailsPageRequest_CachedRobloxComponentToTemplateIdEntry.new()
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
				experienceDetailsPageRequest_CachedRobloxComponentToTemplateIdEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				experienceDetailsPageRequest_CachedRobloxComponentToTemplateIdEntry.value = buffer.tostring(buf2)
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

	return experienceDetailsPageRequest_CachedRobloxComponentToTemplateIdEntry
end

function ExperienceDetailsPageRequest_CachedRobloxComponentToTemplateIdEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function ExperienceDetailsPageRequest_CachedRobloxComponentToTemplateIdEntry:jsonDecode()
	local experienceDetailsPageRequest_CachedRobloxComponentToTemplateIdEntry = ExperienceDetailsPageRequest_CachedRobloxComponentToTemplateIdEntry.new()

	if self.key ~= nil then
		experienceDetailsPageRequest_CachedRobloxComponentToTemplateIdEntry.key = self.key
	end

	if self.value ~= nil then
		experienceDetailsPageRequest_CachedRobloxComponentToTemplateIdEntry.value = self.value
	end

	return experienceDetailsPageRequest_CachedRobloxComponentToTemplateIdEntry
end

ExperienceDetailsPageRequest_CachedRobloxComponentToTemplateIdEntry.descriptor = {
	name = "ExperienceDetailsPageRequest_CachedRobloxComponentToTemplateIdEntry",
	fullName = "roblox.apppageplatform.experiencedetails.v1beta1.CachedRobloxComponentToTemplateIdEntry",
}

v.ExperienceDetailsPageRequest_CachedRobloxComponentToTemplateIdEntry = ExperienceDetailsPageRequest_CachedRobloxComponentToTemplateIdEntry

typeRegistry.default:register(v.ExperienceDetailsPageRequest_CachedRobloxComponentToTemplateIdEntry)

local ExperienceDetailsPageResponse = {}
ExperienceDetailsPageResponse.__index = ExperienceDetailsPageResponse

function ExperienceDetailsPageResponse.new(data)
	return setmetatable({
		page_entries = if data == nil or data.page_entries == nil then {} else data.page_entries,
		hydration_data = if data == nil or data.hydration_data == nil then nil else data.hydration_data,
		templates = if data == nil or data.templates == nil then {} else data.templates,
		localized_literals = if data == nil or data.localized_literals == nil then {} else data.localized_literals,
	}, ExperienceDetailsPageResponse)
end

function ExperienceDetailsPageResponse:encode(): buffer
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

function ExperienceDetailsPageResponse.decode(buf: buffer)
	local experienceDetailsPageResponse = ExperienceDetailsPageResponse.new()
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
					experienceDetailsPageResponse.page_entries,
					page_entry_content.UniversalPageEntry.decode(buf2)
				)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				experienceDetailsPageResponse.hydration_data = hydration_content.HydrationContent.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.ExperienceDetailsPageResponse_TemplatesEntry.decode(buf2)

				local templateEntry = template_entry.TemplateEntry.new()

				experienceDetailsPageResponse.templates[decoded.key or ""] = decoded.value or templateEntry
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.ExperienceDetailsPageResponse_LocalizedLiteralsEntry.decode(buf2)

				experienceDetailsPageResponse.localized_literals[decoded.key or ""] = decoded.value or ""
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

	return experienceDetailsPageResponse
end

function ExperienceDetailsPageResponse:jsonEncode()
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

function ExperienceDetailsPageResponse:jsonDecode()
	local experienceDetailsPageResponse = ExperienceDetailsPageResponse.new()

	if self.page_entries ~= nil then
		local page_entries = {}
		for _, page_entry in self.page_entries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(page_entry)
			)
		end

		experienceDetailsPageResponse.page_entries = page_entries
	end

	if self.pageEntries ~= nil then
		local page_entries = {}
		for _, pageEntry in self.pageEntries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(pageEntry)
			)
		end

		experienceDetailsPageResponse.page_entries = page_entries
	end

	if self.hydration_data ~= nil then
		experienceDetailsPageResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydration_data
		)
	end

	if self.hydrationData ~= nil then
		experienceDetailsPageResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydrationData
		)
	end

	if self.templates ~= nil then
		local templates = {}
		for k, template in self.templates do
			templates[k] = template_entry.TemplateEntry.jsonDecode(template)
		end

		experienceDetailsPageResponse.templates = templates
	end

	if self.localized_literals ~= nil then
		local localized_literals = {}
		for k, localized_literal in self.localized_literals do
			localized_literals[k] = localized_literal
		end

		experienceDetailsPageResponse.localized_literals = localized_literals
	end

	if self.localizedLiterals ~= nil then
		local localized_literals = {}
		for k, localizedLiteral in self.localizedLiterals do
			localized_literals[k] = localizedLiteral
		end

		experienceDetailsPageResponse.localized_literals = localized_literals
	end

	return experienceDetailsPageResponse
end

ExperienceDetailsPageResponse.descriptor = {
	name = "ExperienceDetailsPageResponse",
	fullName = "roblox.apppageplatform.experiencedetails.v1beta1.ExperienceDetailsPageResponse",
}

v.ExperienceDetailsPageResponse = ExperienceDetailsPageResponse

typeRegistry.default:register(v.ExperienceDetailsPageResponse)

local ExperienceDetailsPageResponse_TemplatesEntry = {}
ExperienceDetailsPageResponse_TemplatesEntry.__index = ExperienceDetailsPageResponse_TemplatesEntry

function ExperienceDetailsPageResponse_TemplatesEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, ExperienceDetailsPageResponse_TemplatesEntry)
end

function ExperienceDetailsPageResponse_TemplatesEntry:encode(): buffer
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

function ExperienceDetailsPageResponse_TemplatesEntry.decode(buf: buffer)
	local experienceDetailsPageResponse_TemplatesEntry = ExperienceDetailsPageResponse_TemplatesEntry.new()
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
				experienceDetailsPageResponse_TemplatesEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				experienceDetailsPageResponse_TemplatesEntry.value = template_entry.TemplateEntry.decode(buf2)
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

	return experienceDetailsPageResponse_TemplatesEntry
end

function ExperienceDetailsPageResponse_TemplatesEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function ExperienceDetailsPageResponse_TemplatesEntry:jsonDecode()
	local experienceDetailsPageResponse_TemplatesEntry = ExperienceDetailsPageResponse_TemplatesEntry.new()

	if self.key ~= nil then
		experienceDetailsPageResponse_TemplatesEntry.key = self.key
	end

	if self.value ~= nil then
		experienceDetailsPageResponse_TemplatesEntry.value = template_entry.TemplateEntry.jsonDecode(self.value)
	end

	return experienceDetailsPageResponse_TemplatesEntry
end

ExperienceDetailsPageResponse_TemplatesEntry.descriptor = {
	name = "ExperienceDetailsPageResponse_TemplatesEntry",
	fullName = "roblox.apppageplatform.experiencedetails.v1beta1.TemplatesEntry",
}

v.ExperienceDetailsPageResponse_TemplatesEntry = ExperienceDetailsPageResponse_TemplatesEntry

typeRegistry.default:register(v.ExperienceDetailsPageResponse_TemplatesEntry)

local ExperienceDetailsPageResponse_LocalizedLiteralsEntry = {}
ExperienceDetailsPageResponse_LocalizedLiteralsEntry.__index = ExperienceDetailsPageResponse_LocalizedLiteralsEntry

function ExperienceDetailsPageResponse_LocalizedLiteralsEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, ExperienceDetailsPageResponse_LocalizedLiteralsEntry)
end

function ExperienceDetailsPageResponse_LocalizedLiteralsEntry:encode(): buffer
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

function ExperienceDetailsPageResponse_LocalizedLiteralsEntry.decode(buf: buffer)
	local experienceDetailsPageResponse_LocalizedLiteralsEntry = ExperienceDetailsPageResponse_LocalizedLiteralsEntry.new()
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
				experienceDetailsPageResponse_LocalizedLiteralsEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				experienceDetailsPageResponse_LocalizedLiteralsEntry.value = buffer.tostring(buf2)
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

	return experienceDetailsPageResponse_LocalizedLiteralsEntry
end

function ExperienceDetailsPageResponse_LocalizedLiteralsEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function ExperienceDetailsPageResponse_LocalizedLiteralsEntry:jsonDecode()
	local experienceDetailsPageResponse_LocalizedLiteralsEntry = ExperienceDetailsPageResponse_LocalizedLiteralsEntry.new()

	if self.key ~= nil then
		experienceDetailsPageResponse_LocalizedLiteralsEntry.key = self.key
	end

	if self.value ~= nil then
		experienceDetailsPageResponse_LocalizedLiteralsEntry.value = self.value
	end

	return experienceDetailsPageResponse_LocalizedLiteralsEntry
end

ExperienceDetailsPageResponse_LocalizedLiteralsEntry.descriptor = {
	name = "ExperienceDetailsPageResponse_LocalizedLiteralsEntry",
	fullName = "roblox.apppageplatform.experiencedetails.v1beta1.LocalizedLiteralsEntry",
}

v.ExperienceDetailsPageResponse_LocalizedLiteralsEntry = ExperienceDetailsPageResponse_LocalizedLiteralsEntry

typeRegistry.default:register(v.ExperienceDetailsPageResponse_LocalizedLiteralsEntry)

return {
	ExperienceDetailsPageRequest = v.ExperienceDetailsPageRequest,
	ExperienceDetailsPageResponse = v.ExperienceDetailsPageResponse,
}