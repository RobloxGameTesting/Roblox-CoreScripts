local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local hydration_content = require(script.Parent.Parent.Parent.shared.v1beta1.hydration_content)

local template_entry = require(script.Parent.Parent.Parent.shared.v1beta1.template_entry)

local page_entry_content = require(script.Parent.Parent.Parent.shared.v1beta1.page_entry_content)

local MarketplaceCatalogPageRequest = {}
MarketplaceCatalogPageRequest.__index = MarketplaceCatalogPageRequest

function MarketplaceCatalogPageRequest.new(data)
	return setmetatable({
		request_id = (data == nil or data.request_id == nil) and "" or data.request_id,
		context = (data == nil or data.context == nil) and "" or data.context,
		screen_size = (data == nil or data.screen_size == nil) and "" or data.screen_size,
		pagination = if data == nil or data.pagination == nil then nil else data.pagination,
		config_key = (data == nil or data.config_key == nil) and "" or data.config_key,
		surface_key = (data == nil or data.surface_key == nil) and "" or data.surface_key,
	}, MarketplaceCatalogPageRequest)
end

function MarketplaceCatalogPageRequest:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.request_id ~= nil and self.request_id ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.request_id)
	end

	if self.context ~= nil and self.context ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.context)
	end

	if self.screen_size ~= nil and self.screen_size ~= "" then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.screen_size)
	end

	if self.pagination ~= nil then
		local buf = self.pagination:encode()
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.config_key ~= nil and self.config_key ~= "" then
		source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.config_key)
	end

	if self.surface_key ~= nil and self.surface_key ~= "" then
		source, v2 = proto.writeTag(source, v2, 6, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.surface_key)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function MarketplaceCatalogPageRequest.decode(buf: buffer)
	local marketplaceCatalogPageRequest = MarketplaceCatalogPageRequest.new()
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
				marketplaceCatalogPageRequest.request_id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				marketplaceCatalogPageRequest.context = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				marketplaceCatalogPageRequest.screen_size = buffer.tostring(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				marketplaceCatalogPageRequest.pagination = v.RequestPagination.decode(buf2)
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				marketplaceCatalogPageRequest.config_key = buffer.tostring(buf2)
			elseif tag == 6 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				marketplaceCatalogPageRequest.surface_key = buffer.tostring(buf2)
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

	return marketplaceCatalogPageRequest
end

function MarketplaceCatalogPageRequest:jsonEncode()
	local v2 = {}

	if self.request_id ~= nil and self.request_id ~= "" then
		v2.requestId = self.request_id
	end

	if self.context ~= nil and self.context ~= "" then
		v2.context = self.context
	end

	if self.screen_size ~= nil and self.screen_size ~= "" then
		v2.screenSize = self.screen_size
	end

	if self.pagination ~= nil then
		v2.pagination = self.pagination:jsonEncode()
	end

	if self.config_key ~= nil and self.config_key ~= "" then
		v2.configKey = self.config_key
	end

	if self.surface_key ~= nil and self.surface_key ~= "" then
		v2.surfaceKey = self.surface_key
	end

	return v2
end

function MarketplaceCatalogPageRequest:jsonDecode()
	local marketplaceCatalogPageRequest = MarketplaceCatalogPageRequest.new()

	if self.request_id ~= nil then
		marketplaceCatalogPageRequest.request_id = self.request_id
	end

	if self.requestId ~= nil then
		marketplaceCatalogPageRequest.request_id = self.requestId
	end

	if self.context ~= nil then
		marketplaceCatalogPageRequest.context = self.context
	end

	if self.screen_size ~= nil then
		marketplaceCatalogPageRequest.screen_size = self.screen_size
	end

	if self.screenSize ~= nil then
		marketplaceCatalogPageRequest.screen_size = self.screenSize
	end

	if self.pagination ~= nil then
		marketplaceCatalogPageRequest.pagination = v.RequestPagination.jsonDecode(self.pagination)
	end

	if self.config_key ~= nil then
		marketplaceCatalogPageRequest.config_key = self.config_key
	end

	if self.configKey ~= nil then
		marketplaceCatalogPageRequest.config_key = self.configKey
	end

	if self.surface_key ~= nil then
		marketplaceCatalogPageRequest.surface_key = self.surface_key
	end

	if self.surfaceKey ~= nil then
		marketplaceCatalogPageRequest.surface_key = self.surfaceKey
	end

	return marketplaceCatalogPageRequest
end

MarketplaceCatalogPageRequest.descriptor = {
	name = "MarketplaceCatalogPageRequest",
	fullName = "roblox.apppageplatform.marketplacecatalog.v1beta1.MarketplaceCatalogPageRequest",
}

v.MarketplaceCatalogPageRequest = MarketplaceCatalogPageRequest

typeRegistry.default:register(v.MarketplaceCatalogPageRequest)

local RequestPagination = {}
RequestPagination.__index = RequestPagination

function RequestPagination.new(data)
	return setmetatable({
		cursor = if data == nil or data.cursor == nil then nil else data.cursor,
		page_size = if data == nil or data.page_size == nil then nil else data.page_size,
		direction = if data == nil or data.direction == nil then nil else data.direction,
	}, RequestPagination)
end

function RequestPagination:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.cursor ~= nil then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.cursor)
	end

	if self.page_size ~= nil then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.page_size)
	end

	if self.direction ~= nil then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.varint)

		source, v2 = proto.writeVarInt(source, v2, v.PaginationDirection.toNumber(self.direction))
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
			if tag == 2 then
				local page_size
				page_size, v2 = proto.readVarIntI32(buf, v2)
				requestPagination.page_size = page_size
			elseif tag == 3 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				requestPagination.direction = v.PaginationDirection.fromNumber(varIntI32) or varIntI32
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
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

	if self.cursor ~= nil then
		v2.cursor = self.cursor
	end

	if self.page_size ~= nil then
		v2.pageSize = self.page_size
	end

	if self.direction ~= nil then
		if typeof(self.direction) == "number" then
			v2.direction = self.direction
		else
			v2.direction = v.PaginationDirection.toNumber(self.direction)
		end
	end

	return v2
end

function RequestPagination:jsonDecode()
	local requestPagination = RequestPagination.new()

	if self.cursor ~= nil then
		requestPagination.cursor = self.cursor
	end

	if self.page_size ~= nil then
		requestPagination.page_size = self.page_size
	end

	if self.pageSize ~= nil then
		requestPagination.page_size = self.pageSize
	end

	if self.direction ~= nil then
		if typeof(self.direction) == "number" then
			requestPagination.direction = v.PaginationDirection.fromNumber(self.direction) or self.direction
		else
			requestPagination.direction = v.PaginationDirection.fromName(self.direction) or self.direction
		end
	end

	return requestPagination
end

RequestPagination.descriptor = {
	name = "RequestPagination",
	fullName = "roblox.apppageplatform.marketplacecatalog.v1beta1.RequestPagination",
}

v.RequestPagination = RequestPagination

typeRegistry.default:register(v.RequestPagination)

local MarketplaceCatalogPageResponse = {}
MarketplaceCatalogPageResponse.__index = MarketplaceCatalogPageResponse

function MarketplaceCatalogPageResponse.new(data)
	return setmetatable({
		page_entries = if data == nil or data.page_entries == nil then {} else data.page_entries,
		hydration_data = if data == nil or data.hydration_data == nil then nil else data.hydration_data,
		templates = if data == nil or data.templates == nil then {} else data.templates,
		localized_literals = if data == nil or data.localized_literals == nil then {} else data.localized_literals,
		pagination = if data == nil or data.pagination == nil then nil else data.pagination,
	}, MarketplaceCatalogPageResponse)
end

function MarketplaceCatalogPageResponse:encode(): buffer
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

function MarketplaceCatalogPageResponse.decode(buf: buffer)
	local marketplaceCatalogPageResponse = MarketplaceCatalogPageResponse.new()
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
					marketplaceCatalogPageResponse.page_entries,
					page_entry_content.UniversalPageEntry.decode(buf2)
				)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				marketplaceCatalogPageResponse.hydration_data = hydration_content.HydrationContent.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.MarketplaceCatalogPageResponse_TemplatesEntry.decode(buf2)

				local templateEntry = template_entry.TemplateEntry.new()

				marketplaceCatalogPageResponse.templates[decoded.key or ""] = decoded.value or templateEntry
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.MarketplaceCatalogPageResponse_LocalizedLiteralsEntry.decode(buf2)

				marketplaceCatalogPageResponse.localized_literals[decoded.key or ""] = decoded.value or ""
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				marketplaceCatalogPageResponse.pagination = v.Pagination.decode(buf2)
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

	return marketplaceCatalogPageResponse
end

function MarketplaceCatalogPageResponse:jsonEncode()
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

function MarketplaceCatalogPageResponse:jsonDecode()
	local marketplaceCatalogPageResponse = MarketplaceCatalogPageResponse.new()

	if self.page_entries ~= nil then
		local page_entries = {}
		for _, page_entry in self.page_entries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(page_entry)
			)
		end

		marketplaceCatalogPageResponse.page_entries = page_entries
	end

	if self.pageEntries ~= nil then
		local page_entries = {}
		for _, pageEntry in self.pageEntries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(pageEntry)
			)
		end

		marketplaceCatalogPageResponse.page_entries = page_entries
	end

	if self.hydration_data ~= nil then
		marketplaceCatalogPageResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydration_data
		)
	end

	if self.hydrationData ~= nil then
		marketplaceCatalogPageResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydrationData
		)
	end

	if self.templates ~= nil then
		local templates = {}
		for k, template in self.templates do
			templates[k] = template_entry.TemplateEntry.jsonDecode(template)
		end

		marketplaceCatalogPageResponse.templates = templates
	end

	if self.localized_literals ~= nil then
		local localized_literals = {}
		for k, localized_literal in self.localized_literals do
			localized_literals[k] = localized_literal
		end

		marketplaceCatalogPageResponse.localized_literals = localized_literals
	end

	if self.localizedLiterals ~= nil then
		local localized_literals = {}
		for k, localizedLiteral in self.localizedLiterals do
			localized_literals[k] = localizedLiteral
		end

		marketplaceCatalogPageResponse.localized_literals = localized_literals
	end

	if self.pagination ~= nil then
		marketplaceCatalogPageResponse.pagination = v.Pagination.jsonDecode(self.pagination)
	end

	return marketplaceCatalogPageResponse
end

MarketplaceCatalogPageResponse.descriptor = {
	name = "MarketplaceCatalogPageResponse",
	fullName = "roblox.apppageplatform.marketplacecatalog.v1beta1.MarketplaceCatalogPageResponse",
}

v.MarketplaceCatalogPageResponse = MarketplaceCatalogPageResponse

typeRegistry.default:register(v.MarketplaceCatalogPageResponse)

local MarketplaceCatalogPageResponse_TemplatesEntry = {}
MarketplaceCatalogPageResponse_TemplatesEntry.__index = MarketplaceCatalogPageResponse_TemplatesEntry

function MarketplaceCatalogPageResponse_TemplatesEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, MarketplaceCatalogPageResponse_TemplatesEntry)
end

function MarketplaceCatalogPageResponse_TemplatesEntry:encode(): buffer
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

function MarketplaceCatalogPageResponse_TemplatesEntry.decode(buf: buffer)
	local marketplaceCatalogPageResponse_TemplatesEntry = MarketplaceCatalogPageResponse_TemplatesEntry.new()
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
				marketplaceCatalogPageResponse_TemplatesEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				marketplaceCatalogPageResponse_TemplatesEntry.value = template_entry.TemplateEntry.decode(buf2)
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

	return marketplaceCatalogPageResponse_TemplatesEntry
end

function MarketplaceCatalogPageResponse_TemplatesEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function MarketplaceCatalogPageResponse_TemplatesEntry:jsonDecode()
	local marketplaceCatalogPageResponse_TemplatesEntry = MarketplaceCatalogPageResponse_TemplatesEntry.new()

	if self.key ~= nil then
		marketplaceCatalogPageResponse_TemplatesEntry.key = self.key
	end

	if self.value ~= nil then
		marketplaceCatalogPageResponse_TemplatesEntry.value = template_entry.TemplateEntry.jsonDecode(self.value)
	end

	return marketplaceCatalogPageResponse_TemplatesEntry
end

MarketplaceCatalogPageResponse_TemplatesEntry.descriptor = {
	name = "MarketplaceCatalogPageResponse_TemplatesEntry",
	fullName = "roblox.apppageplatform.marketplacecatalog.v1beta1.TemplatesEntry",
}

v.MarketplaceCatalogPageResponse_TemplatesEntry = MarketplaceCatalogPageResponse_TemplatesEntry

typeRegistry.default:register(v.MarketplaceCatalogPageResponse_TemplatesEntry)

local MarketplaceCatalogPageResponse_LocalizedLiteralsEntry = {}
MarketplaceCatalogPageResponse_LocalizedLiteralsEntry.__index = MarketplaceCatalogPageResponse_LocalizedLiteralsEntry

function MarketplaceCatalogPageResponse_LocalizedLiteralsEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, MarketplaceCatalogPageResponse_LocalizedLiteralsEntry)
end

function MarketplaceCatalogPageResponse_LocalizedLiteralsEntry:encode(): buffer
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

function MarketplaceCatalogPageResponse_LocalizedLiteralsEntry.decode(buf: buffer)
	local marketplaceCatalogPageResponse_LocalizedLiteralsEntry = MarketplaceCatalogPageResponse_LocalizedLiteralsEntry.new()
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
				marketplaceCatalogPageResponse_LocalizedLiteralsEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				marketplaceCatalogPageResponse_LocalizedLiteralsEntry.value = buffer.tostring(buf2)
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

	return marketplaceCatalogPageResponse_LocalizedLiteralsEntry
end

function MarketplaceCatalogPageResponse_LocalizedLiteralsEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function MarketplaceCatalogPageResponse_LocalizedLiteralsEntry:jsonDecode()
	local marketplaceCatalogPageResponse_LocalizedLiteralsEntry = MarketplaceCatalogPageResponse_LocalizedLiteralsEntry.new()

	if self.key ~= nil then
		marketplaceCatalogPageResponse_LocalizedLiteralsEntry.key = self.key
	end

	if self.value ~= nil then
		marketplaceCatalogPageResponse_LocalizedLiteralsEntry.value = self.value
	end

	return marketplaceCatalogPageResponse_LocalizedLiteralsEntry
end

MarketplaceCatalogPageResponse_LocalizedLiteralsEntry.descriptor = {
	name = "MarketplaceCatalogPageResponse_LocalizedLiteralsEntry",
	fullName = "roblox.apppageplatform.marketplacecatalog.v1beta1.LocalizedLiteralsEntry",
}

v.MarketplaceCatalogPageResponse_LocalizedLiteralsEntry = MarketplaceCatalogPageResponse_LocalizedLiteralsEntry

typeRegistry.default:register(v.MarketplaceCatalogPageResponse_LocalizedLiteralsEntry)

local Pagination = {}
Pagination.__index = Pagination

function Pagination.new(p)
	return setmetatable({
		next_cursor = if p == nil or p.next_cursor == nil then nil else p.next_cursor,
	}, Pagination)
end

function Pagination:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.next_cursor ~= nil then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.next_cursor)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function Pagination.decode(buf: buffer)
	local pagination = Pagination.new()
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
				pagination.next_cursor = buffer.tostring(buf2)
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

	return pagination
end

function Pagination:jsonEncode()
	local v2 = {}

	if self.next_cursor ~= nil then
		v2.nextCursor = self.next_cursor
	end

	return v2
end

function Pagination:jsonDecode()
	local pagination = Pagination.new()

	if self.next_cursor ~= nil then
		pagination.next_cursor = self.next_cursor
	end

	if self.nextCursor ~= nil then
		pagination.next_cursor = self.nextCursor
	end

	return pagination
end

Pagination.descriptor = {
	name = "Pagination",
	fullName = "roblox.apppageplatform.marketplacecatalog.v1beta1.Pagination",
}

v.Pagination = Pagination

typeRegistry.default:register(v.Pagination)

v.PaginationDirection = {
	fromNumber = function(value: number): string?
		if value == 0 then
			return "PAGINATION_DIRECTION_INVALID"
		elseif value == 1 then
			return "PAGINATION_DIRECTION_FORWARD"
		elseif value == 2 then
			return "PAGINATION_DIRECTION_BACKWARD"
		end
		return nil
	end,

	toNumber = function(direction)
		if direction == "PAGINATION_DIRECTION_INVALID" then
			return 0
		elseif direction == "PAGINATION_DIRECTION_FORWARD" then
			return 1
		elseif direction == "PAGINATION_DIRECTION_BACKWARD" then
			return 2
		end
		return direction
	end,

	fromName = function(direction: string): string?
		if direction == "PAGINATION_DIRECTION_INVALID" then
			return "PAGINATION_DIRECTION_INVALID"
		elseif direction == "PAGINATION_DIRECTION_FORWARD" then
			return "PAGINATION_DIRECTION_FORWARD"
		elseif direction == "PAGINATION_DIRECTION_BACKWARD" then
			return "PAGINATION_DIRECTION_BACKWARD"
		end
		return nil
	end,
}

return {
	MarketplaceCatalogPageRequest = v.MarketplaceCatalogPageRequest,
	RequestPagination = v.RequestPagination,
	MarketplaceCatalogPageResponse = v.MarketplaceCatalogPageResponse,
	Pagination = v.Pagination,
	PaginationDirection = v.PaginationDirection,
}