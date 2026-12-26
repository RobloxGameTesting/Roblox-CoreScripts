local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local client_capabilities = require(script.Parent.Parent.Parent.shared.v1beta1.client_capabilities)

local hydration_content = require(script.Parent.Parent.Parent.shared.v1beta1.hydration_content)

local page_entry_content = require(script.Parent.Parent.Parent.shared.v1beta1.page_entry_content)

local template_entry = require(script.Parent.Parent.Parent.shared.v1beta1.template_entry)

local GroupOverviewPageRequest = {}
GroupOverviewPageRequest.__index = GroupOverviewPageRequest

function GroupOverviewPageRequest.new(data)
	return setmetatable({
		group_id = (data == nil or data.group_id == nil) and "" or data.group_id,
		client_capabilities = if data == nil or data.client_capabilities == nil then nil else data.client_capabilities,
		cached_roblox_component_to_template_id = if data == nil or data.cached_roblox_component_to_template_id == nil
			then {}
			else data.cached_roblox_component_to_template_id,
		experiences_page_token = (data == nil or data.experiences_page_token == nil) and ""
			or data.experiences_page_token,
	}, GroupOverviewPageRequest)
end

function GroupOverviewPageRequest:encode(): buffer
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

	if self.experiences_page_token ~= nil and self.experiences_page_token ~= "" then
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.experiences_page_token)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function GroupOverviewPageRequest.decode(buf: buffer)
	local groupOverviewPageRequest = GroupOverviewPageRequest.new()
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
				groupOverviewPageRequest.group_id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				groupOverviewPageRequest.client_capabilities = client_capabilities.ClientCapabilities.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.GroupOverviewPageRequest_CachedRobloxComponentToTemplateIdEntry.decode(buf2)

				groupOverviewPageRequest.cached_roblox_component_to_template_id[decoded.key or ""] = decoded.value or ""
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				groupOverviewPageRequest.experiences_page_token = buffer.tostring(buf2)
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

	return groupOverviewPageRequest
end

function GroupOverviewPageRequest:jsonEncode()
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

	if self.experiences_page_token ~= nil and self.experiences_page_token ~= "" then
		v2.experiencesPageToken = self.experiences_page_token
	end

	return v2
end

function GroupOverviewPageRequest:jsonDecode()
	local groupOverviewPageRequest = GroupOverviewPageRequest.new()

	if self.group_id ~= nil then
		groupOverviewPageRequest.group_id = self.group_id
	end

	if self.groupId ~= nil then
		groupOverviewPageRequest.group_id = self.groupId
	end

	if self.client_capabilities ~= nil then
		groupOverviewPageRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.client_capabilities
		)
	end

	if self.clientCapabilities ~= nil then
		groupOverviewPageRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.clientCapabilities
		)
	end

	if self.cached_roblox_component_to_template_id ~= nil then
		local cached_roblox_component_to_template_id = {}
		for k, v2 in self.cached_roblox_component_to_template_id do
			cached_roblox_component_to_template_id[k] = v2
		end

		groupOverviewPageRequest.cached_roblox_component_to_template_id = cached_roblox_component_to_template_id
	end

	if self.cachedRobloxComponentToTemplateId ~= nil then
		local cached_roblox_component_to_template_id = {}
		for k, v2 in self.cachedRobloxComponentToTemplateId do
			cached_roblox_component_to_template_id[k] = v2
		end

		groupOverviewPageRequest.cached_roblox_component_to_template_id = cached_roblox_component_to_template_id
	end

	if self.experiences_page_token ~= nil then
		groupOverviewPageRequest.experiences_page_token = self.experiences_page_token
	end

	if self.experiencesPageToken ~= nil then
		groupOverviewPageRequest.experiences_page_token = self.experiencesPageToken
	end

	return groupOverviewPageRequest
end

GroupOverviewPageRequest.descriptor = {
	name = "GroupOverviewPageRequest",
	fullName = "roblox.apppageplatform.groups.v1beta1.GroupOverviewPageRequest",
}

v.GroupOverviewPageRequest = GroupOverviewPageRequest

typeRegistry.default:register(v.GroupOverviewPageRequest)

local GroupOverviewPageRequest_CachedRobloxComponentToTemplateIdEntry = {}
GroupOverviewPageRequest_CachedRobloxComponentToTemplateIdEntry.__index = GroupOverviewPageRequest_CachedRobloxComponentToTemplateIdEntry

function GroupOverviewPageRequest_CachedRobloxComponentToTemplateIdEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, GroupOverviewPageRequest_CachedRobloxComponentToTemplateIdEntry)
end

function GroupOverviewPageRequest_CachedRobloxComponentToTemplateIdEntry:encode(): buffer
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

function GroupOverviewPageRequest_CachedRobloxComponentToTemplateIdEntry.decode(buf: buffer)
	local groupOverviewPageRequest_CachedRobloxComponentToTemplateIdEntry = GroupOverviewPageRequest_CachedRobloxComponentToTemplateIdEntry.new()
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
				groupOverviewPageRequest_CachedRobloxComponentToTemplateIdEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				groupOverviewPageRequest_CachedRobloxComponentToTemplateIdEntry.value = buffer.tostring(buf2)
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

	return groupOverviewPageRequest_CachedRobloxComponentToTemplateIdEntry
end

function GroupOverviewPageRequest_CachedRobloxComponentToTemplateIdEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function GroupOverviewPageRequest_CachedRobloxComponentToTemplateIdEntry:jsonDecode()
	local groupOverviewPageRequest_CachedRobloxComponentToTemplateIdEntry = GroupOverviewPageRequest_CachedRobloxComponentToTemplateIdEntry.new()

	if self.key ~= nil then
		groupOverviewPageRequest_CachedRobloxComponentToTemplateIdEntry.key = self.key
	end

	if self.value ~= nil then
		groupOverviewPageRequest_CachedRobloxComponentToTemplateIdEntry.value = self.value
	end

	return groupOverviewPageRequest_CachedRobloxComponentToTemplateIdEntry
end

GroupOverviewPageRequest_CachedRobloxComponentToTemplateIdEntry.descriptor = {
	name = "GroupOverviewPageRequest_CachedRobloxComponentToTemplateIdEntry",
	fullName = "roblox.apppageplatform.groups.v1beta1.CachedRobloxComponentToTemplateIdEntry",
}

v.GroupOverviewPageRequest_CachedRobloxComponentToTemplateIdEntry = GroupOverviewPageRequest_CachedRobloxComponentToTemplateIdEntry

typeRegistry.default:register(v.GroupOverviewPageRequest_CachedRobloxComponentToTemplateIdEntry)

local GroupOverviewPageResponse = {}
GroupOverviewPageResponse.__index = GroupOverviewPageResponse

function GroupOverviewPageResponse.new(data)
	return setmetatable({
		page_entries = if data == nil or data.page_entries == nil then {} else data.page_entries,
		hydration_data = if data == nil or data.hydration_data == nil then nil else data.hydration_data,
		templates = if data == nil or data.templates == nil then {} else data.templates,
		localized_literals = if data == nil or data.localized_literals == nil then {} else data.localized_literals,
	}, GroupOverviewPageResponse)
end

function GroupOverviewPageResponse:encode(): buffer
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

function GroupOverviewPageResponse.decode(buf: buffer)
	local groupOverviewPageResponse = GroupOverviewPageResponse.new()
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
					groupOverviewPageResponse.page_entries,
					page_entry_content.UniversalPageEntry.decode(buf2)
				)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				groupOverviewPageResponse.hydration_data = hydration_content.HydrationContent.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.GroupOverviewPageResponse_TemplatesEntry.decode(buf2)

				local templateEntry = template_entry.TemplateEntry.new()

				groupOverviewPageResponse.templates[decoded.key or ""] = decoded.value or templateEntry
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.GroupOverviewPageResponse_LocalizedLiteralsEntry.decode(buf2)

				groupOverviewPageResponse.localized_literals[decoded.key or ""] = decoded.value or ""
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

	return groupOverviewPageResponse
end

function GroupOverviewPageResponse:jsonEncode()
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

function GroupOverviewPageResponse:jsonDecode()
	local groupOverviewPageResponse = GroupOverviewPageResponse.new()

	if self.page_entries ~= nil then
		local page_entries = {}
		for _, page_entry in self.page_entries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(page_entry)
			)
		end

		groupOverviewPageResponse.page_entries = page_entries
	end

	if self.pageEntries ~= nil then
		local page_entries = {}
		for _, pageEntry in self.pageEntries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(pageEntry)
			)
		end

		groupOverviewPageResponse.page_entries = page_entries
	end

	if self.hydration_data ~= nil then
		groupOverviewPageResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydration_data
		)
	end

	if self.hydrationData ~= nil then
		groupOverviewPageResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydrationData
		)
	end

	if self.templates ~= nil then
		local templates = {}
		for k, template in self.templates do
			templates[k] = template_entry.TemplateEntry.jsonDecode(template)
		end

		groupOverviewPageResponse.templates = templates
	end

	if self.localized_literals ~= nil then
		local localized_literals = {}
		for k, localized_literal in self.localized_literals do
			localized_literals[k] = localized_literal
		end

		groupOverviewPageResponse.localized_literals = localized_literals
	end

	if self.localizedLiterals ~= nil then
		local localized_literals = {}
		for k, localizedLiteral in self.localizedLiterals do
			localized_literals[k] = localizedLiteral
		end

		groupOverviewPageResponse.localized_literals = localized_literals
	end

	return groupOverviewPageResponse
end

GroupOverviewPageResponse.descriptor = {
	name = "GroupOverviewPageResponse",
	fullName = "roblox.apppageplatform.groups.v1beta1.GroupOverviewPageResponse",
}

v.GroupOverviewPageResponse = GroupOverviewPageResponse

typeRegistry.default:register(v.GroupOverviewPageResponse)

local GroupOverviewPageResponse_TemplatesEntry = {}
GroupOverviewPageResponse_TemplatesEntry.__index = GroupOverviewPageResponse_TemplatesEntry

function GroupOverviewPageResponse_TemplatesEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, GroupOverviewPageResponse_TemplatesEntry)
end

function GroupOverviewPageResponse_TemplatesEntry:encode(): buffer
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

function GroupOverviewPageResponse_TemplatesEntry.decode(buf: buffer)
	local groupOverviewPageResponse_TemplatesEntry = GroupOverviewPageResponse_TemplatesEntry.new()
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
				groupOverviewPageResponse_TemplatesEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				groupOverviewPageResponse_TemplatesEntry.value = template_entry.TemplateEntry.decode(buf2)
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

	return groupOverviewPageResponse_TemplatesEntry
end

function GroupOverviewPageResponse_TemplatesEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function GroupOverviewPageResponse_TemplatesEntry:jsonDecode()
	local groupOverviewPageResponse_TemplatesEntry = GroupOverviewPageResponse_TemplatesEntry.new()

	if self.key ~= nil then
		groupOverviewPageResponse_TemplatesEntry.key = self.key
	end

	if self.value ~= nil then
		groupOverviewPageResponse_TemplatesEntry.value = template_entry.TemplateEntry.jsonDecode(self.value)
	end

	return groupOverviewPageResponse_TemplatesEntry
end

GroupOverviewPageResponse_TemplatesEntry.descriptor = {
	name = "GroupOverviewPageResponse_TemplatesEntry",
	fullName = "roblox.apppageplatform.groups.v1beta1.TemplatesEntry",
}

v.GroupOverviewPageResponse_TemplatesEntry = GroupOverviewPageResponse_TemplatesEntry

typeRegistry.default:register(v.GroupOverviewPageResponse_TemplatesEntry)

local GroupOverviewPageResponse_LocalizedLiteralsEntry = {}
GroupOverviewPageResponse_LocalizedLiteralsEntry.__index = GroupOverviewPageResponse_LocalizedLiteralsEntry

function GroupOverviewPageResponse_LocalizedLiteralsEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, GroupOverviewPageResponse_LocalizedLiteralsEntry)
end

function GroupOverviewPageResponse_LocalizedLiteralsEntry:encode(): buffer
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

function GroupOverviewPageResponse_LocalizedLiteralsEntry.decode(buf: buffer)
	local groupOverviewPageResponse_LocalizedLiteralsEntry = GroupOverviewPageResponse_LocalizedLiteralsEntry.new()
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
				groupOverviewPageResponse_LocalizedLiteralsEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				groupOverviewPageResponse_LocalizedLiteralsEntry.value = buffer.tostring(buf2)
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

	return groupOverviewPageResponse_LocalizedLiteralsEntry
end

function GroupOverviewPageResponse_LocalizedLiteralsEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function GroupOverviewPageResponse_LocalizedLiteralsEntry:jsonDecode()
	local groupOverviewPageResponse_LocalizedLiteralsEntry = GroupOverviewPageResponse_LocalizedLiteralsEntry.new()

	if self.key ~= nil then
		groupOverviewPageResponse_LocalizedLiteralsEntry.key = self.key
	end

	if self.value ~= nil then
		groupOverviewPageResponse_LocalizedLiteralsEntry.value = self.value
	end

	return groupOverviewPageResponse_LocalizedLiteralsEntry
end

GroupOverviewPageResponse_LocalizedLiteralsEntry.descriptor = {
	name = "GroupOverviewPageResponse_LocalizedLiteralsEntry",
	fullName = "roblox.apppageplatform.groups.v1beta1.LocalizedLiteralsEntry",
}

v.GroupOverviewPageResponse_LocalizedLiteralsEntry = GroupOverviewPageResponse_LocalizedLiteralsEntry

typeRegistry.default:register(v.GroupOverviewPageResponse_LocalizedLiteralsEntry)

return {
	GroupOverviewPageRequest = v.GroupOverviewPageRequest,
	GroupOverviewPageResponse = v.GroupOverviewPageResponse,
}