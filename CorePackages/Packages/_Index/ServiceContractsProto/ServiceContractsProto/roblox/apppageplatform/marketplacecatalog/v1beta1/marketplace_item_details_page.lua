local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local hydration_content = require(script.Parent.Parent.Parent.shared.v1beta1.hydration_content)

local template_entry = require(script.Parent.Parent.Parent.shared.v1beta1.template_entry)

local page_entry_content = require(script.Parent.Parent.Parent.shared.v1beta1.page_entry_content)

local MarketplaceItemDetailsPageRequest = {}
MarketplaceItemDetailsPageRequest.__index = MarketplaceItemDetailsPageRequest

function MarketplaceItemDetailsPageRequest.new(data)
	return setmetatable({
		item_id = (data == nil or data.item_id == nil) and "" or data.item_id,
		item_type = (data == nil or data.item_type == nil) and "" or data.item_type,
		screen_size = (data == nil or data.screen_size == nil) and "" or data.screen_size,
		entry_context = if data == nil or data.entry_context == nil then nil else data.entry_context,
	}, MarketplaceItemDetailsPageRequest)
end

function MarketplaceItemDetailsPageRequest:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.item_id ~= nil and self.item_id ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.item_id)
	end

	if self.item_type ~= nil and self.item_type ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.item_type)
	end

	if self.screen_size ~= nil and self.screen_size ~= "" then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.screen_size)
	end

	if self.entry_context ~= nil then
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.entry_context)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function MarketplaceItemDetailsPageRequest.decode(buf: buffer)
	local marketplaceItemDetailsPageRequest = MarketplaceItemDetailsPageRequest.new()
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
				marketplaceItemDetailsPageRequest.item_id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				marketplaceItemDetailsPageRequest.item_type = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				marketplaceItemDetailsPageRequest.screen_size = buffer.tostring(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				marketplaceItemDetailsPageRequest.entry_context = buffer.tostring(buf2)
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

	return marketplaceItemDetailsPageRequest
end

function MarketplaceItemDetailsPageRequest:jsonEncode()
	local v2 = {}

	if self.item_id ~= nil and self.item_id ~= "" then
		v2.itemId = self.item_id
	end

	if self.item_type ~= nil and self.item_type ~= "" then
		v2.itemType = self.item_type
	end

	if self.screen_size ~= nil and self.screen_size ~= "" then
		v2.screenSize = self.screen_size
	end

	if self.entry_context ~= nil then
		v2.entryContext = self.entry_context
	end

	return v2
end

function MarketplaceItemDetailsPageRequest:jsonDecode()
	local marketplaceItemDetailsPageRequest = MarketplaceItemDetailsPageRequest.new()

	if self.item_id ~= nil then
		marketplaceItemDetailsPageRequest.item_id = self.item_id
	end

	if self.itemId ~= nil then
		marketplaceItemDetailsPageRequest.item_id = self.itemId
	end

	if self.item_type ~= nil then
		marketplaceItemDetailsPageRequest.item_type = self.item_type
	end

	if self.itemType ~= nil then
		marketplaceItemDetailsPageRequest.item_type = self.itemType
	end

	if self.screen_size ~= nil then
		marketplaceItemDetailsPageRequest.screen_size = self.screen_size
	end

	if self.screenSize ~= nil then
		marketplaceItemDetailsPageRequest.screen_size = self.screenSize
	end

	if self.entry_context ~= nil then
		marketplaceItemDetailsPageRequest.entry_context = self.entry_context
	end

	if self.entryContext ~= nil then
		marketplaceItemDetailsPageRequest.entry_context = self.entryContext
	end

	return marketplaceItemDetailsPageRequest
end

MarketplaceItemDetailsPageRequest.descriptor = {
	name = "MarketplaceItemDetailsPageRequest",
	fullName = "roblox.apppageplatform.marketplacecatalog.v1beta1.MarketplaceItemDetailsPageRequest",
}

v.MarketplaceItemDetailsPageRequest = MarketplaceItemDetailsPageRequest

typeRegistry.default:register(v.MarketplaceItemDetailsPageRequest)

local MarketplaceItemDetailsPageResponse = {}
MarketplaceItemDetailsPageResponse.__index = MarketplaceItemDetailsPageResponse

function MarketplaceItemDetailsPageResponse.new(data)
	return setmetatable({
		page_entries = if data == nil or data.page_entries == nil then {} else data.page_entries,
		hydration_data = if data == nil or data.hydration_data == nil then nil else data.hydration_data,
		templates = if data == nil or data.templates == nil then {} else data.templates,
		localized_literals = if data == nil or data.localized_literals == nil then {} else data.localized_literals,
	}, MarketplaceItemDetailsPageResponse)
end

function MarketplaceItemDetailsPageResponse:encode(): buffer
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

function MarketplaceItemDetailsPageResponse.decode(buf: buffer)
	local marketplaceItemDetailsPageResponse = MarketplaceItemDetailsPageResponse.new()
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
					marketplaceItemDetailsPageResponse.page_entries,
					page_entry_content.UniversalPageEntry.decode(buf2)
				)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				marketplaceItemDetailsPageResponse.hydration_data = hydration_content.HydrationContent.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.MarketplaceItemDetailsPageResponse_TemplatesEntry.decode(buf2)

				local templateEntry = template_entry.TemplateEntry.new()

				marketplaceItemDetailsPageResponse.templates[decoded.key or ""] = decoded.value or templateEntry
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.MarketplaceItemDetailsPageResponse_LocalizedLiteralsEntry.decode(buf2)

				marketplaceItemDetailsPageResponse.localized_literals[decoded.key or ""] = decoded.value or ""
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

	return marketplaceItemDetailsPageResponse
end

function MarketplaceItemDetailsPageResponse:jsonEncode()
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

function MarketplaceItemDetailsPageResponse:jsonDecode()
	local marketplaceItemDetailsPageResponse = MarketplaceItemDetailsPageResponse.new()

	if self.page_entries ~= nil then
		local page_entries = {}
		for _, page_entry in self.page_entries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(page_entry)
			)
		end

		marketplaceItemDetailsPageResponse.page_entries = page_entries
	end

	if self.pageEntries ~= nil then
		local page_entries = {}
		for _, pageEntry in self.pageEntries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(pageEntry)
			)
		end

		marketplaceItemDetailsPageResponse.page_entries = page_entries
	end

	if self.hydration_data ~= nil then
		marketplaceItemDetailsPageResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydration_data
		)
	end

	if self.hydrationData ~= nil then
		marketplaceItemDetailsPageResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydrationData
		)
	end

	if self.templates ~= nil then
		local templates = {}
		for k, template in self.templates do
			templates[k] = template_entry.TemplateEntry.jsonDecode(template)
		end

		marketplaceItemDetailsPageResponse.templates = templates
	end

	if self.localized_literals ~= nil then
		local localized_literals = {}
		for k, localized_literal in self.localized_literals do
			localized_literals[k] = localized_literal
		end

		marketplaceItemDetailsPageResponse.localized_literals = localized_literals
	end

	if self.localizedLiterals ~= nil then
		local localized_literals = {}
		for k, localizedLiteral in self.localizedLiterals do
			localized_literals[k] = localizedLiteral
		end

		marketplaceItemDetailsPageResponse.localized_literals = localized_literals
	end

	return marketplaceItemDetailsPageResponse
end

MarketplaceItemDetailsPageResponse.descriptor = {
	name = "MarketplaceItemDetailsPageResponse",
	fullName = "roblox.apppageplatform.marketplacecatalog.v1beta1.MarketplaceItemDetailsPageResponse",
}

v.MarketplaceItemDetailsPageResponse = MarketplaceItemDetailsPageResponse

typeRegistry.default:register(v.MarketplaceItemDetailsPageResponse)

local MarketplaceItemDetailsPageResponse_TemplatesEntry = {}
MarketplaceItemDetailsPageResponse_TemplatesEntry.__index = MarketplaceItemDetailsPageResponse_TemplatesEntry

function MarketplaceItemDetailsPageResponse_TemplatesEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, MarketplaceItemDetailsPageResponse_TemplatesEntry)
end

function MarketplaceItemDetailsPageResponse_TemplatesEntry:encode(): buffer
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

function MarketplaceItemDetailsPageResponse_TemplatesEntry.decode(buf: buffer)
	local marketplaceItemDetailsPageResponse_TemplatesEntry = MarketplaceItemDetailsPageResponse_TemplatesEntry.new()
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
				marketplaceItemDetailsPageResponse_TemplatesEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				marketplaceItemDetailsPageResponse_TemplatesEntry.value = template_entry.TemplateEntry.decode(buf2)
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

	return marketplaceItemDetailsPageResponse_TemplatesEntry
end

function MarketplaceItemDetailsPageResponse_TemplatesEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function MarketplaceItemDetailsPageResponse_TemplatesEntry:jsonDecode()
	local marketplaceItemDetailsPageResponse_TemplatesEntry = MarketplaceItemDetailsPageResponse_TemplatesEntry.new()

	if self.key ~= nil then
		marketplaceItemDetailsPageResponse_TemplatesEntry.key = self.key
	end

	if self.value ~= nil then
		marketplaceItemDetailsPageResponse_TemplatesEntry.value = template_entry.TemplateEntry.jsonDecode(self.value)
	end

	return marketplaceItemDetailsPageResponse_TemplatesEntry
end

MarketplaceItemDetailsPageResponse_TemplatesEntry.descriptor = {
	name = "MarketplaceItemDetailsPageResponse_TemplatesEntry",
	fullName = "roblox.apppageplatform.marketplacecatalog.v1beta1.TemplatesEntry",
}

v.MarketplaceItemDetailsPageResponse_TemplatesEntry = MarketplaceItemDetailsPageResponse_TemplatesEntry

typeRegistry.default:register(v.MarketplaceItemDetailsPageResponse_TemplatesEntry)

local MarketplaceItemDetailsPageResponse_LocalizedLiteralsEntry = {}
MarketplaceItemDetailsPageResponse_LocalizedLiteralsEntry.__index = MarketplaceItemDetailsPageResponse_LocalizedLiteralsEntry

function MarketplaceItemDetailsPageResponse_LocalizedLiteralsEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, MarketplaceItemDetailsPageResponse_LocalizedLiteralsEntry)
end

function MarketplaceItemDetailsPageResponse_LocalizedLiteralsEntry:encode(): buffer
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

function MarketplaceItemDetailsPageResponse_LocalizedLiteralsEntry.decode(buf: buffer)
	local marketplaceItemDetailsPageResponse_LocalizedLiteralsEntry = MarketplaceItemDetailsPageResponse_LocalizedLiteralsEntry.new()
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
				marketplaceItemDetailsPageResponse_LocalizedLiteralsEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				marketplaceItemDetailsPageResponse_LocalizedLiteralsEntry.value = buffer.tostring(buf2)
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

	return marketplaceItemDetailsPageResponse_LocalizedLiteralsEntry
end

function MarketplaceItemDetailsPageResponse_LocalizedLiteralsEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function MarketplaceItemDetailsPageResponse_LocalizedLiteralsEntry:jsonDecode()
	local marketplaceItemDetailsPageResponse_LocalizedLiteralsEntry = MarketplaceItemDetailsPageResponse_LocalizedLiteralsEntry.new()

	if self.key ~= nil then
		marketplaceItemDetailsPageResponse_LocalizedLiteralsEntry.key = self.key
	end

	if self.value ~= nil then
		marketplaceItemDetailsPageResponse_LocalizedLiteralsEntry.value = self.value
	end

	return marketplaceItemDetailsPageResponse_LocalizedLiteralsEntry
end

MarketplaceItemDetailsPageResponse_LocalizedLiteralsEntry.descriptor = {
	name = "MarketplaceItemDetailsPageResponse_LocalizedLiteralsEntry",
	fullName = "roblox.apppageplatform.marketplacecatalog.v1beta1.LocalizedLiteralsEntry",
}

v.MarketplaceItemDetailsPageResponse_LocalizedLiteralsEntry = MarketplaceItemDetailsPageResponse_LocalizedLiteralsEntry

typeRegistry.default:register(v.MarketplaceItemDetailsPageResponse_LocalizedLiteralsEntry)

return {
	MarketplaceItemDetailsPageRequest = v.MarketplaceItemDetailsPageRequest,
	MarketplaceItemDetailsPageResponse = v.MarketplaceItemDetailsPageResponse,
}