local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local hydration_content = require(script.Parent.Parent.Parent.shared.v1beta1.hydration_content)

local hydration_stream_mode = require(script.Parent.Parent.Parent.shared.v1beta1.hydration_stream_mode)

local template_entry = require(script.Parent.Parent.Parent.shared.v1beta1.template_entry)

local page_entry_content = require(script.Parent.Parent.Parent.shared.v1beta1.page_entry_content)

local client_capabilities = require(script.Parent.Parent.Parent.shared.v1beta1.client_capabilities)

local GetChartsPageRequest = {}
GetChartsPageRequest.__index = GetChartsPageRequest

function GetChartsPageRequest.new(data)
	return setmetatable({
		feed_page_token = (data == nil or data.feed_page_token == nil) and "" or data.feed_page_token,
		device = (data == nil or data.device == nil) and "" or data.device,
		country = (data == nil or data.country == nil) and "" or data.country,
		age_group = (data == nil or data.age_group == nil) and "" or data.age_group,
		session_id = (data == nil or data.session_id == nil) and "" or data.session_id,
		entry_pagination_key = (data == nil or data.entry_pagination_key == nil) and "" or data.entry_pagination_key,
		entry_page_token = (data == nil or data.entry_page_token == nil) and "" or data.entry_page_token,
		max_memory = (data == nil or data.max_memory == nil) and "" or data.max_memory,
		page_type = (data == nil or data.page_type == nil) and "" or data.page_type,
		include_placeholders =
			if data == nil or data.include_placeholders == nil then nil else data.include_placeholders,
		hydration_stream_enabled =
			if data == nil or data.hydration_stream_enabled == nil then nil else data.hydration_stream_enabled,
		hydration_stream_mode = if data == nil or data.hydration_stream_mode == nil
			then assert(hydration_stream_mode.HydrationStreamMode.fromNumber(0), "Enum has no 0 default")
			else data.hydration_stream_mode,
		collection_layout = if data == nil or data.collection_layout == nil then nil else data.collection_layout,
		cached_roblox_component_to_template_id = if data == nil or data.cached_roblox_component_to_template_id == nil
			then {}
			else data.cached_roblox_component_to_template_id,
		client_capabilities = if data == nil or data.client_capabilities == nil then nil else data.client_capabilities,
		audience = (data == nil or data.audience == nil) and "" or data.audience,
	}, GetChartsPageRequest)
end

function GetChartsPageRequest:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.feed_page_token ~= nil and self.feed_page_token ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.feed_page_token)
	end

	if self.device ~= nil and self.device ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.device)
	end

	if self.country ~= nil and self.country ~= "" then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.country)
	end

	if self.age_group ~= nil and self.age_group ~= "" then
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.age_group)
	end

	if self.session_id ~= nil and self.session_id ~= "" then
		source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.session_id)
	end

	if self.entry_pagination_key ~= nil and self.entry_pagination_key ~= "" then
		source, v2 = proto.writeTag(source, v2, 6, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.entry_pagination_key)
	end

	if self.entry_page_token ~= nil and self.entry_page_token ~= "" then
		source, v2 = proto.writeTag(source, v2, 7, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.entry_page_token)
	end

	if self.max_memory ~= nil and self.max_memory ~= "" then
		source, v2 = proto.writeTag(source, v2, 8, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.max_memory)
	end

	if self.page_type ~= nil and self.page_type ~= "" then
		source, v2 = proto.writeTag(source, v2, 9, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.page_type)
	end

	if self.include_placeholders ~= nil then
		source, v2 = proto.writeTag(source, v2, 10, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, if self.include_placeholders then 1 else 0)
	end

	if self.hydration_stream_enabled ~= nil then
		source, v2 = proto.writeTag(source, v2, 11, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, if self.hydration_stream_enabled then 1 else 0)
	end

	if
		self.hydration_stream_mode ~= nil
		and (
			self.hydration_stream_mode ~= nil and self.hydration_stream_mode ~= 0
			or self.hydration_stream_mode ~= hydration_stream_mode.HydrationStreamMode.fromNumber(0)
		)
	then
		source, v2 = proto.writeTag(source, v2, 12, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(
			source,
			v2,
			hydration_stream_mode.HydrationStreamMode.toNumber(self.hydration_stream_mode)
		)
	end

	if self.collection_layout ~= nil then
		local buf = self.collection_layout:encode()
		source, v2 = proto.writeTag(source, v2, 13, proto.wireTypes.lengthDelimited)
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
			source, v2 = proto.writeTag(source, v2, 14, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.client_capabilities ~= nil then
		local buf = self.client_capabilities:encode()
		source, v2 = proto.writeTag(source, v2, 15, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.audience ~= nil and self.audience ~= "" then
		source, v2 = proto.writeTag(source, v2, 16, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.audience)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function GetChartsPageRequest.decode(buf: buffer)
	local getChartsPageRequest = GetChartsPageRequest.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 10 then
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)
				getChartsPageRequest.include_placeholders = varInt ~= 0
			elseif tag == 11 then
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)
				getChartsPageRequest.hydration_stream_enabled = varInt ~= 0
			elseif tag == 12 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				getChartsPageRequest.hydration_stream_mode = hydration_stream_mode.HydrationStreamMode.fromNumber(
					varIntI32
				) or varIntI32
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getChartsPageRequest.feed_page_token = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getChartsPageRequest.device = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getChartsPageRequest.country = buffer.tostring(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getChartsPageRequest.age_group = buffer.tostring(buf2)
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getChartsPageRequest.session_id = buffer.tostring(buf2)
			elseif tag == 6 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getChartsPageRequest.entry_pagination_key = buffer.tostring(buf2)
			elseif tag == 7 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getChartsPageRequest.entry_page_token = buffer.tostring(buf2)
			elseif tag == 8 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getChartsPageRequest.max_memory = buffer.tostring(buf2)
			elseif tag == 9 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getChartsPageRequest.page_type = buffer.tostring(buf2)
			elseif tag == 13 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getChartsPageRequest.collection_layout = v.CollectionLayoutInfo.decode(buf2)
			elseif tag == 14 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.GetChartsPageRequest_CachedRobloxComponentToTemplateIdEntry.decode(buf2)

				getChartsPageRequest.cached_roblox_component_to_template_id[decoded.key or ""] = decoded.value or ""
			elseif tag == 15 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getChartsPageRequest.client_capabilities = client_capabilities.ClientCapabilities.decode(buf2)
			elseif tag == 16 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getChartsPageRequest.audience = buffer.tostring(buf2)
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

	return getChartsPageRequest
end

function GetChartsPageRequest:jsonEncode()
	local v2 = {}

	if self.feed_page_token ~= nil and self.feed_page_token ~= "" then
		v2.feedPageToken = self.feed_page_token
	end

	if self.device ~= nil and self.device ~= "" then
		v2.device = self.device
	end

	if self.country ~= nil and self.country ~= "" then
		v2.country = self.country
	end

	if self.age_group ~= nil and self.age_group ~= "" then
		v2.ageGroup = self.age_group
	end

	if self.session_id ~= nil and self.session_id ~= "" then
		v2.sessionId = self.session_id
	end

	if self.entry_pagination_key ~= nil and self.entry_pagination_key ~= "" then
		v2.entryPaginationKey = self.entry_pagination_key
	end

	if self.entry_page_token ~= nil and self.entry_page_token ~= "" then
		v2.entryPageToken = self.entry_page_token
	end

	if self.max_memory ~= nil and self.max_memory ~= "" then
		v2.maxMemory = self.max_memory
	end

	if self.page_type ~= nil and self.page_type ~= "" then
		v2.pageType = self.page_type
	end

	if self.include_placeholders ~= nil then
		v2.includePlaceholders = self.include_placeholders
	end

	if self.hydration_stream_enabled ~= nil then
		v2.hydrationStreamEnabled = self.hydration_stream_enabled
	end

	if
		self.hydration_stream_mode ~= nil
		and (
			self.hydration_stream_mode ~= nil and self.hydration_stream_mode ~= 0
			or self.hydration_stream_mode ~= hydration_stream_mode.HydrationStreamMode.fromNumber(0)
		)
	then
		if typeof(self.hydration_stream_mode) == "number" then
			v2.hydrationStreamMode = self.hydration_stream_mode
		else
			v2.hydrationStreamMode = hydration_stream_mode.HydrationStreamMode.toNumber(
				self.hydration_stream_mode
			)
		end
	end

	if self.collection_layout ~= nil then
		v2.collectionLayout = self.collection_layout:jsonEncode()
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

	if self.audience ~= nil and self.audience ~= "" then
		v2.audience = self.audience
	end

	return v2
end

function GetChartsPageRequest:jsonDecode()
	local getChartsPageRequest = GetChartsPageRequest.new()

	if self.feed_page_token ~= nil then
		getChartsPageRequest.feed_page_token = self.feed_page_token
	end

	if self.feedPageToken ~= nil then
		getChartsPageRequest.feed_page_token = self.feedPageToken
	end

	if self.device ~= nil then
		getChartsPageRequest.device = self.device
	end

	if self.country ~= nil then
		getChartsPageRequest.country = self.country
	end

	if self.age_group ~= nil then
		getChartsPageRequest.age_group = self.age_group
	end

	if self.ageGroup ~= nil then
		getChartsPageRequest.age_group = self.ageGroup
	end

	if self.session_id ~= nil then
		getChartsPageRequest.session_id = self.session_id
	end

	if self.sessionId ~= nil then
		getChartsPageRequest.session_id = self.sessionId
	end

	if self.entry_pagination_key ~= nil then
		getChartsPageRequest.entry_pagination_key = self.entry_pagination_key
	end

	if self.entryPaginationKey ~= nil then
		getChartsPageRequest.entry_pagination_key = self.entryPaginationKey
	end

	if self.entry_page_token ~= nil then
		getChartsPageRequest.entry_page_token = self.entry_page_token
	end

	if self.entryPageToken ~= nil then
		getChartsPageRequest.entry_page_token = self.entryPageToken
	end

	if self.max_memory ~= nil then
		getChartsPageRequest.max_memory = self.max_memory
	end

	if self.maxMemory ~= nil then
		getChartsPageRequest.max_memory = self.maxMemory
	end

	if self.page_type ~= nil then
		getChartsPageRequest.page_type = self.page_type
	end

	if self.pageType ~= nil then
		getChartsPageRequest.page_type = self.pageType
	end

	if self.include_placeholders ~= nil then
		getChartsPageRequest.include_placeholders = self.include_placeholders
	end

	if self.includePlaceholders ~= nil then
		getChartsPageRequest.include_placeholders = self.includePlaceholders
	end

	if self.hydration_stream_enabled ~= nil then
		getChartsPageRequest.hydration_stream_enabled = self.hydration_stream_enabled
	end

	if self.hydrationStreamEnabled ~= nil then
		getChartsPageRequest.hydration_stream_enabled = self.hydrationStreamEnabled
	end

	if self.hydration_stream_mode ~= nil then
		if typeof(self.hydration_stream_mode) == "number" then
			getChartsPageRequest.hydration_stream_mode = hydration_stream_mode.HydrationStreamMode.fromNumber(
				self.hydration_stream_mode
			) or self.hydration_stream_mode
		else
			getChartsPageRequest.hydration_stream_mode = hydration_stream_mode.HydrationStreamMode.fromName(
				self.hydration_stream_mode
			) or self.hydration_stream_mode
		end
	end

	if self.hydrationStreamMode ~= nil then
		if typeof(self.hydrationStreamMode) == "number" then
			getChartsPageRequest.hydration_stream_mode = hydration_stream_mode.HydrationStreamMode.fromNumber(
				self.hydrationStreamMode
			) or self.hydrationStreamMode
		else
			getChartsPageRequest.hydration_stream_mode = hydration_stream_mode.HydrationStreamMode.fromName(
				self.hydrationStreamMode
			) or self.hydrationStreamMode
		end
	end

	if self.collection_layout ~= nil then
		getChartsPageRequest.collection_layout = v.CollectionLayoutInfo.jsonDecode(self.collection_layout)
	end

	if self.collectionLayout ~= nil then
		getChartsPageRequest.collection_layout = v.CollectionLayoutInfo.jsonDecode(self.collectionLayout)
	end

	if self.cached_roblox_component_to_template_id ~= nil then
		local cached_roblox_component_to_template_id = {}
		for k, v2 in self.cached_roblox_component_to_template_id do
			cached_roblox_component_to_template_id[k] = v2
		end

		getChartsPageRequest.cached_roblox_component_to_template_id = cached_roblox_component_to_template_id
	end

	if self.cachedRobloxComponentToTemplateId ~= nil then
		local cached_roblox_component_to_template_id = {}
		for k, v2 in self.cachedRobloxComponentToTemplateId do
			cached_roblox_component_to_template_id[k] = v2
		end

		getChartsPageRequest.cached_roblox_component_to_template_id = cached_roblox_component_to_template_id
	end

	if self.client_capabilities ~= nil then
		getChartsPageRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.client_capabilities
		)
	end

	if self.clientCapabilities ~= nil then
		getChartsPageRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.clientCapabilities
		)
	end

	if self.audience ~= nil then
		getChartsPageRequest.audience = self.audience
	end

	return getChartsPageRequest
end

GetChartsPageRequest.descriptor = {
	name = "GetChartsPageRequest",
	fullName = "roblox.apppageplatform.charts.v1beta1.GetChartsPageRequest",
}

v.GetChartsPageRequest = GetChartsPageRequest

typeRegistry.default:register(v.GetChartsPageRequest)

local GetChartsPageRequest_CachedRobloxComponentToTemplateIdEntry = {}
GetChartsPageRequest_CachedRobloxComponentToTemplateIdEntry.__index = GetChartsPageRequest_CachedRobloxComponentToTemplateIdEntry

function GetChartsPageRequest_CachedRobloxComponentToTemplateIdEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, GetChartsPageRequest_CachedRobloxComponentToTemplateIdEntry)
end

function GetChartsPageRequest_CachedRobloxComponentToTemplateIdEntry:encode(): buffer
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

function GetChartsPageRequest_CachedRobloxComponentToTemplateIdEntry.decode(buf: buffer)
	local getChartsPageRequest_CachedRobloxComponentToTemplateIdEntry = GetChartsPageRequest_CachedRobloxComponentToTemplateIdEntry.new()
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
				getChartsPageRequest_CachedRobloxComponentToTemplateIdEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getChartsPageRequest_CachedRobloxComponentToTemplateIdEntry.value = buffer.tostring(buf2)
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

	return getChartsPageRequest_CachedRobloxComponentToTemplateIdEntry
end

function GetChartsPageRequest_CachedRobloxComponentToTemplateIdEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function GetChartsPageRequest_CachedRobloxComponentToTemplateIdEntry:jsonDecode()
	local getChartsPageRequest_CachedRobloxComponentToTemplateIdEntry = GetChartsPageRequest_CachedRobloxComponentToTemplateIdEntry.new()

	if self.key ~= nil then
		getChartsPageRequest_CachedRobloxComponentToTemplateIdEntry.key = self.key
	end

	if self.value ~= nil then
		getChartsPageRequest_CachedRobloxComponentToTemplateIdEntry.value = self.value
	end

	return getChartsPageRequest_CachedRobloxComponentToTemplateIdEntry
end

GetChartsPageRequest_CachedRobloxComponentToTemplateIdEntry.descriptor = {
	name = "GetChartsPageRequest_CachedRobloxComponentToTemplateIdEntry",
	fullName = "roblox.apppageplatform.charts.v1beta1.CachedRobloxComponentToTemplateIdEntry",
}

v.GetChartsPageRequest_CachedRobloxComponentToTemplateIdEntry = GetChartsPageRequest_CachedRobloxComponentToTemplateIdEntry

typeRegistry.default:register(v.GetChartsPageRequest_CachedRobloxComponentToTemplateIdEntry)

local CollectionLayoutInfo = {}
CollectionLayoutInfo.__index = CollectionLayoutInfo

function CollectionLayoutInfo.new(p)
	return setmetatable({
		items_per_row = if p == nil or p.items_per_row == nil then {} else p.items_per_row,
		rows_above_fold = if p == nil or p.rows_above_fold == nil then 0 else p.rows_above_fold,
	}, CollectionLayoutInfo)
end

function CollectionLayoutInfo:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.items_per_row ~= nil and next(self.items_per_row) ~= nil then
		for k, v3 in self.items_per_row do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.varint)
			v4, v5 = proto.writeVarInt(v4, v5, v3)
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.rows_above_fold ~= nil and self.rows_above_fold ~= 0 then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.rows_above_fold)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function CollectionLayoutInfo.decode(buf: buffer)
	local collectionLayoutInfo = CollectionLayoutInfo.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 2 then
				local rows_above_fold
				rows_above_fold, v2 = proto.readVarIntI32(buf, v2)
				collectionLayoutInfo.rows_above_fold = rows_above_fold
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.CollectionLayoutInfo_ItemsPerRowEntry.decode(buf2)

				collectionLayoutInfo.items_per_row[decoded.key or ""] = decoded.value or 0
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

	return collectionLayoutInfo
end

function CollectionLayoutInfo:jsonEncode()
	local v2 = {}

	if self.items_per_row ~= nil and next(self.items_per_row) ~= nil then
		local itemsPerRow = {}
		for k, v3 in self.items_per_row do
			itemsPerRow[k] = v3
		end
		v2.itemsPerRow = itemsPerRow
	end

	if self.rows_above_fold ~= nil and self.rows_above_fold ~= 0 then
		v2.rowsAboveFold = self.rows_above_fold
	end

	return v2
end

function CollectionLayoutInfo:jsonDecode()
	local collectionLayoutInfo = CollectionLayoutInfo.new()

	if self.items_per_row ~= nil then
		local items_per_row = {}
		for k, v2 in self.items_per_row do
			items_per_row[k] = v2
		end

		collectionLayoutInfo.items_per_row = items_per_row
	end

	if self.itemsPerRow ~= nil then
		local items_per_row = {}
		for k, v2 in self.itemsPerRow do
			items_per_row[k] = v2
		end

		collectionLayoutInfo.items_per_row = items_per_row
	end

	if self.rows_above_fold ~= nil then
		collectionLayoutInfo.rows_above_fold = self.rows_above_fold
	end

	if self.rowsAboveFold ~= nil then
		collectionLayoutInfo.rows_above_fold = self.rowsAboveFold
	end

	return collectionLayoutInfo
end

CollectionLayoutInfo.descriptor = {
	name = "CollectionLayoutInfo",
	fullName = "roblox.apppageplatform.charts.v1beta1.CollectionLayoutInfo",
}

v.CollectionLayoutInfo = CollectionLayoutInfo

typeRegistry.default:register(v.CollectionLayoutInfo)

local CollectionLayoutInfo_ItemsPerRowEntry = {}
CollectionLayoutInfo_ItemsPerRowEntry.__index = CollectionLayoutInfo_ItemsPerRowEntry

function CollectionLayoutInfo_ItemsPerRowEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then 0 else p.value,
	}, CollectionLayoutInfo_ItemsPerRowEntry)
end

function CollectionLayoutInfo_ItemsPerRowEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil and self.value ~= 0 then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.value)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function CollectionLayoutInfo_ItemsPerRowEntry.decode(buf: buffer)
	local collectionLayoutInfo_ItemsPerRowEntry = CollectionLayoutInfo_ItemsPerRowEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 2 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				collectionLayoutInfo_ItemsPerRowEntry.value = varIntI32
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				collectionLayoutInfo_ItemsPerRowEntry.key = buffer.tostring(buf2)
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

	return collectionLayoutInfo_ItemsPerRowEntry
end

function CollectionLayoutInfo_ItemsPerRowEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= 0 then
		v2.value = self.value
	end

	return v2
end

function CollectionLayoutInfo_ItemsPerRowEntry:jsonDecode()
	local collectionLayoutInfo_ItemsPerRowEntry = CollectionLayoutInfo_ItemsPerRowEntry.new()

	if self.key ~= nil then
		collectionLayoutInfo_ItemsPerRowEntry.key = self.key
	end

	if self.value ~= nil then
		collectionLayoutInfo_ItemsPerRowEntry.value = self.value
	end

	return collectionLayoutInfo_ItemsPerRowEntry
end

CollectionLayoutInfo_ItemsPerRowEntry.descriptor = {
	name = "CollectionLayoutInfo_ItemsPerRowEntry",
	fullName = "roblox.apppageplatform.charts.v1beta1.ItemsPerRowEntry",
}

v.CollectionLayoutInfo_ItemsPerRowEntry = CollectionLayoutInfo_ItemsPerRowEntry

typeRegistry.default:register(v.CollectionLayoutInfo_ItemsPerRowEntry)

local GetChartsPageResponse = {}
GetChartsPageResponse.__index = GetChartsPageResponse

function GetChartsPageResponse.new(data)
	return setmetatable({
		page_entries = if data == nil or data.page_entries == nil then {} else data.page_entries,
		hydration_data = if data == nil or data.hydration_data == nil then nil else data.hydration_data,
		templates = if data == nil or data.templates == nil then {} else data.templates,
		localized_literals = if data == nil or data.localized_literals == nil then {} else data.localized_literals,
	}, GetChartsPageResponse)
end

function GetChartsPageResponse:encode(): buffer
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

function GetChartsPageResponse.decode(buf: buffer)
	local getChartsPageResponse = GetChartsPageResponse.new()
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
					getChartsPageResponse.page_entries,
					page_entry_content.UniversalPageEntry.decode(buf2)
				)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getChartsPageResponse.hydration_data = hydration_content.HydrationContent.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.GetChartsPageResponse_TemplatesEntry.decode(buf2)

				local templateEntry = template_entry.TemplateEntry.new()

				getChartsPageResponse.templates[decoded.key or ""] = decoded.value or templateEntry
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.GetChartsPageResponse_LocalizedLiteralsEntry.decode(buf2)

				getChartsPageResponse.localized_literals[decoded.key or ""] = decoded.value or ""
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

	return getChartsPageResponse
end

function GetChartsPageResponse:jsonEncode()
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

function GetChartsPageResponse:jsonDecode()
	local getChartsPageResponse = GetChartsPageResponse.new()

	if self.page_entries ~= nil then
		local page_entries = {}
		for _, page_entry in self.page_entries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(page_entry)
			)
		end

		getChartsPageResponse.page_entries = page_entries
	end

	if self.pageEntries ~= nil then
		local page_entries = {}
		for _, pageEntry in self.pageEntries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(pageEntry)
			)
		end

		getChartsPageResponse.page_entries = page_entries
	end

	if self.hydration_data ~= nil then
		getChartsPageResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydration_data
		)
	end

	if self.hydrationData ~= nil then
		getChartsPageResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydrationData
		)
	end

	if self.templates ~= nil then
		local templates = {}
		for k, template in self.templates do
			templates[k] = template_entry.TemplateEntry.jsonDecode(template)
		end

		getChartsPageResponse.templates = templates
	end

	if self.localized_literals ~= nil then
		local localized_literals = {}
		for k, localized_literal in self.localized_literals do
			localized_literals[k] = localized_literal
		end

		getChartsPageResponse.localized_literals = localized_literals
	end

	if self.localizedLiterals ~= nil then
		local localized_literals = {}
		for k, localizedLiteral in self.localizedLiterals do
			localized_literals[k] = localizedLiteral
		end

		getChartsPageResponse.localized_literals = localized_literals
	end

	return getChartsPageResponse
end

GetChartsPageResponse.descriptor = {
	name = "GetChartsPageResponse",
	fullName = "roblox.apppageplatform.charts.v1beta1.GetChartsPageResponse",
}

v.GetChartsPageResponse = GetChartsPageResponse

typeRegistry.default:register(v.GetChartsPageResponse)

local GetChartsPageResponse_TemplatesEntry = {}
GetChartsPageResponse_TemplatesEntry.__index = GetChartsPageResponse_TemplatesEntry

function GetChartsPageResponse_TemplatesEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, GetChartsPageResponse_TemplatesEntry)
end

function GetChartsPageResponse_TemplatesEntry:encode(): buffer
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

function GetChartsPageResponse_TemplatesEntry.decode(buf: buffer)
	local getChartsPageResponse_TemplatesEntry = GetChartsPageResponse_TemplatesEntry.new()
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
				getChartsPageResponse_TemplatesEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getChartsPageResponse_TemplatesEntry.value = template_entry.TemplateEntry.decode(buf2)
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

	return getChartsPageResponse_TemplatesEntry
end

function GetChartsPageResponse_TemplatesEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function GetChartsPageResponse_TemplatesEntry:jsonDecode()
	local getChartsPageResponse_TemplatesEntry = GetChartsPageResponse_TemplatesEntry.new()

	if self.key ~= nil then
		getChartsPageResponse_TemplatesEntry.key = self.key
	end

	if self.value ~= nil then
		getChartsPageResponse_TemplatesEntry.value = template_entry.TemplateEntry.jsonDecode(self.value)
	end

	return getChartsPageResponse_TemplatesEntry
end

GetChartsPageResponse_TemplatesEntry.descriptor = {
	name = "GetChartsPageResponse_TemplatesEntry",
	fullName = "roblox.apppageplatform.charts.v1beta1.TemplatesEntry",
}

v.GetChartsPageResponse_TemplatesEntry = GetChartsPageResponse_TemplatesEntry

typeRegistry.default:register(v.GetChartsPageResponse_TemplatesEntry)

local GetChartsPageResponse_LocalizedLiteralsEntry = {}
GetChartsPageResponse_LocalizedLiteralsEntry.__index = GetChartsPageResponse_LocalizedLiteralsEntry

function GetChartsPageResponse_LocalizedLiteralsEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, GetChartsPageResponse_LocalizedLiteralsEntry)
end

function GetChartsPageResponse_LocalizedLiteralsEntry:encode(): buffer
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

function GetChartsPageResponse_LocalizedLiteralsEntry.decode(buf: buffer)
	local getChartsPageResponse_LocalizedLiteralsEntry = GetChartsPageResponse_LocalizedLiteralsEntry.new()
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
				getChartsPageResponse_LocalizedLiteralsEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getChartsPageResponse_LocalizedLiteralsEntry.value = buffer.tostring(buf2)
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

	return getChartsPageResponse_LocalizedLiteralsEntry
end

function GetChartsPageResponse_LocalizedLiteralsEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function GetChartsPageResponse_LocalizedLiteralsEntry:jsonDecode()
	local getChartsPageResponse_LocalizedLiteralsEntry = GetChartsPageResponse_LocalizedLiteralsEntry.new()

	if self.key ~= nil then
		getChartsPageResponse_LocalizedLiteralsEntry.key = self.key
	end

	if self.value ~= nil then
		getChartsPageResponse_LocalizedLiteralsEntry.value = self.value
	end

	return getChartsPageResponse_LocalizedLiteralsEntry
end

GetChartsPageResponse_LocalizedLiteralsEntry.descriptor = {
	name = "GetChartsPageResponse_LocalizedLiteralsEntry",
	fullName = "roblox.apppageplatform.charts.v1beta1.LocalizedLiteralsEntry",
}

v.GetChartsPageResponse_LocalizedLiteralsEntry = GetChartsPageResponse_LocalizedLiteralsEntry

typeRegistry.default:register(v.GetChartsPageResponse_LocalizedLiteralsEntry)

local GetChartsSortDetailRequest = {}
GetChartsSortDetailRequest.__index = GetChartsSortDetailRequest

function GetChartsSortDetailRequest.new(data)
	return setmetatable({
		sort_id = (data == nil or data.sort_id == nil) and "" or data.sort_id,
		content_page_token = (data == nil or data.content_page_token == nil) and "" or data.content_page_token,
		device = (data == nil or data.device == nil) and "" or data.device,
		country = (data == nil or data.country == nil) and "" or data.country,
		session_id = (data == nil or data.session_id == nil) and "" or data.session_id,
		age_group = (data == nil or data.age_group == nil) and "" or data.age_group,
		max_memory = (data == nil or data.max_memory == nil) and "" or data.max_memory,
		selected_genre = (data == nil or data.selected_genre == nil) and "" or data.selected_genre,
		cached_roblox_component_to_template_id = if data == nil or data.cached_roblox_component_to_template_id == nil
			then {}
			else data.cached_roblox_component_to_template_id,
		client_capabilities = if data == nil or data.client_capabilities == nil then nil else data.client_capabilities,
		audience = (data == nil or data.audience == nil) and "" or data.audience,
	}, GetChartsSortDetailRequest)
end

function GetChartsSortDetailRequest:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.sort_id ~= nil and self.sort_id ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.sort_id)
	end

	if self.content_page_token ~= nil and self.content_page_token ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.content_page_token)
	end

	if self.device ~= nil and self.device ~= "" then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.device)
	end

	if self.country ~= nil and self.country ~= "" then
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.country)
	end

	if self.session_id ~= nil and self.session_id ~= "" then
		source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.session_id)
	end

	if self.age_group ~= nil and self.age_group ~= "" then
		source, v2 = proto.writeTag(source, v2, 6, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.age_group)
	end

	if self.max_memory ~= nil and self.max_memory ~= "" then
		source, v2 = proto.writeTag(source, v2, 7, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.max_memory)
	end

	if self.selected_genre ~= nil and self.selected_genre ~= "" then
		source, v2 = proto.writeTag(source, v2, 8, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.selected_genre)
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
			source, v2 = proto.writeTag(source, v2, 9, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.client_capabilities ~= nil then
		local buf = self.client_capabilities:encode()
		source, v2 = proto.writeTag(source, v2, 10, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.audience ~= nil and self.audience ~= "" then
		source, v2 = proto.writeTag(source, v2, 11, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.audience)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function GetChartsSortDetailRequest.decode(buf: buffer)
	local getChartsSortDetailRequest = GetChartsSortDetailRequest.new()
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
				getChartsSortDetailRequest.sort_id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getChartsSortDetailRequest.content_page_token = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getChartsSortDetailRequest.device = buffer.tostring(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getChartsSortDetailRequest.country = buffer.tostring(buf2)
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getChartsSortDetailRequest.session_id = buffer.tostring(buf2)
			elseif tag == 6 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getChartsSortDetailRequest.age_group = buffer.tostring(buf2)
			elseif tag == 7 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getChartsSortDetailRequest.max_memory = buffer.tostring(buf2)
			elseif tag == 8 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getChartsSortDetailRequest.selected_genre = buffer.tostring(buf2)
			elseif tag == 9 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.GetChartsSortDetailRequest_CachedRobloxComponentToTemplateIdEntry.decode(buf2)

				getChartsSortDetailRequest.cached_roblox_component_to_template_id[decoded.key or ""] = decoded.value
					or ""
			elseif tag == 10 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getChartsSortDetailRequest.client_capabilities = client_capabilities.ClientCapabilities.decode(buf2)
			elseif tag == 11 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getChartsSortDetailRequest.audience = buffer.tostring(buf2)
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

	return getChartsSortDetailRequest
end

function GetChartsSortDetailRequest:jsonEncode()
	local v2 = {}

	if self.sort_id ~= nil and self.sort_id ~= "" then
		v2.sortId = self.sort_id
	end

	if self.content_page_token ~= nil and self.content_page_token ~= "" then
		v2.contentPageToken = self.content_page_token
	end

	if self.device ~= nil and self.device ~= "" then
		v2.device = self.device
	end

	if self.country ~= nil and self.country ~= "" then
		v2.country = self.country
	end

	if self.session_id ~= nil and self.session_id ~= "" then
		v2.sessionId = self.session_id
	end

	if self.age_group ~= nil and self.age_group ~= "" then
		v2.ageGroup = self.age_group
	end

	if self.max_memory ~= nil and self.max_memory ~= "" then
		v2.maxMemory = self.max_memory
	end

	if self.selected_genre ~= nil and self.selected_genre ~= "" then
		v2.selectedGenre = self.selected_genre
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

	if self.audience ~= nil and self.audience ~= "" then
		v2.audience = self.audience
	end

	return v2
end

function GetChartsSortDetailRequest:jsonDecode()
	local getChartsSortDetailRequest = GetChartsSortDetailRequest.new()

	if self.sort_id ~= nil then
		getChartsSortDetailRequest.sort_id = self.sort_id
	end

	if self.sortId ~= nil then
		getChartsSortDetailRequest.sort_id = self.sortId
	end

	if self.content_page_token ~= nil then
		getChartsSortDetailRequest.content_page_token = self.content_page_token
	end

	if self.contentPageToken ~= nil then
		getChartsSortDetailRequest.content_page_token = self.contentPageToken
	end

	if self.device ~= nil then
		getChartsSortDetailRequest.device = self.device
	end

	if self.country ~= nil then
		getChartsSortDetailRequest.country = self.country
	end

	if self.session_id ~= nil then
		getChartsSortDetailRequest.session_id = self.session_id
	end

	if self.sessionId ~= nil then
		getChartsSortDetailRequest.session_id = self.sessionId
	end

	if self.age_group ~= nil then
		getChartsSortDetailRequest.age_group = self.age_group
	end

	if self.ageGroup ~= nil then
		getChartsSortDetailRequest.age_group = self.ageGroup
	end

	if self.max_memory ~= nil then
		getChartsSortDetailRequest.max_memory = self.max_memory
	end

	if self.maxMemory ~= nil then
		getChartsSortDetailRequest.max_memory = self.maxMemory
	end

	if self.selected_genre ~= nil then
		getChartsSortDetailRequest.selected_genre = self.selected_genre
	end

	if self.selectedGenre ~= nil then
		getChartsSortDetailRequest.selected_genre = self.selectedGenre
	end

	if self.cached_roblox_component_to_template_id ~= nil then
		local cached_roblox_component_to_template_id = {}
		for k, v2 in self.cached_roblox_component_to_template_id do
			cached_roblox_component_to_template_id[k] = v2
		end

		getChartsSortDetailRequest.cached_roblox_component_to_template_id = cached_roblox_component_to_template_id
	end

	if self.cachedRobloxComponentToTemplateId ~= nil then
		local cached_roblox_component_to_template_id = {}
		for k, v2 in self.cachedRobloxComponentToTemplateId do
			cached_roblox_component_to_template_id[k] = v2
		end

		getChartsSortDetailRequest.cached_roblox_component_to_template_id = cached_roblox_component_to_template_id
	end

	if self.client_capabilities ~= nil then
		getChartsSortDetailRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.client_capabilities
		)
	end

	if self.clientCapabilities ~= nil then
		getChartsSortDetailRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.clientCapabilities
		)
	end

	if self.audience ~= nil then
		getChartsSortDetailRequest.audience = self.audience
	end

	return getChartsSortDetailRequest
end

GetChartsSortDetailRequest.descriptor = {
	name = "GetChartsSortDetailRequest",
	fullName = "roblox.apppageplatform.charts.v1beta1.GetChartsSortDetailRequest",
}

v.GetChartsSortDetailRequest = GetChartsSortDetailRequest

typeRegistry.default:register(v.GetChartsSortDetailRequest)

local GetChartsSortDetailRequest_CachedRobloxComponentToTemplateIdEntry = {}
GetChartsSortDetailRequest_CachedRobloxComponentToTemplateIdEntry.__index = GetChartsSortDetailRequest_CachedRobloxComponentToTemplateIdEntry

function GetChartsSortDetailRequest_CachedRobloxComponentToTemplateIdEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, GetChartsSortDetailRequest_CachedRobloxComponentToTemplateIdEntry)
end

function GetChartsSortDetailRequest_CachedRobloxComponentToTemplateIdEntry:encode(): buffer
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

function GetChartsSortDetailRequest_CachedRobloxComponentToTemplateIdEntry.decode(buf: buffer)
	local getChartsSortDetailRequest_CachedRobloxComponentToTemplateIdEntry = GetChartsSortDetailRequest_CachedRobloxComponentToTemplateIdEntry.new()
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
				getChartsSortDetailRequest_CachedRobloxComponentToTemplateIdEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getChartsSortDetailRequest_CachedRobloxComponentToTemplateIdEntry.value = buffer.tostring(buf2)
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

	return getChartsSortDetailRequest_CachedRobloxComponentToTemplateIdEntry
end

function GetChartsSortDetailRequest_CachedRobloxComponentToTemplateIdEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function GetChartsSortDetailRequest_CachedRobloxComponentToTemplateIdEntry:jsonDecode()
	local getChartsSortDetailRequest_CachedRobloxComponentToTemplateIdEntry = GetChartsSortDetailRequest_CachedRobloxComponentToTemplateIdEntry.new()

	if self.key ~= nil then
		getChartsSortDetailRequest_CachedRobloxComponentToTemplateIdEntry.key = self.key
	end

	if self.value ~= nil then
		getChartsSortDetailRequest_CachedRobloxComponentToTemplateIdEntry.value = self.value
	end

	return getChartsSortDetailRequest_CachedRobloxComponentToTemplateIdEntry
end

GetChartsSortDetailRequest_CachedRobloxComponentToTemplateIdEntry.descriptor = {
	name = "GetChartsSortDetailRequest_CachedRobloxComponentToTemplateIdEntry",
	fullName = "roblox.apppageplatform.charts.v1beta1.CachedRobloxComponentToTemplateIdEntry",
}

v.GetChartsSortDetailRequest_CachedRobloxComponentToTemplateIdEntry = GetChartsSortDetailRequest_CachedRobloxComponentToTemplateIdEntry

typeRegistry.default:register(v.GetChartsSortDetailRequest_CachedRobloxComponentToTemplateIdEntry)

local GetChartsSortDetailResponse = {}
GetChartsSortDetailResponse.__index = GetChartsSortDetailResponse

function GetChartsSortDetailResponse.new(data)
	return setmetatable({
		page_entries = if data == nil or data.page_entries == nil then {} else data.page_entries,
		hydration_data = if data == nil or data.hydration_data == nil then nil else data.hydration_data,
		templates = if data == nil or data.templates == nil then {} else data.templates,
		next_content_page_token = (data == nil or data.next_content_page_token == nil) and ""
			or data.next_content_page_token,
		localized_literals = if data == nil or data.localized_literals == nil then {} else data.localized_literals,
	}, GetChartsSortDetailResponse)
end

function GetChartsSortDetailResponse:encode(): buffer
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

	if self.next_content_page_token ~= nil and self.next_content_page_token ~= "" then
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.next_content_page_token)
	end

	if self.localized_literals ~= nil and next(self.localized_literals) ~= nil then
		for k, localized_literal in self.localized_literals do
			local buf = buffer.create(0)

			local v3, v4 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeString(v3, v4, k)
			v3, v4 = proto.writeTag(v3, v4, 2, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeString(v3, v4, localized_literal)
			source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v3, v4)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function GetChartsSortDetailResponse.decode(buf: buffer)
	local getChartsSortDetailResponse = GetChartsSortDetailResponse.new()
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
					getChartsSortDetailResponse.page_entries,
					page_entry_content.UniversalPageEntry.decode(buf2)
				)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getChartsSortDetailResponse.hydration_data = hydration_content.HydrationContent.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.GetChartsSortDetailResponse_TemplatesEntry.decode(buf2)

				local templateEntry = template_entry.TemplateEntry.new()

				getChartsSortDetailResponse.templates[decoded.key or ""] = decoded.value or templateEntry
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getChartsSortDetailResponse.next_content_page_token = buffer.tostring(buf2)
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.GetChartsSortDetailResponse_LocalizedLiteralsEntry.decode(buf2)

				getChartsSortDetailResponse.localized_literals[decoded.key or ""] = decoded.value or ""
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

	return getChartsSortDetailResponse
end

function GetChartsSortDetailResponse:jsonEncode()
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

	if self.next_content_page_token ~= nil and self.next_content_page_token ~= "" then
		v2.nextContentPageToken = self.next_content_page_token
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

function GetChartsSortDetailResponse:jsonDecode()
	local getChartsSortDetailResponse = GetChartsSortDetailResponse.new()

	if self.page_entries ~= nil then
		local page_entries = {}
		for _, page_entry in self.page_entries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(page_entry)
			)
		end

		getChartsSortDetailResponse.page_entries = page_entries
	end

	if self.pageEntries ~= nil then
		local page_entries = {}
		for _, pageEntry in self.pageEntries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(pageEntry)
			)
		end

		getChartsSortDetailResponse.page_entries = page_entries
	end

	if self.hydration_data ~= nil then
		getChartsSortDetailResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydration_data
		)
	end

	if self.hydrationData ~= nil then
		getChartsSortDetailResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydrationData
		)
	end

	if self.templates ~= nil then
		local templates = {}
		for k, template in self.templates do
			templates[k] = template_entry.TemplateEntry.jsonDecode(template)
		end

		getChartsSortDetailResponse.templates = templates
	end

	if self.next_content_page_token ~= nil then
		getChartsSortDetailResponse.next_content_page_token = self.next_content_page_token
	end

	if self.nextContentPageToken ~= nil then
		getChartsSortDetailResponse.next_content_page_token = self.nextContentPageToken
	end

	if self.localized_literals ~= nil then
		local localized_literals = {}
		for k, localized_literal in self.localized_literals do
			localized_literals[k] = localized_literal
		end

		getChartsSortDetailResponse.localized_literals = localized_literals
	end

	if self.localizedLiterals ~= nil then
		local localized_literals = {}
		for k, localizedLiteral in self.localizedLiterals do
			localized_literals[k] = localizedLiteral
		end

		getChartsSortDetailResponse.localized_literals = localized_literals
	end

	return getChartsSortDetailResponse
end

GetChartsSortDetailResponse.descriptor = {
	name = "GetChartsSortDetailResponse",
	fullName = "roblox.apppageplatform.charts.v1beta1.GetChartsSortDetailResponse",
}

v.GetChartsSortDetailResponse = GetChartsSortDetailResponse

typeRegistry.default:register(v.GetChartsSortDetailResponse)

local GetChartsSortDetailResponse_TemplatesEntry = {}
GetChartsSortDetailResponse_TemplatesEntry.__index = GetChartsSortDetailResponse_TemplatesEntry

function GetChartsSortDetailResponse_TemplatesEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, GetChartsSortDetailResponse_TemplatesEntry)
end

function GetChartsSortDetailResponse_TemplatesEntry:encode(): buffer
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

function GetChartsSortDetailResponse_TemplatesEntry.decode(buf: buffer)
	local getChartsSortDetailResponse_TemplatesEntry = GetChartsSortDetailResponse_TemplatesEntry.new()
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
				getChartsSortDetailResponse_TemplatesEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getChartsSortDetailResponse_TemplatesEntry.value = template_entry.TemplateEntry.decode(buf2)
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

	return getChartsSortDetailResponse_TemplatesEntry
end

function GetChartsSortDetailResponse_TemplatesEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function GetChartsSortDetailResponse_TemplatesEntry:jsonDecode()
	local getChartsSortDetailResponse_TemplatesEntry = GetChartsSortDetailResponse_TemplatesEntry.new()

	if self.key ~= nil then
		getChartsSortDetailResponse_TemplatesEntry.key = self.key
	end

	if self.value ~= nil then
		getChartsSortDetailResponse_TemplatesEntry.value = template_entry.TemplateEntry.jsonDecode(self.value)
	end

	return getChartsSortDetailResponse_TemplatesEntry
end

GetChartsSortDetailResponse_TemplatesEntry.descriptor = {
	name = "GetChartsSortDetailResponse_TemplatesEntry",
	fullName = "roblox.apppageplatform.charts.v1beta1.TemplatesEntry",
}

v.GetChartsSortDetailResponse_TemplatesEntry = GetChartsSortDetailResponse_TemplatesEntry

typeRegistry.default:register(v.GetChartsSortDetailResponse_TemplatesEntry)

local GetChartsSortDetailResponse_LocalizedLiteralsEntry = {}
GetChartsSortDetailResponse_LocalizedLiteralsEntry.__index = GetChartsSortDetailResponse_LocalizedLiteralsEntry

function GetChartsSortDetailResponse_LocalizedLiteralsEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, GetChartsSortDetailResponse_LocalizedLiteralsEntry)
end

function GetChartsSortDetailResponse_LocalizedLiteralsEntry:encode(): buffer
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

function GetChartsSortDetailResponse_LocalizedLiteralsEntry.decode(buf: buffer)
	local getChartsSortDetailResponse_LocalizedLiteralsEntry = GetChartsSortDetailResponse_LocalizedLiteralsEntry.new()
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
				getChartsSortDetailResponse_LocalizedLiteralsEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getChartsSortDetailResponse_LocalizedLiteralsEntry.value = buffer.tostring(buf2)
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

	return getChartsSortDetailResponse_LocalizedLiteralsEntry
end

function GetChartsSortDetailResponse_LocalizedLiteralsEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function GetChartsSortDetailResponse_LocalizedLiteralsEntry:jsonDecode()
	local getChartsSortDetailResponse_LocalizedLiteralsEntry = GetChartsSortDetailResponse_LocalizedLiteralsEntry.new()

	if self.key ~= nil then
		getChartsSortDetailResponse_LocalizedLiteralsEntry.key = self.key
	end

	if self.value ~= nil then
		getChartsSortDetailResponse_LocalizedLiteralsEntry.value = self.value
	end

	return getChartsSortDetailResponse_LocalizedLiteralsEntry
end

GetChartsSortDetailResponse_LocalizedLiteralsEntry.descriptor = {
	name = "GetChartsSortDetailResponse_LocalizedLiteralsEntry",
	fullName = "roblox.apppageplatform.charts.v1beta1.LocalizedLiteralsEntry",
}

v.GetChartsSortDetailResponse_LocalizedLiteralsEntry = GetChartsSortDetailResponse_LocalizedLiteralsEntry

typeRegistry.default:register(v.GetChartsSortDetailResponse_LocalizedLiteralsEntry)

return {
	GetChartsPageRequest = v.GetChartsPageRequest,
	CollectionLayoutInfo = v.CollectionLayoutInfo,
	GetChartsPageResponse = v.GetChartsPageResponse,
	GetChartsSortDetailRequest = v.GetChartsSortDetailRequest,
	GetChartsSortDetailResponse = v.GetChartsSortDetailResponse,
}