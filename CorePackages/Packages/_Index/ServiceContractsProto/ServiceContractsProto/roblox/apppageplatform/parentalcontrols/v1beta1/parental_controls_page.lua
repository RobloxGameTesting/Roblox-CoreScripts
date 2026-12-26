local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local struct = require(script.Parent.Parent.Parent.Parent.Parent.google.protobuf.struct)

local client_capabilities = require(script.Parent.Parent.Parent.shared.v1beta1.client_capabilities)

local hydration_content = require(script.Parent.Parent.Parent.shared.v1beta1.hydration_content)

local page_entry_content = require(script.Parent.Parent.Parent.shared.v1beta1.page_entry_content)

local template_entry = require(script.Parent.Parent.Parent.shared.v1beta1.template_entry)

local ParentalControlsPageRequest = {}
ParentalControlsPageRequest.__index = ParentalControlsPageRequest

function ParentalControlsPageRequest.new(data)
	return setmetatable({
		cached_roblox_component_to_template_id = if data == nil or data.cached_roblox_component_to_template_id == nil
			then {}
			else data.cached_roblox_component_to_template_id,
		client_capabilities = if data == nil or data.client_capabilities == nil then nil else data.client_capabilities,
		page_key = (data == nil or data.page_key == nil) and "" or data.page_key,
		page_params = if data == nil or data.page_params == nil then nil else data.page_params,
		pagination = if data == nil or data.pagination == nil then nil else data.pagination,
	}, ParentalControlsPageRequest)
end

function ParentalControlsPageRequest:encode(): buffer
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

	if self.page_key ~= nil and self.page_key ~= "" then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.page_key)
	end

	if self.page_params ~= nil then
		local buf = self.page_params:encode()
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.pagination ~= nil then
		local buf = self.pagination:encode()
		source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ParentalControlsPageRequest.decode(buf: buffer)
	local parentalControlsPageRequest = ParentalControlsPageRequest.new()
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

				local decoded = v.ParentalControlsPageRequest_CachedRobloxComponentToTemplateIdEntry.decode(buf2)

				parentalControlsPageRequest.cached_roblox_component_to_template_id[decoded.key or ""] = decoded.value
					or ""
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				parentalControlsPageRequest.client_capabilities = client_capabilities.ClientCapabilities.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				parentalControlsPageRequest.page_key = buffer.tostring(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				parentalControlsPageRequest.page_params = struct.Struct.decode(buf2)
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				parentalControlsPageRequest.pagination = v.RequestPagination.decode(buf2)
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

	return parentalControlsPageRequest
end

function ParentalControlsPageRequest:jsonEncode()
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

	if self.page_key ~= nil and self.page_key ~= "" then
		v2.pageKey = self.page_key
	end

	if self.page_params ~= nil then
		v2.pageParams = self.page_params:jsonEncode()
	end

	if self.pagination ~= nil then
		v2.pagination = self.pagination:jsonEncode()
	end

	return v2
end

function ParentalControlsPageRequest:jsonDecode()
	local parentalControlsPageRequest = ParentalControlsPageRequest.new()

	if self.cached_roblox_component_to_template_id ~= nil then
		local cached_roblox_component_to_template_id = {}
		for k, v2 in self.cached_roblox_component_to_template_id do
			cached_roblox_component_to_template_id[k] = v2
		end

		parentalControlsPageRequest.cached_roblox_component_to_template_id = cached_roblox_component_to_template_id
	end

	if self.cachedRobloxComponentToTemplateId ~= nil then
		local cached_roblox_component_to_template_id = {}
		for k, v2 in self.cachedRobloxComponentToTemplateId do
			cached_roblox_component_to_template_id[k] = v2
		end

		parentalControlsPageRequest.cached_roblox_component_to_template_id = cached_roblox_component_to_template_id
	end

	if self.client_capabilities ~= nil then
		parentalControlsPageRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.client_capabilities
		)
	end

	if self.clientCapabilities ~= nil then
		parentalControlsPageRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.clientCapabilities
		)
	end

	if self.page_key ~= nil then
		parentalControlsPageRequest.page_key = self.page_key
	end

	if self.pageKey ~= nil then
		parentalControlsPageRequest.page_key = self.pageKey
	end

	if self.page_params ~= nil then
		parentalControlsPageRequest.page_params = struct.Struct.jsonDecode(self.page_params)
	end

	if self.pageParams ~= nil then
		parentalControlsPageRequest.page_params = struct.Struct.jsonDecode(self.pageParams)
	end

	if self.pagination ~= nil then
		parentalControlsPageRequest.pagination = v.RequestPagination.jsonDecode(self.pagination)
	end

	return parentalControlsPageRequest
end

ParentalControlsPageRequest.descriptor = {
	name = "ParentalControlsPageRequest",
	fullName = "roblox.apppageplatform.parentalcontrols.v1beta1.ParentalControlsPageRequest",
}

v.ParentalControlsPageRequest = ParentalControlsPageRequest

typeRegistry.default:register(v.ParentalControlsPageRequest)

local ParentalControlsPageRequest_CachedRobloxComponentToTemplateIdEntry = {}
ParentalControlsPageRequest_CachedRobloxComponentToTemplateIdEntry.__index = ParentalControlsPageRequest_CachedRobloxComponentToTemplateIdEntry

function ParentalControlsPageRequest_CachedRobloxComponentToTemplateIdEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, ParentalControlsPageRequest_CachedRobloxComponentToTemplateIdEntry)
end

function ParentalControlsPageRequest_CachedRobloxComponentToTemplateIdEntry:encode(): buffer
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

function ParentalControlsPageRequest_CachedRobloxComponentToTemplateIdEntry.decode(buf: buffer)
	local parentalControlsPageRequest_CachedRobloxComponentToTemplateIdEntry = ParentalControlsPageRequest_CachedRobloxComponentToTemplateIdEntry.new()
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
				parentalControlsPageRequest_CachedRobloxComponentToTemplateIdEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				parentalControlsPageRequest_CachedRobloxComponentToTemplateIdEntry.value = buffer.tostring(buf2)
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

	return parentalControlsPageRequest_CachedRobloxComponentToTemplateIdEntry
end

function ParentalControlsPageRequest_CachedRobloxComponentToTemplateIdEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function ParentalControlsPageRequest_CachedRobloxComponentToTemplateIdEntry:jsonDecode()
	local parentalControlsPageRequest_CachedRobloxComponentToTemplateIdEntry = ParentalControlsPageRequest_CachedRobloxComponentToTemplateIdEntry.new()

	if self.key ~= nil then
		parentalControlsPageRequest_CachedRobloxComponentToTemplateIdEntry.key = self.key
	end

	if self.value ~= nil then
		parentalControlsPageRequest_CachedRobloxComponentToTemplateIdEntry.value = self.value
	end

	return parentalControlsPageRequest_CachedRobloxComponentToTemplateIdEntry
end

ParentalControlsPageRequest_CachedRobloxComponentToTemplateIdEntry.descriptor = {
	name = "ParentalControlsPageRequest_CachedRobloxComponentToTemplateIdEntry",
	fullName = "roblox.apppageplatform.parentalcontrols.v1beta1.CachedRobloxComponentToTemplateIdEntry",
}

v.ParentalControlsPageRequest_CachedRobloxComponentToTemplateIdEntry = ParentalControlsPageRequest_CachedRobloxComponentToTemplateIdEntry

typeRegistry.default:register(v.ParentalControlsPageRequest_CachedRobloxComponentToTemplateIdEntry)

local ParentalControlsPageResponse = {}
ParentalControlsPageResponse.__index = ParentalControlsPageResponse

function ParentalControlsPageResponse.new(data)
	return setmetatable({
		page_entries = if data == nil or data.page_entries == nil then {} else data.page_entries,
		hydration_data = if data == nil or data.hydration_data == nil then nil else data.hydration_data,
		templates = if data == nil or data.templates == nil then {} else data.templates,
		localized_literals = if data == nil or data.localized_literals == nil then {} else data.localized_literals,
		pagination = if data == nil or data.pagination == nil then nil else data.pagination,
	}, ParentalControlsPageResponse)
end

function ParentalControlsPageResponse:encode(): buffer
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

	if self.pagination ~= nil then
		local buf = self.pagination:encode()
		source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ParentalControlsPageResponse.decode(buf: buffer)
	local parentalControlsPageResponse = ParentalControlsPageResponse.new()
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
					parentalControlsPageResponse.page_entries,
					page_entry_content.UniversalPageEntry.decode(buf2)
				)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				parentalControlsPageResponse.hydration_data = hydration_content.HydrationContent.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.ParentalControlsPageResponse_TemplatesEntry.decode(buf2)

				local templateEntry = template_entry.TemplateEntry.new()

				parentalControlsPageResponse.templates[decoded.key or ""] = decoded.value or templateEntry
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.ParentalControlsPageResponse_LocalizedLiteralsEntry.decode(buf2)

				parentalControlsPageResponse.localized_literals[decoded.key or ""] = decoded.value or ""
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				parentalControlsPageResponse.pagination = v.ResponsePagination.decode(buf2)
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

	return parentalControlsPageResponse
end

function ParentalControlsPageResponse:jsonEncode()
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

	if self.pagination ~= nil then
		v2.pagination = self.pagination:jsonEncode()
	end

	return v2
end

function ParentalControlsPageResponse:jsonDecode()
	local parentalControlsPageResponse = ParentalControlsPageResponse.new()

	if self.page_entries ~= nil then
		local page_entries = {}
		for _, page_entry in self.page_entries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(page_entry)
			)
		end

		parentalControlsPageResponse.page_entries = page_entries
	end

	if self.pageEntries ~= nil then
		local page_entries = {}
		for _, pageEntry in self.pageEntries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(pageEntry)
			)
		end

		parentalControlsPageResponse.page_entries = page_entries
	end

	if self.hydration_data ~= nil then
		parentalControlsPageResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydration_data
		)
	end

	if self.hydrationData ~= nil then
		parentalControlsPageResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydrationData
		)
	end

	if self.templates ~= nil then
		local templates = {}
		for k, template in self.templates do
			templates[k] = template_entry.TemplateEntry.jsonDecode(template)
		end

		parentalControlsPageResponse.templates = templates
	end

	if self.localized_literals ~= nil then
		local localized_literals = {}
		for k, localized_literal in self.localized_literals do
			localized_literals[k] = localized_literal
		end

		parentalControlsPageResponse.localized_literals = localized_literals
	end

	if self.localizedLiterals ~= nil then
		local localized_literals = {}
		for k, localizedLiteral in self.localizedLiterals do
			localized_literals[k] = localizedLiteral
		end

		parentalControlsPageResponse.localized_literals = localized_literals
	end

	if self.pagination ~= nil then
		parentalControlsPageResponse.pagination = v.ResponsePagination.jsonDecode(self.pagination)
	end

	return parentalControlsPageResponse
end

ParentalControlsPageResponse.descriptor = {
	name = "ParentalControlsPageResponse",
	fullName = "roblox.apppageplatform.parentalcontrols.v1beta1.ParentalControlsPageResponse",
}

v.ParentalControlsPageResponse = ParentalControlsPageResponse

typeRegistry.default:register(v.ParentalControlsPageResponse)

local ParentalControlsPageResponse_TemplatesEntry = {}
ParentalControlsPageResponse_TemplatesEntry.__index = ParentalControlsPageResponse_TemplatesEntry

function ParentalControlsPageResponse_TemplatesEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, ParentalControlsPageResponse_TemplatesEntry)
end

function ParentalControlsPageResponse_TemplatesEntry:encode(): buffer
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

function ParentalControlsPageResponse_TemplatesEntry.decode(buf: buffer)
	local parentalControlsPageResponse_TemplatesEntry = ParentalControlsPageResponse_TemplatesEntry.new()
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
				parentalControlsPageResponse_TemplatesEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				parentalControlsPageResponse_TemplatesEntry.value = template_entry.TemplateEntry.decode(buf2)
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

	return parentalControlsPageResponse_TemplatesEntry
end

function ParentalControlsPageResponse_TemplatesEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function ParentalControlsPageResponse_TemplatesEntry:jsonDecode()
	local parentalControlsPageResponse_TemplatesEntry = ParentalControlsPageResponse_TemplatesEntry.new()

	if self.key ~= nil then
		parentalControlsPageResponse_TemplatesEntry.key = self.key
	end

	if self.value ~= nil then
		parentalControlsPageResponse_TemplatesEntry.value = template_entry.TemplateEntry.jsonDecode(self.value)
	end

	return parentalControlsPageResponse_TemplatesEntry
end

ParentalControlsPageResponse_TemplatesEntry.descriptor = {
	name = "ParentalControlsPageResponse_TemplatesEntry",
	fullName = "roblox.apppageplatform.parentalcontrols.v1beta1.TemplatesEntry",
}

v.ParentalControlsPageResponse_TemplatesEntry = ParentalControlsPageResponse_TemplatesEntry

typeRegistry.default:register(v.ParentalControlsPageResponse_TemplatesEntry)

local ParentalControlsPageResponse_LocalizedLiteralsEntry = {}
ParentalControlsPageResponse_LocalizedLiteralsEntry.__index = ParentalControlsPageResponse_LocalizedLiteralsEntry

function ParentalControlsPageResponse_LocalizedLiteralsEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, ParentalControlsPageResponse_LocalizedLiteralsEntry)
end

function ParentalControlsPageResponse_LocalizedLiteralsEntry:encode(): buffer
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

function ParentalControlsPageResponse_LocalizedLiteralsEntry.decode(buf: buffer)
	local parentalControlsPageResponse_LocalizedLiteralsEntry = ParentalControlsPageResponse_LocalizedLiteralsEntry.new()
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
				parentalControlsPageResponse_LocalizedLiteralsEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				parentalControlsPageResponse_LocalizedLiteralsEntry.value = buffer.tostring(buf2)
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

	return parentalControlsPageResponse_LocalizedLiteralsEntry
end

function ParentalControlsPageResponse_LocalizedLiteralsEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function ParentalControlsPageResponse_LocalizedLiteralsEntry:jsonDecode()
	local parentalControlsPageResponse_LocalizedLiteralsEntry = ParentalControlsPageResponse_LocalizedLiteralsEntry.new()

	if self.key ~= nil then
		parentalControlsPageResponse_LocalizedLiteralsEntry.key = self.key
	end

	if self.value ~= nil then
		parentalControlsPageResponse_LocalizedLiteralsEntry.value = self.value
	end

	return parentalControlsPageResponse_LocalizedLiteralsEntry
end

ParentalControlsPageResponse_LocalizedLiteralsEntry.descriptor = {
	name = "ParentalControlsPageResponse_LocalizedLiteralsEntry",
	fullName = "roblox.apppageplatform.parentalcontrols.v1beta1.LocalizedLiteralsEntry",
}

v.ParentalControlsPageResponse_LocalizedLiteralsEntry = ParentalControlsPageResponse_LocalizedLiteralsEntry

typeRegistry.default:register(v.ParentalControlsPageResponse_LocalizedLiteralsEntry)

local RequestPagination = {}
RequestPagination.__index = RequestPagination

function RequestPagination.new(p)
	return setmetatable({
		cursor = (p == nil or p.cursor == nil) and "" or p.cursor,
	}, RequestPagination)
end

function RequestPagination:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.cursor ~= nil and self.cursor ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.cursor)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function RequestPagination.decode(buf: buffer)
	local requestPagination = RequestPagination.new()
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
				requestPagination.cursor = buffer.tostring(buf2)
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

	return requestPagination
end

function RequestPagination:jsonEncode()
	local v2 = {}

	if self.cursor ~= nil and self.cursor ~= "" then
		v2.cursor = self.cursor
	end

	return v2
end

function RequestPagination:jsonDecode()
	local requestPagination = RequestPagination.new()

	if self.cursor ~= nil then
		requestPagination.cursor = self.cursor
	end

	return requestPagination
end

RequestPagination.descriptor = {
	name = "RequestPagination",
	fullName = "roblox.apppageplatform.parentalcontrols.v1beta1.RequestPagination",
}

v.RequestPagination = RequestPagination

typeRegistry.default:register(v.RequestPagination)

local ResponsePagination = {}
ResponsePagination.__index = ResponsePagination

function ResponsePagination.new(p)
	return setmetatable({
		next_cursor = (p == nil or p.next_cursor == nil) and "" or p.next_cursor,
	}, ResponsePagination)
end

function ResponsePagination:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.next_cursor ~= nil and self.next_cursor ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.next_cursor)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ResponsePagination.decode(buf: buffer)
	local responsePagination = ResponsePagination.new()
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
				responsePagination.next_cursor = buffer.tostring(buf2)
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

	return responsePagination
end

function ResponsePagination:jsonEncode()
	local v2 = {}

	if self.next_cursor ~= nil and self.next_cursor ~= "" then
		v2.nextCursor = self.next_cursor
	end

	return v2
end

function ResponsePagination:jsonDecode()
	local responsePagination = ResponsePagination.new()

	if self.next_cursor ~= nil then
		responsePagination.next_cursor = self.next_cursor
	end

	if self.nextCursor ~= nil then
		responsePagination.next_cursor = self.nextCursor
	end

	return responsePagination
end

ResponsePagination.descriptor = {
	name = "ResponsePagination",
	fullName = "roblox.apppageplatform.parentalcontrols.v1beta1.ResponsePagination",
}

v.ResponsePagination = ResponsePagination

typeRegistry.default:register(v.ResponsePagination)

return {
	ParentalControlsPageRequest = v.ParentalControlsPageRequest,
	ParentalControlsPageResponse = v.ParentalControlsPageResponse,
	RequestPagination = v.RequestPagination,
	ResponsePagination = v.ResponsePagination,
}