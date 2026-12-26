local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local client_capabilities = require(script.Parent.Parent.Parent.shared.v1beta1.client_capabilities)

local hydration_content = require(script.Parent.Parent.Parent.shared.v1beta1.hydration_content)

local page_entry_content = require(script.Parent.Parent.Parent.shared.v1beta1.page_entry_content)

local template_entry = require(script.Parent.Parent.Parent.shared.v1beta1.template_entry)

local SpotlightCollectionPageRequest = {}
SpotlightCollectionPageRequest.__index = SpotlightCollectionPageRequest

function SpotlightCollectionPageRequest.new(data)
	return setmetatable({
		spotlight_collection_id = (data == nil or data.spotlight_collection_id == nil) and ""
			or data.spotlight_collection_id,
		session_id = (data == nil or data.session_id == nil) and "" or data.session_id,
		client_capabilities = if data == nil or data.client_capabilities == nil then nil else data.client_capabilities,
		page_parameters = if data == nil or data.page_parameters == nil then {} else data.page_parameters,
	}, SpotlightCollectionPageRequest)
end

function SpotlightCollectionPageRequest:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.spotlight_collection_id ~= nil and self.spotlight_collection_id ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.spotlight_collection_id)
	end

	if self.session_id ~= nil and self.session_id ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.session_id)
	end

	if self.client_capabilities ~= nil then
		local buf = self.client_capabilities:encode()
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.page_parameters ~= nil and next(self.page_parameters) ~= nil then
		for k, page_parameter in self.page_parameters do
			local buf = buffer.create(0)

			local v3, v4 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeString(v3, v4, k)
			v3, v4 = proto.writeTag(v3, v4, 2, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeString(v3, v4, page_parameter)
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v3, v4)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function SpotlightCollectionPageRequest.decode(buf: buffer)
	local spotlightCollectionPageRequest = SpotlightCollectionPageRequest.new()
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
				spotlightCollectionPageRequest.spotlight_collection_id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				spotlightCollectionPageRequest.session_id = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				spotlightCollectionPageRequest.client_capabilities = client_capabilities.ClientCapabilities.decode(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.SpotlightCollectionPageRequest_PageParametersEntry.decode(buf2)

				spotlightCollectionPageRequest.page_parameters[decoded.key or ""] = decoded.value or ""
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

	return spotlightCollectionPageRequest
end

function SpotlightCollectionPageRequest:jsonEncode()
	local v2 = {}

	if self.spotlight_collection_id ~= nil and self.spotlight_collection_id ~= "" then
		v2.spotlightCollectionId = self.spotlight_collection_id
	end

	if self.session_id ~= nil and self.session_id ~= "" then
		v2.sessionId = self.session_id
	end

	if self.client_capabilities ~= nil then
		v2.clientCapabilities = self.client_capabilities:jsonEncode()
	end

	if self.page_parameters ~= nil and next(self.page_parameters) ~= nil then
		local pageParameters = {}
		for k, page_parameter in self.page_parameters do
			pageParameters[k] = page_parameter
		end
		v2.pageParameters = pageParameters
	end

	return v2
end

function SpotlightCollectionPageRequest:jsonDecode()
	local spotlightCollectionPageRequest = SpotlightCollectionPageRequest.new()

	if self.spotlight_collection_id ~= nil then
		spotlightCollectionPageRequest.spotlight_collection_id = self.spotlight_collection_id
	end

	if self.spotlightCollectionId ~= nil then
		spotlightCollectionPageRequest.spotlight_collection_id = self.spotlightCollectionId
	end

	if self.session_id ~= nil then
		spotlightCollectionPageRequest.session_id = self.session_id
	end

	if self.sessionId ~= nil then
		spotlightCollectionPageRequest.session_id = self.sessionId
	end

	if self.client_capabilities ~= nil then
		spotlightCollectionPageRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.client_capabilities
		)
	end

	if self.clientCapabilities ~= nil then
		spotlightCollectionPageRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.clientCapabilities
		)
	end

	if self.page_parameters ~= nil then
		local page_parameters = {}
		for k, page_parameter in self.page_parameters do
			page_parameters[k] = page_parameter
		end

		spotlightCollectionPageRequest.page_parameters = page_parameters
	end

	if self.pageParameters ~= nil then
		local page_parameters = {}
		for k, pageParameter in self.pageParameters do
			page_parameters[k] = pageParameter
		end

		spotlightCollectionPageRequest.page_parameters = page_parameters
	end

	return spotlightCollectionPageRequest
end

SpotlightCollectionPageRequest.descriptor = {
	name = "SpotlightCollectionPageRequest",
	fullName = "roblox.apppageplatform.spotlightcollection.v1beta1.SpotlightCollectionPageRequest",
}

v.SpotlightCollectionPageRequest = SpotlightCollectionPageRequest

typeRegistry.default:register(v.SpotlightCollectionPageRequest)

local SpotlightCollectionPageRequest_PageParametersEntry = {}
SpotlightCollectionPageRequest_PageParametersEntry.__index = SpotlightCollectionPageRequest_PageParametersEntry

function SpotlightCollectionPageRequest_PageParametersEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, SpotlightCollectionPageRequest_PageParametersEntry)
end

function SpotlightCollectionPageRequest_PageParametersEntry:encode(): buffer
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

function SpotlightCollectionPageRequest_PageParametersEntry.decode(buf: buffer)
	local spotlightCollectionPageRequest_PageParametersEntry = SpotlightCollectionPageRequest_PageParametersEntry.new()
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
				spotlightCollectionPageRequest_PageParametersEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				spotlightCollectionPageRequest_PageParametersEntry.value = buffer.tostring(buf2)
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

	return spotlightCollectionPageRequest_PageParametersEntry
end

function SpotlightCollectionPageRequest_PageParametersEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function SpotlightCollectionPageRequest_PageParametersEntry:jsonDecode()
	local spotlightCollectionPageRequest_PageParametersEntry = SpotlightCollectionPageRequest_PageParametersEntry.new()

	if self.key ~= nil then
		spotlightCollectionPageRequest_PageParametersEntry.key = self.key
	end

	if self.value ~= nil then
		spotlightCollectionPageRequest_PageParametersEntry.value = self.value
	end

	return spotlightCollectionPageRequest_PageParametersEntry
end

SpotlightCollectionPageRequest_PageParametersEntry.descriptor = {
	name = "SpotlightCollectionPageRequest_PageParametersEntry",
	fullName = "roblox.apppageplatform.spotlightcollection.v1beta1.PageParametersEntry",
}

v.SpotlightCollectionPageRequest_PageParametersEntry = SpotlightCollectionPageRequest_PageParametersEntry

typeRegistry.default:register(v.SpotlightCollectionPageRequest_PageParametersEntry)

local SpotlightCollectionPageResponse = {}
SpotlightCollectionPageResponse.__index = SpotlightCollectionPageResponse

function SpotlightCollectionPageResponse.new(data)
	return setmetatable({
		page_entries = if data == nil or data.page_entries == nil then {} else data.page_entries,
		hydration_data = if data == nil or data.hydration_data == nil then nil else data.hydration_data,
		templates = if data == nil or data.templates == nil then {} else data.templates,
		localized_literals = if data == nil or data.localized_literals == nil then {} else data.localized_literals,
	}, SpotlightCollectionPageResponse)
end

function SpotlightCollectionPageResponse:encode(): buffer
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

function SpotlightCollectionPageResponse.decode(buf: buffer)
	local spotlightCollectionPageResponse = SpotlightCollectionPageResponse.new()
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
					spotlightCollectionPageResponse.page_entries,
					page_entry_content.UniversalPageEntry.decode(buf2)
				)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				spotlightCollectionPageResponse.hydration_data = hydration_content.HydrationContent.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.SpotlightCollectionPageResponse_TemplatesEntry.decode(buf2)

				local templateEntry = template_entry.TemplateEntry.new()

				spotlightCollectionPageResponse.templates[decoded.key or ""] = decoded.value or templateEntry
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.SpotlightCollectionPageResponse_LocalizedLiteralsEntry.decode(buf2)

				spotlightCollectionPageResponse.localized_literals[decoded.key or ""] = decoded.value or ""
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

	return spotlightCollectionPageResponse
end

function SpotlightCollectionPageResponse:jsonEncode()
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

function SpotlightCollectionPageResponse:jsonDecode()
	local spotlightCollectionPageResponse = SpotlightCollectionPageResponse.new()

	if self.page_entries ~= nil then
		local page_entries = {}
		for _, page_entry in self.page_entries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(page_entry)
			)
		end

		spotlightCollectionPageResponse.page_entries = page_entries
	end

	if self.pageEntries ~= nil then
		local page_entries = {}
		for _, pageEntry in self.pageEntries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(pageEntry)
			)
		end

		spotlightCollectionPageResponse.page_entries = page_entries
	end

	if self.hydration_data ~= nil then
		spotlightCollectionPageResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydration_data
		)
	end

	if self.hydrationData ~= nil then
		spotlightCollectionPageResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydrationData
		)
	end

	if self.templates ~= nil then
		local templates = {}
		for k, template in self.templates do
			templates[k] = template_entry.TemplateEntry.jsonDecode(template)
		end

		spotlightCollectionPageResponse.templates = templates
	end

	if self.localized_literals ~= nil then
		local localized_literals = {}
		for k, localized_literal in self.localized_literals do
			localized_literals[k] = localized_literal
		end

		spotlightCollectionPageResponse.localized_literals = localized_literals
	end

	if self.localizedLiterals ~= nil then
		local localized_literals = {}
		for k, localizedLiteral in self.localizedLiterals do
			localized_literals[k] = localizedLiteral
		end

		spotlightCollectionPageResponse.localized_literals = localized_literals
	end

	return spotlightCollectionPageResponse
end

SpotlightCollectionPageResponse.descriptor = {
	name = "SpotlightCollectionPageResponse",
	fullName = "roblox.apppageplatform.spotlightcollection.v1beta1.SpotlightCollectionPageResponse",
}

v.SpotlightCollectionPageResponse = SpotlightCollectionPageResponse

typeRegistry.default:register(v.SpotlightCollectionPageResponse)

local SpotlightCollectionPageResponse_TemplatesEntry = {}
SpotlightCollectionPageResponse_TemplatesEntry.__index = SpotlightCollectionPageResponse_TemplatesEntry

function SpotlightCollectionPageResponse_TemplatesEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, SpotlightCollectionPageResponse_TemplatesEntry)
end

function SpotlightCollectionPageResponse_TemplatesEntry:encode(): buffer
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

function SpotlightCollectionPageResponse_TemplatesEntry.decode(buf: buffer)
	local spotlightCollectionPageResponse_TemplatesEntry = SpotlightCollectionPageResponse_TemplatesEntry.new()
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
				spotlightCollectionPageResponse_TemplatesEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				spotlightCollectionPageResponse_TemplatesEntry.value = template_entry.TemplateEntry.decode(buf2)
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

	return spotlightCollectionPageResponse_TemplatesEntry
end

function SpotlightCollectionPageResponse_TemplatesEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function SpotlightCollectionPageResponse_TemplatesEntry:jsonDecode()
	local spotlightCollectionPageResponse_TemplatesEntry = SpotlightCollectionPageResponse_TemplatesEntry.new()

	if self.key ~= nil then
		spotlightCollectionPageResponse_TemplatesEntry.key = self.key
	end

	if self.value ~= nil then
		spotlightCollectionPageResponse_TemplatesEntry.value = template_entry.TemplateEntry.jsonDecode(self.value)
	end

	return spotlightCollectionPageResponse_TemplatesEntry
end

SpotlightCollectionPageResponse_TemplatesEntry.descriptor = {
	name = "SpotlightCollectionPageResponse_TemplatesEntry",
	fullName = "roblox.apppageplatform.spotlightcollection.v1beta1.TemplatesEntry",
}

v.SpotlightCollectionPageResponse_TemplatesEntry = SpotlightCollectionPageResponse_TemplatesEntry

typeRegistry.default:register(v.SpotlightCollectionPageResponse_TemplatesEntry)

local SpotlightCollectionPageResponse_LocalizedLiteralsEntry = {}
SpotlightCollectionPageResponse_LocalizedLiteralsEntry.__index = SpotlightCollectionPageResponse_LocalizedLiteralsEntry

function SpotlightCollectionPageResponse_LocalizedLiteralsEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, SpotlightCollectionPageResponse_LocalizedLiteralsEntry)
end

function SpotlightCollectionPageResponse_LocalizedLiteralsEntry:encode(): buffer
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

function SpotlightCollectionPageResponse_LocalizedLiteralsEntry.decode(buf: buffer)
	local spotlightCollectionPageResponse_LocalizedLiteralsEntry = SpotlightCollectionPageResponse_LocalizedLiteralsEntry.new()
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
				spotlightCollectionPageResponse_LocalizedLiteralsEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				spotlightCollectionPageResponse_LocalizedLiteralsEntry.value = buffer.tostring(buf2)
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

	return spotlightCollectionPageResponse_LocalizedLiteralsEntry
end

function SpotlightCollectionPageResponse_LocalizedLiteralsEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function SpotlightCollectionPageResponse_LocalizedLiteralsEntry:jsonDecode()
	local spotlightCollectionPageResponse_LocalizedLiteralsEntry = SpotlightCollectionPageResponse_LocalizedLiteralsEntry.new()

	if self.key ~= nil then
		spotlightCollectionPageResponse_LocalizedLiteralsEntry.key = self.key
	end

	if self.value ~= nil then
		spotlightCollectionPageResponse_LocalizedLiteralsEntry.value = self.value
	end

	return spotlightCollectionPageResponse_LocalizedLiteralsEntry
end

SpotlightCollectionPageResponse_LocalizedLiteralsEntry.descriptor = {
	name = "SpotlightCollectionPageResponse_LocalizedLiteralsEntry",
	fullName = "roblox.apppageplatform.spotlightcollection.v1beta1.LocalizedLiteralsEntry",
}

v.SpotlightCollectionPageResponse_LocalizedLiteralsEntry = SpotlightCollectionPageResponse_LocalizedLiteralsEntry

typeRegistry.default:register(v.SpotlightCollectionPageResponse_LocalizedLiteralsEntry)

return {
	SpotlightCollectionPageRequest = v.SpotlightCollectionPageRequest,
	SpotlightCollectionPageResponse = v.SpotlightCollectionPageResponse,
}