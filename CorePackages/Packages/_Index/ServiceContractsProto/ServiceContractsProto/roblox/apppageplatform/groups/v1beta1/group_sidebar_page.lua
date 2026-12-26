local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local client_capabilities = require(script.Parent.Parent.Parent.shared.v1beta1.client_capabilities)

local hydration_content = require(script.Parent.Parent.Parent.shared.v1beta1.hydration_content)

local page_entry_content = require(script.Parent.Parent.Parent.shared.v1beta1.page_entry_content)

local template_entry = require(script.Parent.Parent.Parent.shared.v1beta1.template_entry)

local GroupSidebarPageRequest = {}
GroupSidebarPageRequest.__index = GroupSidebarPageRequest

function GroupSidebarPageRequest.new(data)
	return setmetatable({
		group_id = (data == nil or data.group_id == nil) and "" or data.group_id,
		client_capabilities = if data == nil or data.client_capabilities == nil then nil else data.client_capabilities,
		cached_roblox_component_to_template_id = if data == nil or data.cached_roblox_component_to_template_id == nil
			then {}
			else data.cached_roblox_component_to_template_id,
		presentation = if data == nil or data.presentation == nil
			then assert(v.GroupSidebarPresentation.fromNumber(0), "Enum has no 0 default")
			else data.presentation,
	}, GroupSidebarPageRequest)
end

function GroupSidebarPageRequest:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.group_id ~= nil and self.group_id ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.group_id)
	end

	if self.client_capabilities ~= nil then
		local buf = self.client_capabilities:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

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
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if
		self.presentation ~= nil
		and (
			self.presentation ~= nil and self.presentation ~= 0
			or self.presentation ~= v.GroupSidebarPresentation.fromNumber(0)
		)
	then
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.varint)

		source, v2 = proto.writeVarInt(source, v2, v.GroupSidebarPresentation.toNumber(self.presentation))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function GroupSidebarPageRequest.decode(buf: buffer)
	local groupSidebarPageRequest = GroupSidebarPageRequest.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 4 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				groupSidebarPageRequest.presentation = v.GroupSidebarPresentation.fromNumber(varIntI32) or varIntI32
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				groupSidebarPageRequest.group_id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				groupSidebarPageRequest.client_capabilities = client_capabilities.ClientCapabilities.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.GroupSidebarPageRequest_CachedRobloxComponentToTemplateIdEntry.decode(buf2)

				groupSidebarPageRequest.cached_roblox_component_to_template_id[decoded.key or ""] = decoded.value or ""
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

	return groupSidebarPageRequest
end

function GroupSidebarPageRequest:jsonEncode()
	local v2 = {}

	if self.group_id ~= nil and self.group_id ~= "" then
		v2.groupId = self.group_id
	end

	if self.client_capabilities ~= nil then
		v2.clientCapabilities = self.client_capabilities:jsonEncode()
	end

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

	if
		self.presentation ~= nil
		and (
			self.presentation ~= nil and self.presentation ~= 0
			or self.presentation ~= v.GroupSidebarPresentation.fromNumber(0)
		)
	then
		if typeof(self.presentation) == "number" then
			v2.presentation = self.presentation
		else
			v2.presentation = v.GroupSidebarPresentation.toNumber(self.presentation)
		end
	end

	return v2
end

function GroupSidebarPageRequest:jsonDecode()
	local groupSidebarPageRequest = GroupSidebarPageRequest.new()

	if self.group_id ~= nil then
		groupSidebarPageRequest.group_id = self.group_id
	end

	if self.groupId ~= nil then
		groupSidebarPageRequest.group_id = self.groupId
	end

	if self.client_capabilities ~= nil then
		groupSidebarPageRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.client_capabilities
		)
	end

	if self.clientCapabilities ~= nil then
		groupSidebarPageRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.clientCapabilities
		)
	end

	if self.cached_roblox_component_to_template_id ~= nil then
		local cached_roblox_component_to_template_id = {}
		for k, v2 in self.cached_roblox_component_to_template_id do
			cached_roblox_component_to_template_id[k] = v2
		end

		groupSidebarPageRequest.cached_roblox_component_to_template_id = cached_roblox_component_to_template_id
	end

	if self.cachedRobloxComponentToTemplateId ~= nil then
		local cached_roblox_component_to_template_id = {}
		for k, v2 in self.cachedRobloxComponentToTemplateId do
			cached_roblox_component_to_template_id[k] = v2
		end

		groupSidebarPageRequest.cached_roblox_component_to_template_id = cached_roblox_component_to_template_id
	end

	if self.presentation ~= nil then
		if typeof(self.presentation) == "number" then
			groupSidebarPageRequest.presentation = v.GroupSidebarPresentation.fromNumber(self.presentation)
				or self.presentation
		else
			groupSidebarPageRequest.presentation = v.GroupSidebarPresentation.fromName(self.presentation)
				or self.presentation
		end
	end

	return groupSidebarPageRequest
end

GroupSidebarPageRequest.descriptor = {
	name = "GroupSidebarPageRequest",
	fullName = "roblox.apppageplatform.groups.v1beta1.GroupSidebarPageRequest",
}

v.GroupSidebarPageRequest = GroupSidebarPageRequest

typeRegistry.default:register(v.GroupSidebarPageRequest)

local GroupSidebarPageRequest_CachedRobloxComponentToTemplateIdEntry = {}
GroupSidebarPageRequest_CachedRobloxComponentToTemplateIdEntry.__index = GroupSidebarPageRequest_CachedRobloxComponentToTemplateIdEntry

function GroupSidebarPageRequest_CachedRobloxComponentToTemplateIdEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, GroupSidebarPageRequest_CachedRobloxComponentToTemplateIdEntry)
end

function GroupSidebarPageRequest_CachedRobloxComponentToTemplateIdEntry:encode(): buffer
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

function GroupSidebarPageRequest_CachedRobloxComponentToTemplateIdEntry.decode(buf: buffer)
	local groupSidebarPageRequest_CachedRobloxComponentToTemplateIdEntry = GroupSidebarPageRequest_CachedRobloxComponentToTemplateIdEntry.new()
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
				groupSidebarPageRequest_CachedRobloxComponentToTemplateIdEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				groupSidebarPageRequest_CachedRobloxComponentToTemplateIdEntry.value = buffer.tostring(buf2)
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

	return groupSidebarPageRequest_CachedRobloxComponentToTemplateIdEntry
end

function GroupSidebarPageRequest_CachedRobloxComponentToTemplateIdEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function GroupSidebarPageRequest_CachedRobloxComponentToTemplateIdEntry:jsonDecode()
	local groupSidebarPageRequest_CachedRobloxComponentToTemplateIdEntry = GroupSidebarPageRequest_CachedRobloxComponentToTemplateIdEntry.new()

	if self.key ~= nil then
		groupSidebarPageRequest_CachedRobloxComponentToTemplateIdEntry.key = self.key
	end

	if self.value ~= nil then
		groupSidebarPageRequest_CachedRobloxComponentToTemplateIdEntry.value = self.value
	end

	return groupSidebarPageRequest_CachedRobloxComponentToTemplateIdEntry
end

GroupSidebarPageRequest_CachedRobloxComponentToTemplateIdEntry.descriptor = {
	name = "GroupSidebarPageRequest_CachedRobloxComponentToTemplateIdEntry",
	fullName = "roblox.apppageplatform.groups.v1beta1.CachedRobloxComponentToTemplateIdEntry",
}

v.GroupSidebarPageRequest_CachedRobloxComponentToTemplateIdEntry = GroupSidebarPageRequest_CachedRobloxComponentToTemplateIdEntry

typeRegistry.default:register(v.GroupSidebarPageRequest_CachedRobloxComponentToTemplateIdEntry)

local GroupSidebarPageResponse = {}
GroupSidebarPageResponse.__index = GroupSidebarPageResponse

function GroupSidebarPageResponse.new(data)
	return setmetatable({
		page_entries = if data == nil or data.page_entries == nil then {} else data.page_entries,
		hydration_data = if data == nil or data.hydration_data == nil then nil else data.hydration_data,
		templates = if data == nil or data.templates == nil then {} else data.templates,
		localized_literals = if data == nil or data.localized_literals == nil then {} else data.localized_literals,
	}, GroupSidebarPageResponse)
end

function GroupSidebarPageResponse:encode(): buffer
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

function GroupSidebarPageResponse.decode(buf: buffer)
	local groupSidebarPageResponse = GroupSidebarPageResponse.new()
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
					groupSidebarPageResponse.page_entries,
					page_entry_content.UniversalPageEntry.decode(buf2)
				)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				groupSidebarPageResponse.hydration_data = hydration_content.HydrationContent.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.GroupSidebarPageResponse_TemplatesEntry.decode(buf2)

				local templateEntry = template_entry.TemplateEntry.new()

				groupSidebarPageResponse.templates[decoded.key or ""] = decoded.value or templateEntry
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.GroupSidebarPageResponse_LocalizedLiteralsEntry.decode(buf2)

				groupSidebarPageResponse.localized_literals[decoded.key or ""] = decoded.value or ""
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

	return groupSidebarPageResponse
end

function GroupSidebarPageResponse:jsonEncode()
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

function GroupSidebarPageResponse:jsonDecode()
	local groupSidebarPageResponse = GroupSidebarPageResponse.new()

	if self.page_entries ~= nil then
		local page_entries = {}
		for _, page_entry in self.page_entries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(page_entry)
			)
		end

		groupSidebarPageResponse.page_entries = page_entries
	end

	if self.pageEntries ~= nil then
		local page_entries = {}
		for _, pageEntry in self.pageEntries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(pageEntry)
			)
		end

		groupSidebarPageResponse.page_entries = page_entries
	end

	if self.hydration_data ~= nil then
		groupSidebarPageResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydration_data
		)
	end

	if self.hydrationData ~= nil then
		groupSidebarPageResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydrationData
		)
	end

	if self.templates ~= nil then
		local templates = {}
		for k, template in self.templates do
			templates[k] = template_entry.TemplateEntry.jsonDecode(template)
		end

		groupSidebarPageResponse.templates = templates
	end

	if self.localized_literals ~= nil then
		local localized_literals = {}
		for k, localized_literal in self.localized_literals do
			localized_literals[k] = localized_literal
		end

		groupSidebarPageResponse.localized_literals = localized_literals
	end

	if self.localizedLiterals ~= nil then
		local localized_literals = {}
		for k, localizedLiteral in self.localizedLiterals do
			localized_literals[k] = localizedLiteral
		end

		groupSidebarPageResponse.localized_literals = localized_literals
	end

	return groupSidebarPageResponse
end

GroupSidebarPageResponse.descriptor = {
	name = "GroupSidebarPageResponse",
	fullName = "roblox.apppageplatform.groups.v1beta1.GroupSidebarPageResponse",
}

v.GroupSidebarPageResponse = GroupSidebarPageResponse

typeRegistry.default:register(v.GroupSidebarPageResponse)

local GroupSidebarPageResponse_TemplatesEntry = {}
GroupSidebarPageResponse_TemplatesEntry.__index = GroupSidebarPageResponse_TemplatesEntry

function GroupSidebarPageResponse_TemplatesEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, GroupSidebarPageResponse_TemplatesEntry)
end

function GroupSidebarPageResponse_TemplatesEntry:encode(): buffer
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

function GroupSidebarPageResponse_TemplatesEntry.decode(buf: buffer)
	local groupSidebarPageResponse_TemplatesEntry = GroupSidebarPageResponse_TemplatesEntry.new()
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
				groupSidebarPageResponse_TemplatesEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				groupSidebarPageResponse_TemplatesEntry.value = template_entry.TemplateEntry.decode(buf2)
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

	return groupSidebarPageResponse_TemplatesEntry
end

function GroupSidebarPageResponse_TemplatesEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function GroupSidebarPageResponse_TemplatesEntry:jsonDecode()
	local groupSidebarPageResponse_TemplatesEntry = GroupSidebarPageResponse_TemplatesEntry.new()

	if self.key ~= nil then
		groupSidebarPageResponse_TemplatesEntry.key = self.key
	end

	if self.value ~= nil then
		groupSidebarPageResponse_TemplatesEntry.value = template_entry.TemplateEntry.jsonDecode(self.value)
	end

	return groupSidebarPageResponse_TemplatesEntry
end

GroupSidebarPageResponse_TemplatesEntry.descriptor = {
	name = "GroupSidebarPageResponse_TemplatesEntry",
	fullName = "roblox.apppageplatform.groups.v1beta1.TemplatesEntry",
}

v.GroupSidebarPageResponse_TemplatesEntry = GroupSidebarPageResponse_TemplatesEntry

typeRegistry.default:register(v.GroupSidebarPageResponse_TemplatesEntry)

local GroupSidebarPageResponse_LocalizedLiteralsEntry = {}
GroupSidebarPageResponse_LocalizedLiteralsEntry.__index = GroupSidebarPageResponse_LocalizedLiteralsEntry

function GroupSidebarPageResponse_LocalizedLiteralsEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, GroupSidebarPageResponse_LocalizedLiteralsEntry)
end

function GroupSidebarPageResponse_LocalizedLiteralsEntry:encode(): buffer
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

function GroupSidebarPageResponse_LocalizedLiteralsEntry.decode(buf: buffer)
	local groupSidebarPageResponse_LocalizedLiteralsEntry = GroupSidebarPageResponse_LocalizedLiteralsEntry.new()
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
				groupSidebarPageResponse_LocalizedLiteralsEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				groupSidebarPageResponse_LocalizedLiteralsEntry.value = buffer.tostring(buf2)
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

	return groupSidebarPageResponse_LocalizedLiteralsEntry
end

function GroupSidebarPageResponse_LocalizedLiteralsEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function GroupSidebarPageResponse_LocalizedLiteralsEntry:jsonDecode()
	local groupSidebarPageResponse_LocalizedLiteralsEntry = GroupSidebarPageResponse_LocalizedLiteralsEntry.new()

	if self.key ~= nil then
		groupSidebarPageResponse_LocalizedLiteralsEntry.key = self.key
	end

	if self.value ~= nil then
		groupSidebarPageResponse_LocalizedLiteralsEntry.value = self.value
	end

	return groupSidebarPageResponse_LocalizedLiteralsEntry
end

GroupSidebarPageResponse_LocalizedLiteralsEntry.descriptor = {
	name = "GroupSidebarPageResponse_LocalizedLiteralsEntry",
	fullName = "roblox.apppageplatform.groups.v1beta1.LocalizedLiteralsEntry",
}

v.GroupSidebarPageResponse_LocalizedLiteralsEntry = GroupSidebarPageResponse_LocalizedLiteralsEntry

typeRegistry.default:register(v.GroupSidebarPageResponse_LocalizedLiteralsEntry)

v.GroupSidebarPresentation = {
	fromNumber = function(value: number): string?
		if value == 0 then
			return "GROUP_SIDEBAR_PRESENTATION_INVALID"
		elseif value == 1 then
			return "GROUP_SIDEBAR_PRESENTATION_EXPANDED"
		elseif value == 2 then
			return "GROUP_SIDEBAR_PRESENTATION_COMPACT_TOUCH"
		end
		return nil
	end,

	toNumber = function(presentation)
		if presentation == "GROUP_SIDEBAR_PRESENTATION_INVALID" then
			return 0
		elseif presentation == "GROUP_SIDEBAR_PRESENTATION_EXPANDED" then
			return 1
		elseif presentation == "GROUP_SIDEBAR_PRESENTATION_COMPACT_TOUCH" then
			return 2
		end
		return presentation
	end,

	fromName = function(presentation: string): string?
		if presentation == "GROUP_SIDEBAR_PRESENTATION_INVALID" then
			return "GROUP_SIDEBAR_PRESENTATION_INVALID"
		elseif presentation == "GROUP_SIDEBAR_PRESENTATION_EXPANDED" then
			return "GROUP_SIDEBAR_PRESENTATION_EXPANDED"
		elseif presentation == "GROUP_SIDEBAR_PRESENTATION_COMPACT_TOUCH" then
			return "GROUP_SIDEBAR_PRESENTATION_COMPACT_TOUCH"
		end
		return nil
	end,
}

return {
	GroupSidebarPageRequest = v.GroupSidebarPageRequest,
	GroupSidebarPageResponse = v.GroupSidebarPageResponse,
	GroupSidebarPresentation = v.GroupSidebarPresentation,
}