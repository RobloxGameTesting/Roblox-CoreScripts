local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local client_capabilities = require(script.Parent.Parent.Parent.shared.v1beta1.client_capabilities)

local hydration_content = require(script.Parent.Parent.Parent.shared.v1beta1.hydration_content)

local page_entry_content = require(script.Parent.Parent.Parent.shared.v1beta1.page_entry_content)

local template_entry = require(script.Parent.Parent.Parent.shared.v1beta1.template_entry)

local ExperienceLeaderboardSeeAllRequest = {}
ExperienceLeaderboardSeeAllRequest.__index = ExperienceLeaderboardSeeAllRequest

function ExperienceLeaderboardSeeAllRequest.new(data)
	return setmetatable({
		universe_id = if data == nil or data.universe_id == nil then 0 else data.universe_id,
		initial_tab = (data == nil or data.initial_tab == nil) and "" or data.initial_tab,
		client_capabilities = if data == nil or data.client_capabilities == nil then nil else data.client_capabilities,
		cached_roblox_component_to_template_id = if data == nil or data.cached_roblox_component_to_template_id == nil
			then {}
			else data.cached_roblox_component_to_template_id,
	}, ExperienceLeaderboardSeeAllRequest)
end

function ExperienceLeaderboardSeeAllRequest:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.universe_id ~= nil and self.universe_id ~= 0 then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.universe_id)
	end

	if self.initial_tab ~= nil and self.initial_tab ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.initial_tab)
	end

	if self.client_capabilities ~= nil then
		local buf = self.client_capabilities:encode()
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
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
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ExperienceLeaderboardSeeAllRequest.decode(buf: buffer)
	local experienceLeaderboardSeeAllRequest = ExperienceLeaderboardSeeAllRequest.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local universe_id
				universe_id, v2 = proto.readVarIntI64(buf, v2)
				experienceLeaderboardSeeAllRequest.universe_id = universe_id
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				experienceLeaderboardSeeAllRequest.initial_tab = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				experienceLeaderboardSeeAllRequest.client_capabilities = client_capabilities.ClientCapabilities.decode(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.ExperienceLeaderboardSeeAllRequest_CachedRobloxComponentToTemplateIdEntry.decode(buf2)

				experienceLeaderboardSeeAllRequest.cached_roblox_component_to_template_id[decoded.key or ""] = decoded.value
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

	return experienceLeaderboardSeeAllRequest
end

function ExperienceLeaderboardSeeAllRequest:jsonEncode()
	local v2 = {}

	if self.universe_id ~= nil and self.universe_id ~= 0 then
		v2.universeId = self.universe_id
	end

	if self.initial_tab ~= nil and self.initial_tab ~= "" then
		v2.initialTab = self.initial_tab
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

function ExperienceLeaderboardSeeAllRequest:jsonDecode()
	local experienceLeaderboardSeeAllRequest = ExperienceLeaderboardSeeAllRequest.new()

	if self.universe_id ~= nil then
		experienceLeaderboardSeeAllRequest.universe_id = self.universe_id
	end

	if self.universeId ~= nil then
		experienceLeaderboardSeeAllRequest.universe_id = self.universeId
	end

	if self.initial_tab ~= nil then
		experienceLeaderboardSeeAllRequest.initial_tab = self.initial_tab
	end

	if self.initialTab ~= nil then
		experienceLeaderboardSeeAllRequest.initial_tab = self.initialTab
	end

	if self.client_capabilities ~= nil then
		experienceLeaderboardSeeAllRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.client_capabilities
		)
	end

	if self.clientCapabilities ~= nil then
		experienceLeaderboardSeeAllRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.clientCapabilities
		)
	end

	if self.cached_roblox_component_to_template_id ~= nil then
		local cached_roblox_component_to_template_id = {}
		for k, v2 in self.cached_roblox_component_to_template_id do
			cached_roblox_component_to_template_id[k] = v2
		end

		experienceLeaderboardSeeAllRequest.cached_roblox_component_to_template_id = cached_roblox_component_to_template_id
	end

	if self.cachedRobloxComponentToTemplateId ~= nil then
		local cached_roblox_component_to_template_id = {}
		for k, v2 in self.cachedRobloxComponentToTemplateId do
			cached_roblox_component_to_template_id[k] = v2
		end

		experienceLeaderboardSeeAllRequest.cached_roblox_component_to_template_id = cached_roblox_component_to_template_id
	end

	return experienceLeaderboardSeeAllRequest
end

ExperienceLeaderboardSeeAllRequest.descriptor = {
	name = "ExperienceLeaderboardSeeAllRequest",
	fullName = "roblox.apppageplatform.experienceleaderboard.v1beta1.ExperienceLeaderboardSeeAllRequest",
}

v.ExperienceLeaderboardSeeAllRequest = ExperienceLeaderboardSeeAllRequest

typeRegistry.default:register(v.ExperienceLeaderboardSeeAllRequest)

local ExperienceLeaderboardSeeAllRequest_CachedRobloxComponentToTemplateIdEntry = {}
ExperienceLeaderboardSeeAllRequest_CachedRobloxComponentToTemplateIdEntry.__index = ExperienceLeaderboardSeeAllRequest_CachedRobloxComponentToTemplateIdEntry

function ExperienceLeaderboardSeeAllRequest_CachedRobloxComponentToTemplateIdEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, ExperienceLeaderboardSeeAllRequest_CachedRobloxComponentToTemplateIdEntry)
end

function ExperienceLeaderboardSeeAllRequest_CachedRobloxComponentToTemplateIdEntry:encode(): buffer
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

function ExperienceLeaderboardSeeAllRequest_CachedRobloxComponentToTemplateIdEntry.decode(buf: buffer)
	local experienceLeaderboardSeeAllRequest_CachedRobloxComponentToTemplateIdEntry = ExperienceLeaderboardSeeAllRequest_CachedRobloxComponentToTemplateIdEntry.new()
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
				experienceLeaderboardSeeAllRequest_CachedRobloxComponentToTemplateIdEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				experienceLeaderboardSeeAllRequest_CachedRobloxComponentToTemplateIdEntry.value = buffer.tostring(buf2)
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

	return experienceLeaderboardSeeAllRequest_CachedRobloxComponentToTemplateIdEntry
end

function ExperienceLeaderboardSeeAllRequest_CachedRobloxComponentToTemplateIdEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function ExperienceLeaderboardSeeAllRequest_CachedRobloxComponentToTemplateIdEntry:jsonDecode()
	local experienceLeaderboardSeeAllRequest_CachedRobloxComponentToTemplateIdEntry = ExperienceLeaderboardSeeAllRequest_CachedRobloxComponentToTemplateIdEntry.new()

	if self.key ~= nil then
		experienceLeaderboardSeeAllRequest_CachedRobloxComponentToTemplateIdEntry.key = self.key
	end

	if self.value ~= nil then
		experienceLeaderboardSeeAllRequest_CachedRobloxComponentToTemplateIdEntry.value = self.value
	end

	return experienceLeaderboardSeeAllRequest_CachedRobloxComponentToTemplateIdEntry
end

ExperienceLeaderboardSeeAllRequest_CachedRobloxComponentToTemplateIdEntry.descriptor = {
	name = "ExperienceLeaderboardSeeAllRequest_CachedRobloxComponentToTemplateIdEntry",
	fullName = "roblox.apppageplatform.experienceleaderboard.v1beta1.CachedRobloxComponentToTemplateIdEntry",
}

v.ExperienceLeaderboardSeeAllRequest_CachedRobloxComponentToTemplateIdEntry = ExperienceLeaderboardSeeAllRequest_CachedRobloxComponentToTemplateIdEntry

typeRegistry.default:register(v.ExperienceLeaderboardSeeAllRequest_CachedRobloxComponentToTemplateIdEntry)

local ExperienceLeaderboardSeeAllResponse = {}
ExperienceLeaderboardSeeAllResponse.__index = ExperienceLeaderboardSeeAllResponse

function ExperienceLeaderboardSeeAllResponse.new(data)
	return setmetatable({
		page_entries = if data == nil or data.page_entries == nil then {} else data.page_entries,
		hydration_data = if data == nil or data.hydration_data == nil then nil else data.hydration_data,
		templates = if data == nil or data.templates == nil then {} else data.templates,
		localized_literals = if data == nil or data.localized_literals == nil then {} else data.localized_literals,
	}, ExperienceLeaderboardSeeAllResponse)
end

function ExperienceLeaderboardSeeAllResponse:encode(): buffer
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

function ExperienceLeaderboardSeeAllResponse.decode(buf: buffer)
	local experienceLeaderboardSeeAllResponse = ExperienceLeaderboardSeeAllResponse.new()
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
					experienceLeaderboardSeeAllResponse.page_entries,
					page_entry_content.UniversalPageEntry.decode(buf2)
				)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				experienceLeaderboardSeeAllResponse.hydration_data = hydration_content.HydrationContent.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.ExperienceLeaderboardSeeAllResponse_TemplatesEntry.decode(buf2)

				local templateEntry = template_entry.TemplateEntry.new()

				experienceLeaderboardSeeAllResponse.templates[decoded.key or ""] = decoded.value or templateEntry
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.ExperienceLeaderboardSeeAllResponse_LocalizedLiteralsEntry.decode(buf2)

				experienceLeaderboardSeeAllResponse.localized_literals[decoded.key or ""] = decoded.value or ""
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

	return experienceLeaderboardSeeAllResponse
end

function ExperienceLeaderboardSeeAllResponse:jsonEncode()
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

function ExperienceLeaderboardSeeAllResponse:jsonDecode()
	local experienceLeaderboardSeeAllResponse = ExperienceLeaderboardSeeAllResponse.new()

	if self.page_entries ~= nil then
		local page_entries = {}
		for _, page_entry in self.page_entries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(page_entry)
			)
		end

		experienceLeaderboardSeeAllResponse.page_entries = page_entries
	end

	if self.pageEntries ~= nil then
		local page_entries = {}
		for _, pageEntry in self.pageEntries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(pageEntry)
			)
		end

		experienceLeaderboardSeeAllResponse.page_entries = page_entries
	end

	if self.hydration_data ~= nil then
		experienceLeaderboardSeeAllResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydration_data
		)
	end

	if self.hydrationData ~= nil then
		experienceLeaderboardSeeAllResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydrationData
		)
	end

	if self.templates ~= nil then
		local templates = {}
		for k, template in self.templates do
			templates[k] = template_entry.TemplateEntry.jsonDecode(template)
		end

		experienceLeaderboardSeeAllResponse.templates = templates
	end

	if self.localized_literals ~= nil then
		local localized_literals = {}
		for k, localized_literal in self.localized_literals do
			localized_literals[k] = localized_literal
		end

		experienceLeaderboardSeeAllResponse.localized_literals = localized_literals
	end

	if self.localizedLiterals ~= nil then
		local localized_literals = {}
		for k, localizedLiteral in self.localizedLiterals do
			localized_literals[k] = localizedLiteral
		end

		experienceLeaderboardSeeAllResponse.localized_literals = localized_literals
	end

	return experienceLeaderboardSeeAllResponse
end

ExperienceLeaderboardSeeAllResponse.descriptor = {
	name = "ExperienceLeaderboardSeeAllResponse",
	fullName = "roblox.apppageplatform.experienceleaderboard.v1beta1.ExperienceLeaderboardSeeAllResponse",
}

v.ExperienceLeaderboardSeeAllResponse = ExperienceLeaderboardSeeAllResponse

typeRegistry.default:register(v.ExperienceLeaderboardSeeAllResponse)

local ExperienceLeaderboardSeeAllResponse_TemplatesEntry = {}
ExperienceLeaderboardSeeAllResponse_TemplatesEntry.__index = ExperienceLeaderboardSeeAllResponse_TemplatesEntry

function ExperienceLeaderboardSeeAllResponse_TemplatesEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, ExperienceLeaderboardSeeAllResponse_TemplatesEntry)
end

function ExperienceLeaderboardSeeAllResponse_TemplatesEntry:encode(): buffer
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

function ExperienceLeaderboardSeeAllResponse_TemplatesEntry.decode(buf: buffer)
	local experienceLeaderboardSeeAllResponse_TemplatesEntry = ExperienceLeaderboardSeeAllResponse_TemplatesEntry.new()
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
				experienceLeaderboardSeeAllResponse_TemplatesEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				experienceLeaderboardSeeAllResponse_TemplatesEntry.value = template_entry.TemplateEntry.decode(buf2)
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

	return experienceLeaderboardSeeAllResponse_TemplatesEntry
end

function ExperienceLeaderboardSeeAllResponse_TemplatesEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function ExperienceLeaderboardSeeAllResponse_TemplatesEntry:jsonDecode()
	local experienceLeaderboardSeeAllResponse_TemplatesEntry = ExperienceLeaderboardSeeAllResponse_TemplatesEntry.new()

	if self.key ~= nil then
		experienceLeaderboardSeeAllResponse_TemplatesEntry.key = self.key
	end

	if self.value ~= nil then
		experienceLeaderboardSeeAllResponse_TemplatesEntry.value = template_entry.TemplateEntry.jsonDecode(self.value)
	end

	return experienceLeaderboardSeeAllResponse_TemplatesEntry
end

ExperienceLeaderboardSeeAllResponse_TemplatesEntry.descriptor = {
	name = "ExperienceLeaderboardSeeAllResponse_TemplatesEntry",
	fullName = "roblox.apppageplatform.experienceleaderboard.v1beta1.TemplatesEntry",
}

v.ExperienceLeaderboardSeeAllResponse_TemplatesEntry = ExperienceLeaderboardSeeAllResponse_TemplatesEntry

typeRegistry.default:register(v.ExperienceLeaderboardSeeAllResponse_TemplatesEntry)

local ExperienceLeaderboardSeeAllResponse_LocalizedLiteralsEntry = {}
ExperienceLeaderboardSeeAllResponse_LocalizedLiteralsEntry.__index = ExperienceLeaderboardSeeAllResponse_LocalizedLiteralsEntry

function ExperienceLeaderboardSeeAllResponse_LocalizedLiteralsEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, ExperienceLeaderboardSeeAllResponse_LocalizedLiteralsEntry)
end

function ExperienceLeaderboardSeeAllResponse_LocalizedLiteralsEntry:encode(): buffer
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

function ExperienceLeaderboardSeeAllResponse_LocalizedLiteralsEntry.decode(buf: buffer)
	local experienceLeaderboardSeeAllResponse_LocalizedLiteralsEntry = ExperienceLeaderboardSeeAllResponse_LocalizedLiteralsEntry.new()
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
				experienceLeaderboardSeeAllResponse_LocalizedLiteralsEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				experienceLeaderboardSeeAllResponse_LocalizedLiteralsEntry.value = buffer.tostring(buf2)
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

	return experienceLeaderboardSeeAllResponse_LocalizedLiteralsEntry
end

function ExperienceLeaderboardSeeAllResponse_LocalizedLiteralsEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function ExperienceLeaderboardSeeAllResponse_LocalizedLiteralsEntry:jsonDecode()
	local experienceLeaderboardSeeAllResponse_LocalizedLiteralsEntry = ExperienceLeaderboardSeeAllResponse_LocalizedLiteralsEntry.new()

	if self.key ~= nil then
		experienceLeaderboardSeeAllResponse_LocalizedLiteralsEntry.key = self.key
	end

	if self.value ~= nil then
		experienceLeaderboardSeeAllResponse_LocalizedLiteralsEntry.value = self.value
	end

	return experienceLeaderboardSeeAllResponse_LocalizedLiteralsEntry
end

ExperienceLeaderboardSeeAllResponse_LocalizedLiteralsEntry.descriptor = {
	name = "ExperienceLeaderboardSeeAllResponse_LocalizedLiteralsEntry",
	fullName = "roblox.apppageplatform.experienceleaderboard.v1beta1.LocalizedLiteralsEntry",
}

v.ExperienceLeaderboardSeeAllResponse_LocalizedLiteralsEntry = ExperienceLeaderboardSeeAllResponse_LocalizedLiteralsEntry

typeRegistry.default:register(v.ExperienceLeaderboardSeeAllResponse_LocalizedLiteralsEntry)

return {
	ExperienceLeaderboardSeeAllRequest = v.ExperienceLeaderboardSeeAllRequest,
	ExperienceLeaderboardSeeAllResponse = v.ExperienceLeaderboardSeeAllResponse,
}