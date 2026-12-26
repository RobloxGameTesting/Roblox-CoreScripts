local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local client_capabilities = require(script.Parent.Parent.Parent.shared.v1beta1.client_capabilities)

local hydration_content = require(script.Parent.Parent.Parent.shared.v1beta1.hydration_content)

local page_entry_content = require(script.Parent.Parent.Parent.shared.v1beta1.page_entry_content)

local template_entry = require(script.Parent.Parent.Parent.shared.v1beta1.template_entry)

local GroupSidebarSectionPageRequest = {}
GroupSidebarSectionPageRequest.__index = GroupSidebarSectionPageRequest

function GroupSidebarSectionPageRequest.new(data)
	return setmetatable({
		group_id = (data == nil or data.group_id == nil) and "" or data.group_id,
		client_capabilities = if data == nil or data.client_capabilities == nil then nil else data.client_capabilities,
		cached_roblox_component_to_template_id = if data == nil or data.cached_roblox_component_to_template_id == nil
			then {}
			else data.cached_roblox_component_to_template_id,
	}, GroupSidebarSectionPageRequest)
end

function GroupSidebarSectionPageRequest:encode(): buffer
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

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function GroupSidebarSectionPageRequest.decode(buf: buffer)
	local groupSidebarSectionPageRequest = GroupSidebarSectionPageRequest.new()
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
				groupSidebarSectionPageRequest.group_id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				groupSidebarSectionPageRequest.client_capabilities = client_capabilities.ClientCapabilities.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.GroupSidebarSectionPageRequest_CachedRobloxComponentToTemplateIdEntry.decode(buf2)

				groupSidebarSectionPageRequest.cached_roblox_component_to_template_id[decoded.key or ""] = decoded.value
					or ""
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

	return groupSidebarSectionPageRequest
end

function GroupSidebarSectionPageRequest:jsonEncode()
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

	return v2
end

function GroupSidebarSectionPageRequest:jsonDecode()
	local groupSidebarSectionPageRequest = GroupSidebarSectionPageRequest.new()

	if self.group_id ~= nil then
		groupSidebarSectionPageRequest.group_id = self.group_id
	end

	if self.groupId ~= nil then
		groupSidebarSectionPageRequest.group_id = self.groupId
	end

	if self.client_capabilities ~= nil then
		groupSidebarSectionPageRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.client_capabilities
		)
	end

	if self.clientCapabilities ~= nil then
		groupSidebarSectionPageRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.clientCapabilities
		)
	end

	if self.cached_roblox_component_to_template_id ~= nil then
		local cached_roblox_component_to_template_id = {}
		for k, v2 in self.cached_roblox_component_to_template_id do
			cached_roblox_component_to_template_id[k] = v2
		end

		groupSidebarSectionPageRequest.cached_roblox_component_to_template_id = cached_roblox_component_to_template_id
	end

	if self.cachedRobloxComponentToTemplateId ~= nil then
		local cached_roblox_component_to_template_id = {}
		for k, v2 in self.cachedRobloxComponentToTemplateId do
			cached_roblox_component_to_template_id[k] = v2
		end

		groupSidebarSectionPageRequest.cached_roblox_component_to_template_id = cached_roblox_component_to_template_id
	end

	return groupSidebarSectionPageRequest
end

GroupSidebarSectionPageRequest.descriptor = {
	name = "GroupSidebarSectionPageRequest",
	fullName = "roblox.apppageplatform.groups.v1beta1.GroupSidebarSectionPageRequest",
}

v.GroupSidebarSectionPageRequest = GroupSidebarSectionPageRequest

typeRegistry.default:register(v.GroupSidebarSectionPageRequest)

local GroupSidebarSectionPageRequest_CachedRobloxComponentToTemplateIdEntry = {}
GroupSidebarSectionPageRequest_CachedRobloxComponentToTemplateIdEntry.__index = GroupSidebarSectionPageRequest_CachedRobloxComponentToTemplateIdEntry

function GroupSidebarSectionPageRequest_CachedRobloxComponentToTemplateIdEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, GroupSidebarSectionPageRequest_CachedRobloxComponentToTemplateIdEntry)
end

function GroupSidebarSectionPageRequest_CachedRobloxComponentToTemplateIdEntry:encode(): buffer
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

function GroupSidebarSectionPageRequest_CachedRobloxComponentToTemplateIdEntry.decode(buf: buffer)
	local groupSidebarSectionPageRequest_CachedRobloxComponentToTemplateIdEntry = GroupSidebarSectionPageRequest_CachedRobloxComponentToTemplateIdEntry.new()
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
				groupSidebarSectionPageRequest_CachedRobloxComponentToTemplateIdEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				groupSidebarSectionPageRequest_CachedRobloxComponentToTemplateIdEntry.value = buffer.tostring(buf2)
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

	return groupSidebarSectionPageRequest_CachedRobloxComponentToTemplateIdEntry
end

function GroupSidebarSectionPageRequest_CachedRobloxComponentToTemplateIdEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function GroupSidebarSectionPageRequest_CachedRobloxComponentToTemplateIdEntry:jsonDecode()
	local groupSidebarSectionPageRequest_CachedRobloxComponentToTemplateIdEntry = GroupSidebarSectionPageRequest_CachedRobloxComponentToTemplateIdEntry.new()

	if self.key ~= nil then
		groupSidebarSectionPageRequest_CachedRobloxComponentToTemplateIdEntry.key = self.key
	end

	if self.value ~= nil then
		groupSidebarSectionPageRequest_CachedRobloxComponentToTemplateIdEntry.value = self.value
	end

	return groupSidebarSectionPageRequest_CachedRobloxComponentToTemplateIdEntry
end

GroupSidebarSectionPageRequest_CachedRobloxComponentToTemplateIdEntry.descriptor = {
	name = "GroupSidebarSectionPageRequest_CachedRobloxComponentToTemplateIdEntry",
	fullName = "roblox.apppageplatform.groups.v1beta1.CachedRobloxComponentToTemplateIdEntry",
}

v.GroupSidebarSectionPageRequest_CachedRobloxComponentToTemplateIdEntry = GroupSidebarSectionPageRequest_CachedRobloxComponentToTemplateIdEntry

typeRegistry.default:register(v.GroupSidebarSectionPageRequest_CachedRobloxComponentToTemplateIdEntry)

local GroupSidebarSectionPageResponse = {}
GroupSidebarSectionPageResponse.__index = GroupSidebarSectionPageResponse

function GroupSidebarSectionPageResponse.new(data)
	return setmetatable({
		page_entries = if data == nil or data.page_entries == nil then {} else data.page_entries,
		hydration_data = if data == nil or data.hydration_data == nil then nil else data.hydration_data,
		templates = if data == nil or data.templates == nil then {} else data.templates,
		localized_literals = if data == nil or data.localized_literals == nil then {} else data.localized_literals,
	}, GroupSidebarSectionPageResponse)
end

function GroupSidebarSectionPageResponse:encode(): buffer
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

function GroupSidebarSectionPageResponse.decode(buf: buffer)
	local groupSidebarSectionPageResponse = GroupSidebarSectionPageResponse.new()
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
					groupSidebarSectionPageResponse.page_entries,
					page_entry_content.UniversalPageEntry.decode(buf2)
				)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				groupSidebarSectionPageResponse.hydration_data = hydration_content.HydrationContent.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.GroupSidebarSectionPageResponse_TemplatesEntry.decode(buf2)

				local templateEntry = template_entry.TemplateEntry.new()

				groupSidebarSectionPageResponse.templates[decoded.key or ""] = decoded.value or templateEntry
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.GroupSidebarSectionPageResponse_LocalizedLiteralsEntry.decode(buf2)

				groupSidebarSectionPageResponse.localized_literals[decoded.key or ""] = decoded.value or ""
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

	return groupSidebarSectionPageResponse
end

function GroupSidebarSectionPageResponse:jsonEncode()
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

function GroupSidebarSectionPageResponse:jsonDecode()
	local groupSidebarSectionPageResponse = GroupSidebarSectionPageResponse.new()

	if self.page_entries ~= nil then
		local page_entries = {}
		for _, page_entry in self.page_entries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(page_entry)
			)
		end

		groupSidebarSectionPageResponse.page_entries = page_entries
	end

	if self.pageEntries ~= nil then
		local page_entries = {}
		for _, pageEntry in self.pageEntries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(pageEntry)
			)
		end

		groupSidebarSectionPageResponse.page_entries = page_entries
	end

	if self.hydration_data ~= nil then
		groupSidebarSectionPageResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydration_data
		)
	end

	if self.hydrationData ~= nil then
		groupSidebarSectionPageResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydrationData
		)
	end

	if self.templates ~= nil then
		local templates = {}
		for k, template in self.templates do
			templates[k] = template_entry.TemplateEntry.jsonDecode(template)
		end

		groupSidebarSectionPageResponse.templates = templates
	end

	if self.localized_literals ~= nil then
		local localized_literals = {}
		for k, localized_literal in self.localized_literals do
			localized_literals[k] = localized_literal
		end

		groupSidebarSectionPageResponse.localized_literals = localized_literals
	end

	if self.localizedLiterals ~= nil then
		local localized_literals = {}
		for k, localizedLiteral in self.localizedLiterals do
			localized_literals[k] = localizedLiteral
		end

		groupSidebarSectionPageResponse.localized_literals = localized_literals
	end

	return groupSidebarSectionPageResponse
end

GroupSidebarSectionPageResponse.descriptor = {
	name = "GroupSidebarSectionPageResponse",
	fullName = "roblox.apppageplatform.groups.v1beta1.GroupSidebarSectionPageResponse",
}

v.GroupSidebarSectionPageResponse = GroupSidebarSectionPageResponse

typeRegistry.default:register(v.GroupSidebarSectionPageResponse)

local GroupSidebarSectionPageResponse_TemplatesEntry = {}
GroupSidebarSectionPageResponse_TemplatesEntry.__index = GroupSidebarSectionPageResponse_TemplatesEntry

function GroupSidebarSectionPageResponse_TemplatesEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, GroupSidebarSectionPageResponse_TemplatesEntry)
end

function GroupSidebarSectionPageResponse_TemplatesEntry:encode(): buffer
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

function GroupSidebarSectionPageResponse_TemplatesEntry.decode(buf: buffer)
	local groupSidebarSectionPageResponse_TemplatesEntry = GroupSidebarSectionPageResponse_TemplatesEntry.new()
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
				groupSidebarSectionPageResponse_TemplatesEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				groupSidebarSectionPageResponse_TemplatesEntry.value = template_entry.TemplateEntry.decode(buf2)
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

	return groupSidebarSectionPageResponse_TemplatesEntry
end

function GroupSidebarSectionPageResponse_TemplatesEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function GroupSidebarSectionPageResponse_TemplatesEntry:jsonDecode()
	local groupSidebarSectionPageResponse_TemplatesEntry = GroupSidebarSectionPageResponse_TemplatesEntry.new()

	if self.key ~= nil then
		groupSidebarSectionPageResponse_TemplatesEntry.key = self.key
	end

	if self.value ~= nil then
		groupSidebarSectionPageResponse_TemplatesEntry.value = template_entry.TemplateEntry.jsonDecode(self.value)
	end

	return groupSidebarSectionPageResponse_TemplatesEntry
end

GroupSidebarSectionPageResponse_TemplatesEntry.descriptor = {
	name = "GroupSidebarSectionPageResponse_TemplatesEntry",
	fullName = "roblox.apppageplatform.groups.v1beta1.TemplatesEntry",
}

v.GroupSidebarSectionPageResponse_TemplatesEntry = GroupSidebarSectionPageResponse_TemplatesEntry

typeRegistry.default:register(v.GroupSidebarSectionPageResponse_TemplatesEntry)

local GroupSidebarSectionPageResponse_LocalizedLiteralsEntry = {}
GroupSidebarSectionPageResponse_LocalizedLiteralsEntry.__index = GroupSidebarSectionPageResponse_LocalizedLiteralsEntry

function GroupSidebarSectionPageResponse_LocalizedLiteralsEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, GroupSidebarSectionPageResponse_LocalizedLiteralsEntry)
end

function GroupSidebarSectionPageResponse_LocalizedLiteralsEntry:encode(): buffer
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

function GroupSidebarSectionPageResponse_LocalizedLiteralsEntry.decode(buf: buffer)
	local groupSidebarSectionPageResponse_LocalizedLiteralsEntry = GroupSidebarSectionPageResponse_LocalizedLiteralsEntry.new()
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
				groupSidebarSectionPageResponse_LocalizedLiteralsEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				groupSidebarSectionPageResponse_LocalizedLiteralsEntry.value = buffer.tostring(buf2)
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

	return groupSidebarSectionPageResponse_LocalizedLiteralsEntry
end

function GroupSidebarSectionPageResponse_LocalizedLiteralsEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function GroupSidebarSectionPageResponse_LocalizedLiteralsEntry:jsonDecode()
	local groupSidebarSectionPageResponse_LocalizedLiteralsEntry = GroupSidebarSectionPageResponse_LocalizedLiteralsEntry.new()

	if self.key ~= nil then
		groupSidebarSectionPageResponse_LocalizedLiteralsEntry.key = self.key
	end

	if self.value ~= nil then
		groupSidebarSectionPageResponse_LocalizedLiteralsEntry.value = self.value
	end

	return groupSidebarSectionPageResponse_LocalizedLiteralsEntry
end

GroupSidebarSectionPageResponse_LocalizedLiteralsEntry.descriptor = {
	name = "GroupSidebarSectionPageResponse_LocalizedLiteralsEntry",
	fullName = "roblox.apppageplatform.groups.v1beta1.LocalizedLiteralsEntry",
}

v.GroupSidebarSectionPageResponse_LocalizedLiteralsEntry = GroupSidebarSectionPageResponse_LocalizedLiteralsEntry

typeRegistry.default:register(v.GroupSidebarSectionPageResponse_LocalizedLiteralsEntry)

return {
	GroupSidebarSectionPageRequest = v.GroupSidebarSectionPageRequest,
	GroupSidebarSectionPageResponse = v.GroupSidebarSectionPageResponse,
}