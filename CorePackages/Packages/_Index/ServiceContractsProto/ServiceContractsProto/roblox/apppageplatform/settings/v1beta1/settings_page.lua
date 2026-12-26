local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local struct = require(script.Parent.Parent.Parent.Parent.Parent.google.protobuf.struct)

local client_capabilities = require(script.Parent.Parent.Parent.shared.v1beta1.client_capabilities)

local config_driven_form_data = require(script.Parent.Parent.Parent.shared.v1beta1.config_driven_form_data)

local hydration_content = require(script.Parent.Parent.Parent.shared.v1beta1.hydration_content)

local page_entry_content = require(script.Parent.Parent.Parent.shared.v1beta1.page_entry_content)

local template_entry = require(script.Parent.Parent.Parent.shared.v1beta1.template_entry)

local SettingsPageRequest = {}
SettingsPageRequest.__index = SettingsPageRequest

function SettingsPageRequest.new(data)
	return setmetatable({
		session_id = (data == nil or data.session_id == nil) and "" or data.session_id,
		cached_roblox_component_to_template_id = if data == nil or data.cached_roblox_component_to_template_id == nil
			then {}
			else data.cached_roblox_component_to_template_id,
		client_capabilities = if data == nil or data.client_capabilities == nil then nil else data.client_capabilities,
	}, SettingsPageRequest)
end

function SettingsPageRequest:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.session_id ~= nil and self.session_id ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.session_id)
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
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.client_capabilities ~= nil then
		local buf = self.client_capabilities:encode()
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function SettingsPageRequest.decode(buf: buffer)
	local settingsPageRequest = SettingsPageRequest.new()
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
				settingsPageRequest.session_id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.SettingsPageRequest_CachedRobloxComponentToTemplateIdEntry.decode(buf2)

				settingsPageRequest.cached_roblox_component_to_template_id[decoded.key or ""] = decoded.value or ""
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				settingsPageRequest.client_capabilities = client_capabilities.ClientCapabilities.decode(buf2)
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

	return settingsPageRequest
end

function SettingsPageRequest:jsonEncode()
	local v2 = {}

	if self.session_id ~= nil and self.session_id ~= "" then
		v2.sessionId = self.session_id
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

	if self.client_capabilities ~= nil then
		v2.clientCapabilities = self.client_capabilities:jsonEncode()
	end

	return v2
end

function SettingsPageRequest:jsonDecode()
	local settingsPageRequest = SettingsPageRequest.new()

	if self.session_id ~= nil then
		settingsPageRequest.session_id = self.session_id
	end

	if self.sessionId ~= nil then
		settingsPageRequest.session_id = self.sessionId
	end

	if self.cached_roblox_component_to_template_id ~= nil then
		local cached_roblox_component_to_template_id = {}
		for k, v2 in self.cached_roblox_component_to_template_id do
			cached_roblox_component_to_template_id[k] = v2
		end

		settingsPageRequest.cached_roblox_component_to_template_id = cached_roblox_component_to_template_id
	end

	if self.cachedRobloxComponentToTemplateId ~= nil then
		local cached_roblox_component_to_template_id = {}
		for k, v2 in self.cachedRobloxComponentToTemplateId do
			cached_roblox_component_to_template_id[k] = v2
		end

		settingsPageRequest.cached_roblox_component_to_template_id = cached_roblox_component_to_template_id
	end

	if self.client_capabilities ~= nil then
		settingsPageRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.client_capabilities
		)
	end

	if self.clientCapabilities ~= nil then
		settingsPageRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.clientCapabilities
		)
	end

	return settingsPageRequest
end

SettingsPageRequest.descriptor = {
	name = "SettingsPageRequest",
	fullName = "roblox.apppageplatform.settings.v1beta1.SettingsPageRequest",
}

v.SettingsPageRequest = SettingsPageRequest

typeRegistry.default:register(v.SettingsPageRequest)

local SettingsPageRequest_CachedRobloxComponentToTemplateIdEntry = {}
SettingsPageRequest_CachedRobloxComponentToTemplateIdEntry.__index = SettingsPageRequest_CachedRobloxComponentToTemplateIdEntry

function SettingsPageRequest_CachedRobloxComponentToTemplateIdEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, SettingsPageRequest_CachedRobloxComponentToTemplateIdEntry)
end

function SettingsPageRequest_CachedRobloxComponentToTemplateIdEntry:encode(): buffer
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

function SettingsPageRequest_CachedRobloxComponentToTemplateIdEntry.decode(buf: buffer)
	local settingsPageRequest_CachedRobloxComponentToTemplateIdEntry = SettingsPageRequest_CachedRobloxComponentToTemplateIdEntry.new()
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
				settingsPageRequest_CachedRobloxComponentToTemplateIdEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				settingsPageRequest_CachedRobloxComponentToTemplateIdEntry.value = buffer.tostring(buf2)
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

	return settingsPageRequest_CachedRobloxComponentToTemplateIdEntry
end

function SettingsPageRequest_CachedRobloxComponentToTemplateIdEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function SettingsPageRequest_CachedRobloxComponentToTemplateIdEntry:jsonDecode()
	local settingsPageRequest_CachedRobloxComponentToTemplateIdEntry = SettingsPageRequest_CachedRobloxComponentToTemplateIdEntry.new()

	if self.key ~= nil then
		settingsPageRequest_CachedRobloxComponentToTemplateIdEntry.key = self.key
	end

	if self.value ~= nil then
		settingsPageRequest_CachedRobloxComponentToTemplateIdEntry.value = self.value
	end

	return settingsPageRequest_CachedRobloxComponentToTemplateIdEntry
end

SettingsPageRequest_CachedRobloxComponentToTemplateIdEntry.descriptor = {
	name = "SettingsPageRequest_CachedRobloxComponentToTemplateIdEntry",
	fullName = "roblox.apppageplatform.settings.v1beta1.CachedRobloxComponentToTemplateIdEntry",
}

v.SettingsPageRequest_CachedRobloxComponentToTemplateIdEntry = SettingsPageRequest_CachedRobloxComponentToTemplateIdEntry

typeRegistry.default:register(v.SettingsPageRequest_CachedRobloxComponentToTemplateIdEntry)

local SettingsPageResponse = {}
SettingsPageResponse.__index = SettingsPageResponse

function SettingsPageResponse.new(data)
	return setmetatable({
		page_entries = if data == nil or data.page_entries == nil then {} else data.page_entries,
		hydration_data = if data == nil or data.hydration_data == nil then nil else data.hydration_data,
		templates = if data == nil or data.templates == nil then {} else data.templates,
		localized_literals = if data == nil or data.localized_literals == nil then {} else data.localized_literals,
	}, SettingsPageResponse)
end

function SettingsPageResponse:encode(): buffer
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

function SettingsPageResponse.decode(buf: buffer)
	local settingsPageResponse = SettingsPageResponse.new()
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
					settingsPageResponse.page_entries,
					page_entry_content.UniversalPageEntry.decode(buf2)
				)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				settingsPageResponse.hydration_data = hydration_content.HydrationContent.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.SettingsPageResponse_TemplatesEntry.decode(buf2)

				local templateEntry = template_entry.TemplateEntry.new()

				settingsPageResponse.templates[decoded.key or ""] = decoded.value or templateEntry
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.SettingsPageResponse_LocalizedLiteralsEntry.decode(buf2)

				settingsPageResponse.localized_literals[decoded.key or ""] = decoded.value or ""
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

	return settingsPageResponse
end

function SettingsPageResponse:jsonEncode()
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

function SettingsPageResponse:jsonDecode()
	local settingsPageResponse = SettingsPageResponse.new()

	if self.page_entries ~= nil then
		local page_entries = {}
		for _, page_entry in self.page_entries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(page_entry)
			)
		end

		settingsPageResponse.page_entries = page_entries
	end

	if self.pageEntries ~= nil then
		local page_entries = {}
		for _, pageEntry in self.pageEntries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(pageEntry)
			)
		end

		settingsPageResponse.page_entries = page_entries
	end

	if self.hydration_data ~= nil then
		settingsPageResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydration_data
		)
	end

	if self.hydrationData ~= nil then
		settingsPageResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydrationData
		)
	end

	if self.templates ~= nil then
		local templates = {}
		for k, template in self.templates do
			templates[k] = template_entry.TemplateEntry.jsonDecode(template)
		end

		settingsPageResponse.templates = templates
	end

	if self.localized_literals ~= nil then
		local localized_literals = {}
		for k, localized_literal in self.localized_literals do
			localized_literals[k] = localized_literal
		end

		settingsPageResponse.localized_literals = localized_literals
	end

	if self.localizedLiterals ~= nil then
		local localized_literals = {}
		for k, localizedLiteral in self.localizedLiterals do
			localized_literals[k] = localizedLiteral
		end

		settingsPageResponse.localized_literals = localized_literals
	end

	return settingsPageResponse
end

SettingsPageResponse.descriptor = {
	name = "SettingsPageResponse",
	fullName = "roblox.apppageplatform.settings.v1beta1.SettingsPageResponse",
}

v.SettingsPageResponse = SettingsPageResponse

typeRegistry.default:register(v.SettingsPageResponse)

local SettingsPageResponse_TemplatesEntry = {}
SettingsPageResponse_TemplatesEntry.__index = SettingsPageResponse_TemplatesEntry

function SettingsPageResponse_TemplatesEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, SettingsPageResponse_TemplatesEntry)
end

function SettingsPageResponse_TemplatesEntry:encode(): buffer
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

function SettingsPageResponse_TemplatesEntry.decode(buf: buffer)
	local settingsPageResponse_TemplatesEntry = SettingsPageResponse_TemplatesEntry.new()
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
				settingsPageResponse_TemplatesEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				settingsPageResponse_TemplatesEntry.value = template_entry.TemplateEntry.decode(buf2)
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

	return settingsPageResponse_TemplatesEntry
end

function SettingsPageResponse_TemplatesEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function SettingsPageResponse_TemplatesEntry:jsonDecode()
	local settingsPageResponse_TemplatesEntry = SettingsPageResponse_TemplatesEntry.new()

	if self.key ~= nil then
		settingsPageResponse_TemplatesEntry.key = self.key
	end

	if self.value ~= nil then
		settingsPageResponse_TemplatesEntry.value = template_entry.TemplateEntry.jsonDecode(self.value)
	end

	return settingsPageResponse_TemplatesEntry
end

SettingsPageResponse_TemplatesEntry.descriptor = {
	name = "SettingsPageResponse_TemplatesEntry",
	fullName = "roblox.apppageplatform.settings.v1beta1.TemplatesEntry",
}

v.SettingsPageResponse_TemplatesEntry = SettingsPageResponse_TemplatesEntry

typeRegistry.default:register(v.SettingsPageResponse_TemplatesEntry)

local SettingsPageResponse_LocalizedLiteralsEntry = {}
SettingsPageResponse_LocalizedLiteralsEntry.__index = SettingsPageResponse_LocalizedLiteralsEntry

function SettingsPageResponse_LocalizedLiteralsEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, SettingsPageResponse_LocalizedLiteralsEntry)
end

function SettingsPageResponse_LocalizedLiteralsEntry:encode(): buffer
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

function SettingsPageResponse_LocalizedLiteralsEntry.decode(buf: buffer)
	local settingsPageResponse_LocalizedLiteralsEntry = SettingsPageResponse_LocalizedLiteralsEntry.new()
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
				settingsPageResponse_LocalizedLiteralsEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				settingsPageResponse_LocalizedLiteralsEntry.value = buffer.tostring(buf2)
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

	return settingsPageResponse_LocalizedLiteralsEntry
end

function SettingsPageResponse_LocalizedLiteralsEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function SettingsPageResponse_LocalizedLiteralsEntry:jsonDecode()
	local settingsPageResponse_LocalizedLiteralsEntry = SettingsPageResponse_LocalizedLiteralsEntry.new()

	if self.key ~= nil then
		settingsPageResponse_LocalizedLiteralsEntry.key = self.key
	end

	if self.value ~= nil then
		settingsPageResponse_LocalizedLiteralsEntry.value = self.value
	end

	return settingsPageResponse_LocalizedLiteralsEntry
end

SettingsPageResponse_LocalizedLiteralsEntry.descriptor = {
	name = "SettingsPageResponse_LocalizedLiteralsEntry",
	fullName = "roblox.apppageplatform.settings.v1beta1.LocalizedLiteralsEntry",
}

v.SettingsPageResponse_LocalizedLiteralsEntry = SettingsPageResponse_LocalizedLiteralsEntry

typeRegistry.default:register(v.SettingsPageResponse_LocalizedLiteralsEntry)

local FormAction = {}
FormAction.__index = FormAction

function FormAction.new(p)
	return setmetatable({
		name = (p == nil or p.name == nil) and "" or p.name,
		parameters = if p == nil or p.parameters == nil then nil else p.parameters,
	}, FormAction)
end

function FormAction:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.name ~= nil and self.name ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.name)
	end

	if self.parameters ~= nil then
		local buf = self.parameters:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function FormAction.decode(buf: buffer)
	local formAction = FormAction.new()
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
				formAction.name = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				formAction.parameters = struct.Struct.decode(buf2)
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

	return formAction
end

function FormAction:jsonEncode()
	local v2 = {}

	if self.name ~= nil and self.name ~= "" then
		v2.name = self.name
	end

	if self.parameters ~= nil then
		v2.parameters = self.parameters:jsonEncode()
	end

	return v2
end

function FormAction:jsonDecode()
	local formAction = FormAction.new()

	if self.name ~= nil then
		formAction.name = self.name
	end

	if self.parameters ~= nil then
		formAction.parameters = struct.Struct.jsonDecode(self.parameters)
	end

	return formAction
end

FormAction.descriptor = {
	name = "FormAction",
	fullName = "roblox.apppageplatform.settings.v1beta1.FormAction",
}

v.FormAction = FormAction

typeRegistry.default:register(v.FormAction)

local SaveSettingsFormRequest = {}
SaveSettingsFormRequest.__index = SaveSettingsFormRequest

function SaveSettingsFormRequest.new(p)
	return setmetatable({
		operation = if p == nil or p.operation == nil then nil else p.operation,
	}, SaveSettingsFormRequest)
end

function SaveSettingsFormRequest:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.operation ~= nil then
		if self.operation.type == "diff" then
			local buf = self.operation.value:encode()
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.operation.type == "action" then
			local buf = self.operation.value:encode()
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function SaveSettingsFormRequest.decode(buf: buffer)
	local saveSettingsFormRequest = SaveSettingsFormRequest.new()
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
				saveSettingsFormRequest.operation = { type = "diff", value = struct.Struct.decode(buf2) }
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				saveSettingsFormRequest.operation = { type = "action", value = v.FormAction.decode(buf2) }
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

	return saveSettingsFormRequest
end

function SaveSettingsFormRequest:jsonEncode()
	local v2 = {}

	if self.operation ~= nil then
		if self.operation.type == "diff" then
			v2.diff = self.operation.value:jsonEncode()
		elseif self.operation.type == "action" then
			v2.action = self.operation.value:jsonEncode()
		end
	end

	return v2
end

function SaveSettingsFormRequest.jsonDecode(value)
	local saveSettingsFormRequest = SaveSettingsFormRequest.new()

	if value.diff ~= nil then
		saveSettingsFormRequest.operation = { type = "diff", value = struct.Struct.jsonDecode(value.diff) }
	end

	if value.action ~= nil then
		saveSettingsFormRequest.operation = { type = "action", value = v.FormAction.jsonDecode(value.action) }
	end

	return saveSettingsFormRequest
end

SaveSettingsFormRequest.descriptor = {
	name = "SaveSettingsFormRequest",
	fullName = "roblox.apppageplatform.settings.v1beta1.SaveSettingsFormRequest",
}

v.SaveSettingsFormRequest = SaveSettingsFormRequest

typeRegistry.default:register(v.SaveSettingsFormRequest)

local FormWriteError = {}
FormWriteError.__index = FormWriteError

function FormWriteError.new(data)
	return setmetatable({
		name = (data == nil or data.name == nil) and "" or data.name,
		status = if data == nil or data.status == nil then 0 else data.status,
		message = (data == nil or data.message == nil) and "" or data.message,
	}, FormWriteError)
end

function FormWriteError:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.name ~= nil and self.name ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.name)
	end

	if self.status ~= nil and self.status ~= 0 then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.status)
	end

	if self.message ~= nil and self.message ~= "" then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.message)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function FormWriteError.decode(buf: buffer)
	local formWriteError = FormWriteError.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 2 then
				local status
				status, v2 = proto.readVarIntI32(buf, v2)
				formWriteError.status = status
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				formWriteError.name = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				formWriteError.message = buffer.tostring(buf2)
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

	return formWriteError
end

function FormWriteError:jsonEncode()
	local v2 = {}

	if self.name ~= nil and self.name ~= "" then
		v2.name = self.name
	end

	if self.status ~= nil and self.status ~= 0 then
		v2.status = self.status
	end

	if self.message ~= nil and self.message ~= "" then
		v2.message = self.message
	end

	return v2
end

function FormWriteError:jsonDecode()
	local formWriteError = FormWriteError.new()

	if self.name ~= nil then
		formWriteError.name = self.name
	end

	if self.status ~= nil then
		formWriteError.status = self.status
	end

	if self.message ~= nil then
		formWriteError.message = self.message
	end

	return formWriteError
end

FormWriteError.descriptor = {
	name = "FormWriteError",
	fullName = "roblox.apppageplatform.settings.v1beta1.FormWriteError",
}

v.FormWriteError = FormWriteError

typeRegistry.default:register(v.FormWriteError)

local SaveSettingsFormResponse = {}
SaveSettingsFormResponse.__index = SaveSettingsFormResponse

function SaveSettingsFormResponse.new(data)
	return setmetatable({
		refreshed_data = if data == nil or data.refreshed_data == nil then nil else data.refreshed_data,
		committed_groups = if data == nil or data.committed_groups == nil then {} else data.committed_groups,
		write_errors = if data == nil or data.write_errors == nil then {} else data.write_errors,
	}, SaveSettingsFormResponse)
end

function SaveSettingsFormResponse:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.refreshed_data ~= nil then
		local buf = self.refreshed_data:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.committed_groups ~= nil and #self.committed_groups > 0 then
		for _, committed_group in self.committed_groups do
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, committed_group)
		end
	end

	if self.write_errors ~= nil and #self.write_errors > 0 then
		for _, write_error in self.write_errors do
			local buf = write_error:encode()
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function SaveSettingsFormResponse.decode(buf: buffer)
	local saveSettingsFormResponse = SaveSettingsFormResponse.new()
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
				saveSettingsFormResponse.refreshed_data = config_driven_form_data.ConfigDrivenFormInputData.decode(
					buf2
				)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				table.insert(saveSettingsFormResponse.committed_groups, buffer.tostring(buf2))
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				table.insert(saveSettingsFormResponse.write_errors, v.FormWriteError.decode(buf2))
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

	return saveSettingsFormResponse
end

function SaveSettingsFormResponse:jsonEncode()
	local v2 = {}

	if self.refreshed_data ~= nil then
		v2.refreshedData = self.refreshed_data:jsonEncode()
	end

	if self.committed_groups ~= nil and #self.committed_groups > 0 then
		local committedGroups = {}
		for _, committed_group in self.committed_groups do
			table.insert(committedGroups, committed_group)
		end
		v2.committedGroups = committedGroups
	end

	if self.write_errors ~= nil and #self.write_errors > 0 then
		local writeErrors = {}
		for _, write_error in self.write_errors do
			table.insert(writeErrors, write_error:jsonEncode())
		end
		v2.writeErrors = writeErrors
	end

	return v2
end

function SaveSettingsFormResponse:jsonDecode()
	local saveSettingsFormResponse = SaveSettingsFormResponse.new()

	if self.refreshed_data ~= nil then
		saveSettingsFormResponse.refreshed_data = config_driven_form_data.ConfigDrivenFormInputData.jsonDecode(
			self.refreshed_data
		)
	end

	if self.refreshedData ~= nil then
		saveSettingsFormResponse.refreshed_data = config_driven_form_data.ConfigDrivenFormInputData.jsonDecode(
			self.refreshedData
		)
	end

	if self.committed_groups ~= nil then
		local committed_groups = {}
		for _, committed_group in self.committed_groups do
			table.insert(committed_groups, committed_group)
		end

		saveSettingsFormResponse.committed_groups = committed_groups
	end

	if self.committedGroups ~= nil then
		local committed_groups = {}
		for _, committedGroup in self.committedGroups do
			table.insert(committed_groups, committedGroup)
		end

		saveSettingsFormResponse.committed_groups = committed_groups
	end

	if self.write_errors ~= nil then
		local write_errors = {}
		for _, write_error in self.write_errors do
			table.insert(write_errors, v.FormWriteError.jsonDecode(write_error))
		end

		saveSettingsFormResponse.write_errors = write_errors
	end

	if self.writeErrors ~= nil then
		local write_errors = {}
		for _, writeError in self.writeErrors do
			table.insert(write_errors, v.FormWriteError.jsonDecode(writeError))
		end

		saveSettingsFormResponse.write_errors = write_errors
	end

	return saveSettingsFormResponse
end

SaveSettingsFormResponse.descriptor = {
	name = "SaveSettingsFormResponse",
	fullName = "roblox.apppageplatform.settings.v1beta1.SaveSettingsFormResponse",
}

v.SaveSettingsFormResponse = SaveSettingsFormResponse

typeRegistry.default:register(v.SaveSettingsFormResponse)

return {
	SettingsPageRequest = v.SettingsPageRequest,
	SettingsPageResponse = v.SettingsPageResponse,
	FormAction = v.FormAction,
	SaveSettingsFormRequest = v.SaveSettingsFormRequest,
	FormWriteError = v.FormWriteError,
	SaveSettingsFormResponse = v.SaveSettingsFormResponse,
}