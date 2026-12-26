local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local client_capabilities = require(script.Parent.Parent.Parent.shared.v1beta1.client_capabilities)

local hydration_content = require(script.Parent.Parent.Parent.shared.v1beta1.hydration_content)

local page_entry_content = require(script.Parent.Parent.Parent.shared.v1beta1.page_entry_content)

local template_entry = require(script.Parent.Parent.Parent.shared.v1beta1.template_entry)

local StreamPageRequest = {}
StreamPageRequest.__index = StreamPageRequest

function StreamPageRequest.new(data)
	return setmetatable({
		cursor = (data == nil or data.cursor == nil) and "" or data.cursor,
		max_rows = if data == nil or data.max_rows == nil then 0 else data.max_rows,
		notification_id = if data == nil or data.notification_id == nil then nil else data.notification_id,
		state = if data == nil or data.state == nil then nil else data.state,
		client_capabilities = if data == nil or data.client_capabilities == nil then nil else data.client_capabilities,
		cached_roblox_component_to_template_id = if data == nil or data.cached_roblox_component_to_template_id == nil
			then {}
			else data.cached_roblox_component_to_template_id,
		client_attributes = if data == nil or data.client_attributes == nil then {} else data.client_attributes,
	}, StreamPageRequest)
end

function StreamPageRequest:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.cursor ~= nil and self.cursor ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.cursor)
	end

	if self.max_rows ~= nil and self.max_rows ~= 0 then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.max_rows)
	end

	if self.notification_id ~= nil then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.notification_id)
	end

	if self.state ~= nil then
		source, v2 = proto.writeTag(source, v2, 6, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.state)
	end

	if self.client_capabilities ~= nil then
		local buf = self.client_capabilities:encode()
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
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
			source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.client_attributes ~= nil and next(self.client_attributes) ~= nil then
		for k, client_attribute in self.client_attributes do
			local buf = buffer.create(0)

			local v3, v4 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeString(v3, v4, k)
			v3, v4 = proto.writeTag(v3, v4, 2, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeString(v3, v4, client_attribute)
			source, v2 = proto.writeTag(source, v2, 7, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v3, v4)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function StreamPageRequest.decode(buf: buffer)
	local streamPageRequest = StreamPageRequest.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 2 then
				local max_rows
				max_rows, v2 = proto.readVarIntI32(buf, v2)
				streamPageRequest.max_rows = max_rows
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				streamPageRequest.cursor = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				streamPageRequest.notification_id = buffer.tostring(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				streamPageRequest.client_capabilities = client_capabilities.ClientCapabilities.decode(buf2)
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.StreamPageRequest_CachedRobloxComponentToTemplateIdEntry.decode(buf2)

				streamPageRequest.cached_roblox_component_to_template_id[decoded.key or ""] = decoded.value or ""
			elseif tag == 6 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				streamPageRequest.state = buffer.tostring(buf2)
			elseif tag == 7 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.StreamPageRequest_ClientAttributesEntry.decode(buf2)

				streamPageRequest.client_attributes[decoded.key or ""] = decoded.value or ""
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

	return streamPageRequest
end

function StreamPageRequest:jsonEncode()
	local v2 = {}

	if self.cursor ~= nil and self.cursor ~= "" then
		v2.cursor = self.cursor
	end

	if self.max_rows ~= nil and self.max_rows ~= 0 then
		v2.maxRows = self.max_rows
	end

	if self.notification_id ~= nil then
		v2.notificationId = self.notification_id
	end

	if self.state ~= nil then
		v2.state = self.state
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

	if self.client_attributes ~= nil and next(self.client_attributes) ~= nil then
		local clientAttributes = {}
		for k, client_attribute in self.client_attributes do
			clientAttributes[k] = client_attribute
		end
		v2.clientAttributes = clientAttributes
	end

	return v2
end

function StreamPageRequest:jsonDecode()
	local streamPageRequest = StreamPageRequest.new()

	if self.cursor ~= nil then
		streamPageRequest.cursor = self.cursor
	end

	if self.max_rows ~= nil then
		streamPageRequest.max_rows = self.max_rows
	end

	if self.maxRows ~= nil then
		streamPageRequest.max_rows = self.maxRows
	end

	if self.notification_id ~= nil then
		streamPageRequest.notification_id = self.notification_id
	end

	if self.notificationId ~= nil then
		streamPageRequest.notification_id = self.notificationId
	end

	if self.state ~= nil then
		streamPageRequest.state = self.state
	end

	if self.client_capabilities ~= nil then
		streamPageRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.client_capabilities
		)
	end

	if self.clientCapabilities ~= nil then
		streamPageRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.clientCapabilities
		)
	end

	if self.cached_roblox_component_to_template_id ~= nil then
		local cached_roblox_component_to_template_id = {}
		for k, v2 in self.cached_roblox_component_to_template_id do
			cached_roblox_component_to_template_id[k] = v2
		end

		streamPageRequest.cached_roblox_component_to_template_id = cached_roblox_component_to_template_id
	end

	if self.cachedRobloxComponentToTemplateId ~= nil then
		local cached_roblox_component_to_template_id = {}
		for k, v2 in self.cachedRobloxComponentToTemplateId do
			cached_roblox_component_to_template_id[k] = v2
		end

		streamPageRequest.cached_roblox_component_to_template_id = cached_roblox_component_to_template_id
	end

	if self.client_attributes ~= nil then
		local client_attributes = {}
		for k, client_attribute in self.client_attributes do
			client_attributes[k] = client_attribute
		end

		streamPageRequest.client_attributes = client_attributes
	end

	if self.clientAttributes ~= nil then
		local client_attributes = {}
		for k, clientAttribute in self.clientAttributes do
			client_attributes[k] = clientAttribute
		end

		streamPageRequest.client_attributes = client_attributes
	end

	return streamPageRequest
end

StreamPageRequest.descriptor = {
	name = "StreamPageRequest",
	fullName = "roblox.apppageplatform.notifications.v1beta1.StreamPageRequest",
}

v.StreamPageRequest = StreamPageRequest

typeRegistry.default:register(v.StreamPageRequest)

local StreamPageRequest_CachedRobloxComponentToTemplateIdEntry = {}
StreamPageRequest_CachedRobloxComponentToTemplateIdEntry.__index = StreamPageRequest_CachedRobloxComponentToTemplateIdEntry

function StreamPageRequest_CachedRobloxComponentToTemplateIdEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, StreamPageRequest_CachedRobloxComponentToTemplateIdEntry)
end

function StreamPageRequest_CachedRobloxComponentToTemplateIdEntry:encode(): buffer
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

function StreamPageRequest_CachedRobloxComponentToTemplateIdEntry.decode(buf: buffer)
	local streamPageRequest_CachedRobloxComponentToTemplateIdEntry = StreamPageRequest_CachedRobloxComponentToTemplateIdEntry.new()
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
				streamPageRequest_CachedRobloxComponentToTemplateIdEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				streamPageRequest_CachedRobloxComponentToTemplateIdEntry.value = buffer.tostring(buf2)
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

	return streamPageRequest_CachedRobloxComponentToTemplateIdEntry
end

function StreamPageRequest_CachedRobloxComponentToTemplateIdEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function StreamPageRequest_CachedRobloxComponentToTemplateIdEntry:jsonDecode()
	local streamPageRequest_CachedRobloxComponentToTemplateIdEntry = StreamPageRequest_CachedRobloxComponentToTemplateIdEntry.new()

	if self.key ~= nil then
		streamPageRequest_CachedRobloxComponentToTemplateIdEntry.key = self.key
	end

	if self.value ~= nil then
		streamPageRequest_CachedRobloxComponentToTemplateIdEntry.value = self.value
	end

	return streamPageRequest_CachedRobloxComponentToTemplateIdEntry
end

StreamPageRequest_CachedRobloxComponentToTemplateIdEntry.descriptor = {
	name = "StreamPageRequest_CachedRobloxComponentToTemplateIdEntry",
	fullName = "roblox.apppageplatform.notifications.v1beta1.CachedRobloxComponentToTemplateIdEntry",
}

v.StreamPageRequest_CachedRobloxComponentToTemplateIdEntry = StreamPageRequest_CachedRobloxComponentToTemplateIdEntry

typeRegistry.default:register(v.StreamPageRequest_CachedRobloxComponentToTemplateIdEntry)

local StreamPageRequest_ClientAttributesEntry = {}
StreamPageRequest_ClientAttributesEntry.__index = StreamPageRequest_ClientAttributesEntry

function StreamPageRequest_ClientAttributesEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, StreamPageRequest_ClientAttributesEntry)
end

function StreamPageRequest_ClientAttributesEntry:encode(): buffer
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

function StreamPageRequest_ClientAttributesEntry.decode(buf: buffer)
	local streamPageRequest_ClientAttributesEntry = StreamPageRequest_ClientAttributesEntry.new()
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
				streamPageRequest_ClientAttributesEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				streamPageRequest_ClientAttributesEntry.value = buffer.tostring(buf2)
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

	return streamPageRequest_ClientAttributesEntry
end

function StreamPageRequest_ClientAttributesEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function StreamPageRequest_ClientAttributesEntry:jsonDecode()
	local streamPageRequest_ClientAttributesEntry = StreamPageRequest_ClientAttributesEntry.new()

	if self.key ~= nil then
		streamPageRequest_ClientAttributesEntry.key = self.key
	end

	if self.value ~= nil then
		streamPageRequest_ClientAttributesEntry.value = self.value
	end

	return streamPageRequest_ClientAttributesEntry
end

StreamPageRequest_ClientAttributesEntry.descriptor = {
	name = "StreamPageRequest_ClientAttributesEntry",
	fullName = "roblox.apppageplatform.notifications.v1beta1.ClientAttributesEntry",
}

v.StreamPageRequest_ClientAttributesEntry = StreamPageRequest_ClientAttributesEntry

typeRegistry.default:register(v.StreamPageRequest_ClientAttributesEntry)

local StreamPageResponse = {}
StreamPageResponse.__index = StreamPageResponse

function StreamPageResponse.new(data)
	return setmetatable({
		page_entries = if data == nil or data.page_entries == nil then {} else data.page_entries,
		hydration_data = if data == nil or data.hydration_data == nil then nil else data.hydration_data,
		templates = if data == nil or data.templates == nil then {} else data.templates,
		localized_literals = if data == nil or data.localized_literals == nil then {} else data.localized_literals,
		next_cursor = (data == nil or data.next_cursor == nil) and "" or data.next_cursor,
	}, StreamPageResponse)
end

function StreamPageResponse:encode(): buffer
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

	if self.next_cursor ~= nil and self.next_cursor ~= "" then
		source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.next_cursor)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function StreamPageResponse.decode(buf: buffer)
	local streamPageResponse = StreamPageResponse.new()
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
					streamPageResponse.page_entries,
					page_entry_content.UniversalPageEntry.decode(buf2)
				)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				streamPageResponse.hydration_data = hydration_content.HydrationContent.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.StreamPageResponse_TemplatesEntry.decode(buf2)

				local templateEntry = template_entry.TemplateEntry.new()

				streamPageResponse.templates[decoded.key or ""] = decoded.value or templateEntry
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.StreamPageResponse_LocalizedLiteralsEntry.decode(buf2)

				streamPageResponse.localized_literals[decoded.key or ""] = decoded.value or ""
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				streamPageResponse.next_cursor = buffer.tostring(buf2)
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

	return streamPageResponse
end

function StreamPageResponse:jsonEncode()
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

	if self.next_cursor ~= nil and self.next_cursor ~= "" then
		v2.nextCursor = self.next_cursor
	end

	return v2
end

function StreamPageResponse:jsonDecode()
	local streamPageResponse = StreamPageResponse.new()

	if self.page_entries ~= nil then
		local page_entries = {}
		for _, page_entry in self.page_entries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(page_entry)
			)
		end

		streamPageResponse.page_entries = page_entries
	end

	if self.pageEntries ~= nil then
		local page_entries = {}
		for _, pageEntry in self.pageEntries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(pageEntry)
			)
		end

		streamPageResponse.page_entries = page_entries
	end

	if self.hydration_data ~= nil then
		streamPageResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydration_data
		)
	end

	if self.hydrationData ~= nil then
		streamPageResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydrationData
		)
	end

	if self.templates ~= nil then
		local templates = {}
		for k, template in self.templates do
			templates[k] = template_entry.TemplateEntry.jsonDecode(template)
		end

		streamPageResponse.templates = templates
	end

	if self.localized_literals ~= nil then
		local localized_literals = {}
		for k, localized_literal in self.localized_literals do
			localized_literals[k] = localized_literal
		end

		streamPageResponse.localized_literals = localized_literals
	end

	if self.localizedLiterals ~= nil then
		local localized_literals = {}
		for k, localizedLiteral in self.localizedLiterals do
			localized_literals[k] = localizedLiteral
		end

		streamPageResponse.localized_literals = localized_literals
	end

	if self.next_cursor ~= nil then
		streamPageResponse.next_cursor = self.next_cursor
	end

	if self.nextCursor ~= nil then
		streamPageResponse.next_cursor = self.nextCursor
	end

	return streamPageResponse
end

StreamPageResponse.descriptor = {
	name = "StreamPageResponse",
	fullName = "roblox.apppageplatform.notifications.v1beta1.StreamPageResponse",
}

v.StreamPageResponse = StreamPageResponse

typeRegistry.default:register(v.StreamPageResponse)

local StreamPageResponse_TemplatesEntry = {}
StreamPageResponse_TemplatesEntry.__index = StreamPageResponse_TemplatesEntry

function StreamPageResponse_TemplatesEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, StreamPageResponse_TemplatesEntry)
end

function StreamPageResponse_TemplatesEntry:encode(): buffer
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

function StreamPageResponse_TemplatesEntry.decode(buf: buffer)
	local streamPageResponse_TemplatesEntry = StreamPageResponse_TemplatesEntry.new()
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
				streamPageResponse_TemplatesEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				streamPageResponse_TemplatesEntry.value = template_entry.TemplateEntry.decode(buf2)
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

	return streamPageResponse_TemplatesEntry
end

function StreamPageResponse_TemplatesEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function StreamPageResponse_TemplatesEntry:jsonDecode()
	local streamPageResponse_TemplatesEntry = StreamPageResponse_TemplatesEntry.new()

	if self.key ~= nil then
		streamPageResponse_TemplatesEntry.key = self.key
	end

	if self.value ~= nil then
		streamPageResponse_TemplatesEntry.value = template_entry.TemplateEntry.jsonDecode(self.value)
	end

	return streamPageResponse_TemplatesEntry
end

StreamPageResponse_TemplatesEntry.descriptor = {
	name = "StreamPageResponse_TemplatesEntry",
	fullName = "roblox.apppageplatform.notifications.v1beta1.TemplatesEntry",
}

v.StreamPageResponse_TemplatesEntry = StreamPageResponse_TemplatesEntry

typeRegistry.default:register(v.StreamPageResponse_TemplatesEntry)

local StreamPageResponse_LocalizedLiteralsEntry = {}
StreamPageResponse_LocalizedLiteralsEntry.__index = StreamPageResponse_LocalizedLiteralsEntry

function StreamPageResponse_LocalizedLiteralsEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, StreamPageResponse_LocalizedLiteralsEntry)
end

function StreamPageResponse_LocalizedLiteralsEntry:encode(): buffer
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

function StreamPageResponse_LocalizedLiteralsEntry.decode(buf: buffer)
	local streamPageResponse_LocalizedLiteralsEntry = StreamPageResponse_LocalizedLiteralsEntry.new()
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
				streamPageResponse_LocalizedLiteralsEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				streamPageResponse_LocalizedLiteralsEntry.value = buffer.tostring(buf2)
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

	return streamPageResponse_LocalizedLiteralsEntry
end

function StreamPageResponse_LocalizedLiteralsEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function StreamPageResponse_LocalizedLiteralsEntry:jsonDecode()
	local streamPageResponse_LocalizedLiteralsEntry = StreamPageResponse_LocalizedLiteralsEntry.new()

	if self.key ~= nil then
		streamPageResponse_LocalizedLiteralsEntry.key = self.key
	end

	if self.value ~= nil then
		streamPageResponse_LocalizedLiteralsEntry.value = self.value
	end

	return streamPageResponse_LocalizedLiteralsEntry
end

StreamPageResponse_LocalizedLiteralsEntry.descriptor = {
	name = "StreamPageResponse_LocalizedLiteralsEntry",
	fullName = "roblox.apppageplatform.notifications.v1beta1.LocalizedLiteralsEntry",
}

v.StreamPageResponse_LocalizedLiteralsEntry = StreamPageResponse_LocalizedLiteralsEntry

typeRegistry.default:register(v.StreamPageResponse_LocalizedLiteralsEntry)

return {
	StreamPageRequest = v.StreamPageRequest,
	StreamPageResponse = v.StreamPageResponse,
}