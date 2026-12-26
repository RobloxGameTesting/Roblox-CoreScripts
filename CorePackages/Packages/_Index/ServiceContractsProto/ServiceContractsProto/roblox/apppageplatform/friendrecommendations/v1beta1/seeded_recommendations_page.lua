local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local hydration_content = require(script.Parent.Parent.Parent.shared.v1beta1.hydration_content)

local page_entry_content = require(script.Parent.Parent.Parent.shared.v1beta1.page_entry_content)

local template_entry = require(script.Parent.Parent.Parent.shared.v1beta1.template_entry)

local SeededRecommendationsRequest = {}
SeededRecommendationsRequest.__index = SeededRecommendationsRequest

function SeededRecommendationsRequest.new(p)
	return setmetatable({
		seed_user_id = if p == nil or p.seed_user_id == nil then 0 else p.seed_user_id,
	}, SeededRecommendationsRequest)
end

function SeededRecommendationsRequest:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.seed_user_id ~= nil and self.seed_user_id ~= 0 then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.seed_user_id)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function SeededRecommendationsRequest.decode(buf: buffer)
	local seededRecommendationsRequest = SeededRecommendationsRequest.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local seed_user_id
				seed_user_id, v2 = proto.readVarIntI64(buf, v2)
				seededRecommendationsRequest.seed_user_id = seed_user_id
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

	return seededRecommendationsRequest
end

function SeededRecommendationsRequest:jsonEncode()
	local v2 = {}

	if self.seed_user_id ~= nil and self.seed_user_id ~= 0 then
		v2.seedUserId = self.seed_user_id
	end

	return v2
end

function SeededRecommendationsRequest:jsonDecode()
	local seededRecommendationsRequest = SeededRecommendationsRequest.new()

	if self.seed_user_id ~= nil then
		seededRecommendationsRequest.seed_user_id = self.seed_user_id
	end

	if self.seedUserId ~= nil then
		seededRecommendationsRequest.seed_user_id = self.seedUserId
	end

	return seededRecommendationsRequest
end

SeededRecommendationsRequest.descriptor = {
	name = "SeededRecommendationsRequest",
	fullName = "roblox.apppageplatform.friendrecommendations.v1beta1.SeededRecommendationsRequest",
}

v.SeededRecommendationsRequest = SeededRecommendationsRequest

typeRegistry.default:register(v.SeededRecommendationsRequest)

local SeededRecommendationsResponse = {}
SeededRecommendationsResponse.__index = SeededRecommendationsResponse

function SeededRecommendationsResponse.new(data)
	return setmetatable({
		page_entries = if data == nil or data.page_entries == nil then {} else data.page_entries,
		hydration_data = if data == nil or data.hydration_data == nil then nil else data.hydration_data,
		templates = if data == nil or data.templates == nil then {} else data.templates,
		localized_literals = if data == nil or data.localized_literals == nil then {} else data.localized_literals,
	}, SeededRecommendationsResponse)
end

function SeededRecommendationsResponse:encode(): buffer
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

function SeededRecommendationsResponse.decode(buf: buffer)
	local seededRecommendationsResponse = SeededRecommendationsResponse.new()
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
					seededRecommendationsResponse.page_entries,
					page_entry_content.UniversalPageEntry.decode(buf2)
				)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				seededRecommendationsResponse.hydration_data = hydration_content.HydrationContent.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.SeededRecommendationsResponse_TemplatesEntry.decode(buf2)

				local templateEntry = template_entry.TemplateEntry.new()

				seededRecommendationsResponse.templates[decoded.key or ""] = decoded.value or templateEntry
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.SeededRecommendationsResponse_LocalizedLiteralsEntry.decode(buf2)

				seededRecommendationsResponse.localized_literals[decoded.key or ""] = decoded.value or ""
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

	return seededRecommendationsResponse
end

function SeededRecommendationsResponse:jsonEncode()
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

function SeededRecommendationsResponse:jsonDecode()
	local seededRecommendationsResponse = SeededRecommendationsResponse.new()

	if self.page_entries ~= nil then
		local page_entries = {}
		for _, page_entry in self.page_entries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(page_entry)
			)
		end

		seededRecommendationsResponse.page_entries = page_entries
	end

	if self.pageEntries ~= nil then
		local page_entries = {}
		for _, pageEntry in self.pageEntries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(pageEntry)
			)
		end

		seededRecommendationsResponse.page_entries = page_entries
	end

	if self.hydration_data ~= nil then
		seededRecommendationsResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydration_data
		)
	end

	if self.hydrationData ~= nil then
		seededRecommendationsResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydrationData
		)
	end

	if self.templates ~= nil then
		local templates = {}
		for k, template in self.templates do
			templates[k] = template_entry.TemplateEntry.jsonDecode(template)
		end

		seededRecommendationsResponse.templates = templates
	end

	if self.localized_literals ~= nil then
		local localized_literals = {}
		for k, localized_literal in self.localized_literals do
			localized_literals[k] = localized_literal
		end

		seededRecommendationsResponse.localized_literals = localized_literals
	end

	if self.localizedLiterals ~= nil then
		local localized_literals = {}
		for k, localizedLiteral in self.localizedLiterals do
			localized_literals[k] = localizedLiteral
		end

		seededRecommendationsResponse.localized_literals = localized_literals
	end

	return seededRecommendationsResponse
end

SeededRecommendationsResponse.descriptor = {
	name = "SeededRecommendationsResponse",
	fullName = "roblox.apppageplatform.friendrecommendations.v1beta1.SeededRecommendationsResponse",
}

v.SeededRecommendationsResponse = SeededRecommendationsResponse

typeRegistry.default:register(v.SeededRecommendationsResponse)

local SeededRecommendationsResponse_TemplatesEntry = {}
SeededRecommendationsResponse_TemplatesEntry.__index = SeededRecommendationsResponse_TemplatesEntry

function SeededRecommendationsResponse_TemplatesEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, SeededRecommendationsResponse_TemplatesEntry)
end

function SeededRecommendationsResponse_TemplatesEntry:encode(): buffer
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

function SeededRecommendationsResponse_TemplatesEntry.decode(buf: buffer)
	local seededRecommendationsResponse_TemplatesEntry = SeededRecommendationsResponse_TemplatesEntry.new()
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
				seededRecommendationsResponse_TemplatesEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				seededRecommendationsResponse_TemplatesEntry.value = template_entry.TemplateEntry.decode(buf2)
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

	return seededRecommendationsResponse_TemplatesEntry
end

function SeededRecommendationsResponse_TemplatesEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function SeededRecommendationsResponse_TemplatesEntry:jsonDecode()
	local seededRecommendationsResponse_TemplatesEntry = SeededRecommendationsResponse_TemplatesEntry.new()

	if self.key ~= nil then
		seededRecommendationsResponse_TemplatesEntry.key = self.key
	end

	if self.value ~= nil then
		seededRecommendationsResponse_TemplatesEntry.value = template_entry.TemplateEntry.jsonDecode(self.value)
	end

	return seededRecommendationsResponse_TemplatesEntry
end

SeededRecommendationsResponse_TemplatesEntry.descriptor = {
	name = "SeededRecommendationsResponse_TemplatesEntry",
	fullName = "roblox.apppageplatform.friendrecommendations.v1beta1.TemplatesEntry",
}

v.SeededRecommendationsResponse_TemplatesEntry = SeededRecommendationsResponse_TemplatesEntry

typeRegistry.default:register(v.SeededRecommendationsResponse_TemplatesEntry)

local SeededRecommendationsResponse_LocalizedLiteralsEntry = {}
SeededRecommendationsResponse_LocalizedLiteralsEntry.__index = SeededRecommendationsResponse_LocalizedLiteralsEntry

function SeededRecommendationsResponse_LocalizedLiteralsEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, SeededRecommendationsResponse_LocalizedLiteralsEntry)
end

function SeededRecommendationsResponse_LocalizedLiteralsEntry:encode(): buffer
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

function SeededRecommendationsResponse_LocalizedLiteralsEntry.decode(buf: buffer)
	local seededRecommendationsResponse_LocalizedLiteralsEntry = SeededRecommendationsResponse_LocalizedLiteralsEntry.new()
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
				seededRecommendationsResponse_LocalizedLiteralsEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				seededRecommendationsResponse_LocalizedLiteralsEntry.value = buffer.tostring(buf2)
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

	return seededRecommendationsResponse_LocalizedLiteralsEntry
end

function SeededRecommendationsResponse_LocalizedLiteralsEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function SeededRecommendationsResponse_LocalizedLiteralsEntry:jsonDecode()
	local seededRecommendationsResponse_LocalizedLiteralsEntry = SeededRecommendationsResponse_LocalizedLiteralsEntry.new()

	if self.key ~= nil then
		seededRecommendationsResponse_LocalizedLiteralsEntry.key = self.key
	end

	if self.value ~= nil then
		seededRecommendationsResponse_LocalizedLiteralsEntry.value = self.value
	end

	return seededRecommendationsResponse_LocalizedLiteralsEntry
end

SeededRecommendationsResponse_LocalizedLiteralsEntry.descriptor = {
	name = "SeededRecommendationsResponse_LocalizedLiteralsEntry",
	fullName = "roblox.apppageplatform.friendrecommendations.v1beta1.LocalizedLiteralsEntry",
}

v.SeededRecommendationsResponse_LocalizedLiteralsEntry = SeededRecommendationsResponse_LocalizedLiteralsEntry

typeRegistry.default:register(v.SeededRecommendationsResponse_LocalizedLiteralsEntry)

return {
	SeededRecommendationsRequest = v.SeededRecommendationsRequest,
	SeededRecommendationsResponse = v.SeededRecommendationsResponse,
}