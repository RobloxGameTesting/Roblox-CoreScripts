local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local hydration_content = require(script.Parent.Parent.Parent.shared.v1beta1.hydration_content)

local template_entry = require(script.Parent.Parent.Parent.shared.v1beta1.template_entry)

local page_entry_content = require(script.Parent.Parent.Parent.shared.v1beta1.page_entry_content)

local client_capabilities = require(script.Parent.Parent.Parent.shared.v1beta1.client_capabilities)

local HomePageRequest = {}
HomePageRequest.__index = HomePageRequest

function HomePageRequest.new(data)
	return setmetatable({
		session_id = (data == nil or data.session_id == nil) and "" or data.session_id,
		topic_ids = if data == nil or data.topic_ids == nil then {} else data.topic_ids,
		contextual_features = if data == nil or data.contextual_features == nil then {} else data.contextual_features,
		cached_roblox_component_to_template_id = if data == nil or data.cached_roblox_component_to_template_id == nil
			then {}
			else data.cached_roblox_component_to_template_id,
		client_capabilities = if data == nil or data.client_capabilities == nil then nil else data.client_capabilities,
		collection_layout = if data == nil or data.collection_layout == nil then nil else data.collection_layout,
	}, HomePageRequest)
end

function HomePageRequest:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.session_id ~= nil and self.session_id ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.session_id)
	end

	if self.topic_ids ~= nil and #self.topic_ids > 0 then
		for _, topic_id in self.topic_ids do
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, topic_id)
		end
	end

	if self.contextual_features ~= nil and next(self.contextual_features) ~= nil then
		for k, contextual_feature in self.contextual_features do
			local buf = buffer.create(0)

			local v3, v4 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeString(v3, v4, k)
			v3, v4 = proto.writeTag(v3, v4, 2, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeString(v3, v4, contextual_feature)
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v3, v4)
		end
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

	if self.client_capabilities ~= nil then
		local buf = self.client_capabilities:encode()
		source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.collection_layout ~= nil then
		local buf = self.collection_layout:encode()
		source, v2 = proto.writeTag(source, v2, 6, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HomePageRequest.decode(buf: buffer)
	local homePageRequest = HomePageRequest.new()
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
				homePageRequest.session_id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				table.insert(homePageRequest.topic_ids, buffer.tostring(buf2))
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HomePageRequest_ContextualFeaturesEntry.decode(buf2)

				homePageRequest.contextual_features[decoded.key or ""] = decoded.value or ""
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HomePageRequest_CachedRobloxComponentToTemplateIdEntry.decode(buf2)

				homePageRequest.cached_roblox_component_to_template_id[decoded.key or ""] = decoded.value or ""
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				homePageRequest.client_capabilities = client_capabilities.ClientCapabilities.decode(buf2)
			elseif tag == 6 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				homePageRequest.collection_layout = v.HomeCollectionLayoutInfo.decode(buf2)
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

	return homePageRequest
end

function HomePageRequest:jsonEncode()
	local v2 = {}

	if self.session_id ~= nil and self.session_id ~= "" then
		v2.sessionId = self.session_id
	end

	if self.topic_ids ~= nil and #self.topic_ids > 0 then
		local topicIds = {}
		for _, topic_id in self.topic_ids do
			table.insert(topicIds, topic_id)
		end
		v2.topicIds = topicIds
	end

	if self.contextual_features ~= nil and next(self.contextual_features) ~= nil then
		local contextualFeatures = {}
		for k, contextual_feature in self.contextual_features do
			contextualFeatures[k] = contextual_feature
		end
		v2.contextualFeatures = contextualFeatures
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

	if self.collection_layout ~= nil then
		v2.collectionLayout = self.collection_layout:jsonEncode()
	end

	return v2
end

function HomePageRequest:jsonDecode()
	local homePageRequest = HomePageRequest.new()

	if self.session_id ~= nil then
		homePageRequest.session_id = self.session_id
	end

	if self.sessionId ~= nil then
		homePageRequest.session_id = self.sessionId
	end

	if self.topic_ids ~= nil then
		local topic_ids = {}
		for _, topic_id in self.topic_ids do
			table.insert(topic_ids, topic_id)
		end

		homePageRequest.topic_ids = topic_ids
	end

	if self.topicIds ~= nil then
		local topic_ids = {}
		for _, topicId in self.topicIds do
			table.insert(topic_ids, topicId)
		end

		homePageRequest.topic_ids = topic_ids
	end

	if self.contextual_features ~= nil then
		local contextual_features = {}
		for k, contextual_feature in self.contextual_features do
			contextual_features[k] = contextual_feature
		end

		homePageRequest.contextual_features = contextual_features
	end

	if self.contextualFeatures ~= nil then
		local contextual_features = {}
		for k, contextualFeature in self.contextualFeatures do
			contextual_features[k] = contextualFeature
		end

		homePageRequest.contextual_features = contextual_features
	end

	if self.cached_roblox_component_to_template_id ~= nil then
		local cached_roblox_component_to_template_id = {}
		for k, v2 in self.cached_roblox_component_to_template_id do
			cached_roblox_component_to_template_id[k] = v2
		end

		homePageRequest.cached_roblox_component_to_template_id = cached_roblox_component_to_template_id
	end

	if self.cachedRobloxComponentToTemplateId ~= nil then
		local cached_roblox_component_to_template_id = {}
		for k, v2 in self.cachedRobloxComponentToTemplateId do
			cached_roblox_component_to_template_id[k] = v2
		end

		homePageRequest.cached_roblox_component_to_template_id = cached_roblox_component_to_template_id
	end

	if self.client_capabilities ~= nil then
		homePageRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.client_capabilities
		)
	end

	if self.clientCapabilities ~= nil then
		homePageRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.clientCapabilities
		)
	end

	if self.collection_layout ~= nil then
		homePageRequest.collection_layout = v.HomeCollectionLayoutInfo.jsonDecode(self.collection_layout)
	end

	if self.collectionLayout ~= nil then
		homePageRequest.collection_layout = v.HomeCollectionLayoutInfo.jsonDecode(self.collectionLayout)
	end

	return homePageRequest
end

HomePageRequest.descriptor = {
	name = "HomePageRequest",
	fullName = "roblox.apppageplatform.home.v1beta1.HomePageRequest",
}

v.HomePageRequest = HomePageRequest

typeRegistry.default:register(v.HomePageRequest)

local HomePageRequest_ContextualFeaturesEntry = {}
HomePageRequest_ContextualFeaturesEntry.__index = HomePageRequest_ContextualFeaturesEntry

function HomePageRequest_ContextualFeaturesEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, HomePageRequest_ContextualFeaturesEntry)
end

function HomePageRequest_ContextualFeaturesEntry:encode(): buffer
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

function HomePageRequest_ContextualFeaturesEntry.decode(buf: buffer)
	local homePageRequest_ContextualFeaturesEntry = HomePageRequest_ContextualFeaturesEntry.new()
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
				homePageRequest_ContextualFeaturesEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				homePageRequest_ContextualFeaturesEntry.value = buffer.tostring(buf2)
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

	return homePageRequest_ContextualFeaturesEntry
end

function HomePageRequest_ContextualFeaturesEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function HomePageRequest_ContextualFeaturesEntry:jsonDecode()
	local homePageRequest_ContextualFeaturesEntry = HomePageRequest_ContextualFeaturesEntry.new()

	if self.key ~= nil then
		homePageRequest_ContextualFeaturesEntry.key = self.key
	end

	if self.value ~= nil then
		homePageRequest_ContextualFeaturesEntry.value = self.value
	end

	return homePageRequest_ContextualFeaturesEntry
end

HomePageRequest_ContextualFeaturesEntry.descriptor = {
	name = "HomePageRequest_ContextualFeaturesEntry",
	fullName = "roblox.apppageplatform.home.v1beta1.ContextualFeaturesEntry",
}

v.HomePageRequest_ContextualFeaturesEntry = HomePageRequest_ContextualFeaturesEntry

typeRegistry.default:register(v.HomePageRequest_ContextualFeaturesEntry)

local HomePageRequest_CachedRobloxComponentToTemplateIdEntry = {}
HomePageRequest_CachedRobloxComponentToTemplateIdEntry.__index = HomePageRequest_CachedRobloxComponentToTemplateIdEntry

function HomePageRequest_CachedRobloxComponentToTemplateIdEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, HomePageRequest_CachedRobloxComponentToTemplateIdEntry)
end

function HomePageRequest_CachedRobloxComponentToTemplateIdEntry:encode(): buffer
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

function HomePageRequest_CachedRobloxComponentToTemplateIdEntry.decode(buf: buffer)
	local homePageRequest_CachedRobloxComponentToTemplateIdEntry = HomePageRequest_CachedRobloxComponentToTemplateIdEntry.new()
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
				homePageRequest_CachedRobloxComponentToTemplateIdEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				homePageRequest_CachedRobloxComponentToTemplateIdEntry.value = buffer.tostring(buf2)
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

	return homePageRequest_CachedRobloxComponentToTemplateIdEntry
end

function HomePageRequest_CachedRobloxComponentToTemplateIdEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function HomePageRequest_CachedRobloxComponentToTemplateIdEntry:jsonDecode()
	local homePageRequest_CachedRobloxComponentToTemplateIdEntry = HomePageRequest_CachedRobloxComponentToTemplateIdEntry.new()

	if self.key ~= nil then
		homePageRequest_CachedRobloxComponentToTemplateIdEntry.key = self.key
	end

	if self.value ~= nil then
		homePageRequest_CachedRobloxComponentToTemplateIdEntry.value = self.value
	end

	return homePageRequest_CachedRobloxComponentToTemplateIdEntry
end

HomePageRequest_CachedRobloxComponentToTemplateIdEntry.descriptor = {
	name = "HomePageRequest_CachedRobloxComponentToTemplateIdEntry",
	fullName = "roblox.apppageplatform.home.v1beta1.CachedRobloxComponentToTemplateIdEntry",
}

v.HomePageRequest_CachedRobloxComponentToTemplateIdEntry = HomePageRequest_CachedRobloxComponentToTemplateIdEntry

typeRegistry.default:register(v.HomePageRequest_CachedRobloxComponentToTemplateIdEntry)

local HomeCollectionLayoutInfo = {}
HomeCollectionLayoutInfo.__index = HomeCollectionLayoutInfo

function HomeCollectionLayoutInfo.new(p)
	return setmetatable({
		items_per_row = if p == nil or p.items_per_row == nil then {} else p.items_per_row,
		rows_above_fold = if p == nil or p.rows_above_fold == nil then 0 else p.rows_above_fold,
	}, HomeCollectionLayoutInfo)
end

function HomeCollectionLayoutInfo:encode(): buffer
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

function HomeCollectionLayoutInfo.decode(buf: buffer)
	local homeCollectionLayoutInfo = HomeCollectionLayoutInfo.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 2 then
				local rows_above_fold
				rows_above_fold, v2 = proto.readVarIntI32(buf, v2)
				homeCollectionLayoutInfo.rows_above_fold = rows_above_fold
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HomeCollectionLayoutInfo_ItemsPerRowEntry.decode(buf2)

				homeCollectionLayoutInfo.items_per_row[decoded.key or ""] = decoded.value or 0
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

	return homeCollectionLayoutInfo
end

function HomeCollectionLayoutInfo:jsonEncode()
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

function HomeCollectionLayoutInfo:jsonDecode()
	local homeCollectionLayoutInfo = HomeCollectionLayoutInfo.new()

	if self.items_per_row ~= nil then
		local items_per_row = {}
		for k, v2 in self.items_per_row do
			items_per_row[k] = v2
		end

		homeCollectionLayoutInfo.items_per_row = items_per_row
	end

	if self.itemsPerRow ~= nil then
		local items_per_row = {}
		for k, v2 in self.itemsPerRow do
			items_per_row[k] = v2
		end

		homeCollectionLayoutInfo.items_per_row = items_per_row
	end

	if self.rows_above_fold ~= nil then
		homeCollectionLayoutInfo.rows_above_fold = self.rows_above_fold
	end

	if self.rowsAboveFold ~= nil then
		homeCollectionLayoutInfo.rows_above_fold = self.rowsAboveFold
	end

	return homeCollectionLayoutInfo
end

HomeCollectionLayoutInfo.descriptor = {
	name = "HomeCollectionLayoutInfo",
	fullName = "roblox.apppageplatform.home.v1beta1.HomeCollectionLayoutInfo",
}

v.HomeCollectionLayoutInfo = HomeCollectionLayoutInfo

typeRegistry.default:register(v.HomeCollectionLayoutInfo)

local HomeCollectionLayoutInfo_ItemsPerRowEntry = {}
HomeCollectionLayoutInfo_ItemsPerRowEntry.__index = HomeCollectionLayoutInfo_ItemsPerRowEntry

function HomeCollectionLayoutInfo_ItemsPerRowEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then 0 else p.value,
	}, HomeCollectionLayoutInfo_ItemsPerRowEntry)
end

function HomeCollectionLayoutInfo_ItemsPerRowEntry:encode(): buffer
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

function HomeCollectionLayoutInfo_ItemsPerRowEntry.decode(buf: buffer)
	local homeCollectionLayoutInfo_ItemsPerRowEntry = HomeCollectionLayoutInfo_ItemsPerRowEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 2 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				homeCollectionLayoutInfo_ItemsPerRowEntry.value = varIntI32
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				homeCollectionLayoutInfo_ItemsPerRowEntry.key = buffer.tostring(buf2)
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

	return homeCollectionLayoutInfo_ItemsPerRowEntry
end

function HomeCollectionLayoutInfo_ItemsPerRowEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= 0 then
		v2.value = self.value
	end

	return v2
end

function HomeCollectionLayoutInfo_ItemsPerRowEntry:jsonDecode()
	local homeCollectionLayoutInfo_ItemsPerRowEntry = HomeCollectionLayoutInfo_ItemsPerRowEntry.new()

	if self.key ~= nil then
		homeCollectionLayoutInfo_ItemsPerRowEntry.key = self.key
	end

	if self.value ~= nil then
		homeCollectionLayoutInfo_ItemsPerRowEntry.value = self.value
	end

	return homeCollectionLayoutInfo_ItemsPerRowEntry
end

HomeCollectionLayoutInfo_ItemsPerRowEntry.descriptor = {
	name = "HomeCollectionLayoutInfo_ItemsPerRowEntry",
	fullName = "roblox.apppageplatform.home.v1beta1.ItemsPerRowEntry",
}

v.HomeCollectionLayoutInfo_ItemsPerRowEntry = HomeCollectionLayoutInfo_ItemsPerRowEntry

typeRegistry.default:register(v.HomeCollectionLayoutInfo_ItemsPerRowEntry)

local HomePageResponse = {}
HomePageResponse.__index = HomePageResponse

function HomePageResponse.new(data)
	return setmetatable({
		page_entries = if data == nil or data.page_entries == nil then {} else data.page_entries,
		hydration_data = if data == nil or data.hydration_data == nil then nil else data.hydration_data,
		templates = if data == nil or data.templates == nil then {} else data.templates,
		localized_literals = if data == nil or data.localized_literals == nil then {} else data.localized_literals,
		request_id = (data == nil or data.request_id == nil) and "" or data.request_id,
	}, HomePageResponse)
end

function HomePageResponse:encode(): buffer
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

	if self.request_id ~= nil and self.request_id ~= "" then
		source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.request_id)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HomePageResponse.decode(buf: buffer)
	local homePageResponse = HomePageResponse.new()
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
					homePageResponse.page_entries,
					page_entry_content.UniversalPageEntry.decode(buf2)
				)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				homePageResponse.hydration_data = hydration_content.HydrationContent.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HomePageResponse_TemplatesEntry.decode(buf2)

				local templateEntry = template_entry.TemplateEntry.new()

				homePageResponse.templates[decoded.key or ""] = decoded.value or templateEntry
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HomePageResponse_LocalizedLiteralsEntry.decode(buf2)

				homePageResponse.localized_literals[decoded.key or ""] = decoded.value or ""
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				homePageResponse.request_id = buffer.tostring(buf2)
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

	return homePageResponse
end

function HomePageResponse:jsonEncode()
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

	if self.request_id ~= nil and self.request_id ~= "" then
		v2.requestId = self.request_id
	end

	return v2
end

function HomePageResponse:jsonDecode()
	local homePageResponse = HomePageResponse.new()

	if self.page_entries ~= nil then
		local page_entries = {}
		for _, page_entry in self.page_entries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(page_entry)
			)
		end

		homePageResponse.page_entries = page_entries
	end

	if self.pageEntries ~= nil then
		local page_entries = {}
		for _, pageEntry in self.pageEntries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(pageEntry)
			)
		end

		homePageResponse.page_entries = page_entries
	end

	if self.hydration_data ~= nil then
		homePageResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydration_data
		)
	end

	if self.hydrationData ~= nil then
		homePageResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydrationData
		)
	end

	if self.templates ~= nil then
		local templates = {}
		for k, template in self.templates do
			templates[k] = template_entry.TemplateEntry.jsonDecode(template)
		end

		homePageResponse.templates = templates
	end

	if self.localized_literals ~= nil then
		local localized_literals = {}
		for k, localized_literal in self.localized_literals do
			localized_literals[k] = localized_literal
		end

		homePageResponse.localized_literals = localized_literals
	end

	if self.localizedLiterals ~= nil then
		local localized_literals = {}
		for k, localizedLiteral in self.localizedLiterals do
			localized_literals[k] = localizedLiteral
		end

		homePageResponse.localized_literals = localized_literals
	end

	if self.request_id ~= nil then
		homePageResponse.request_id = self.request_id
	end

	if self.requestId ~= nil then
		homePageResponse.request_id = self.requestId
	end

	return homePageResponse
end

HomePageResponse.descriptor = {
	name = "HomePageResponse",
	fullName = "roblox.apppageplatform.home.v1beta1.HomePageResponse",
}

v.HomePageResponse = HomePageResponse

typeRegistry.default:register(v.HomePageResponse)

local HomePageResponse_TemplatesEntry = {}
HomePageResponse_TemplatesEntry.__index = HomePageResponse_TemplatesEntry

function HomePageResponse_TemplatesEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HomePageResponse_TemplatesEntry)
end

function HomePageResponse_TemplatesEntry:encode(): buffer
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

function HomePageResponse_TemplatesEntry.decode(buf: buffer)
	local homePageResponse_TemplatesEntry = HomePageResponse_TemplatesEntry.new()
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
				homePageResponse_TemplatesEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				homePageResponse_TemplatesEntry.value = template_entry.TemplateEntry.decode(buf2)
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

	return homePageResponse_TemplatesEntry
end

function HomePageResponse_TemplatesEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HomePageResponse_TemplatesEntry:jsonDecode()
	local homePageResponse_TemplatesEntry = HomePageResponse_TemplatesEntry.new()

	if self.key ~= nil then
		homePageResponse_TemplatesEntry.key = self.key
	end

	if self.value ~= nil then
		homePageResponse_TemplatesEntry.value = template_entry.TemplateEntry.jsonDecode(self.value)
	end

	return homePageResponse_TemplatesEntry
end

HomePageResponse_TemplatesEntry.descriptor = {
	name = "HomePageResponse_TemplatesEntry",
	fullName = "roblox.apppageplatform.home.v1beta1.TemplatesEntry",
}

v.HomePageResponse_TemplatesEntry = HomePageResponse_TemplatesEntry

typeRegistry.default:register(v.HomePageResponse_TemplatesEntry)

local HomePageResponse_LocalizedLiteralsEntry = {}
HomePageResponse_LocalizedLiteralsEntry.__index = HomePageResponse_LocalizedLiteralsEntry

function HomePageResponse_LocalizedLiteralsEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, HomePageResponse_LocalizedLiteralsEntry)
end

function HomePageResponse_LocalizedLiteralsEntry:encode(): buffer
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

function HomePageResponse_LocalizedLiteralsEntry.decode(buf: buffer)
	local homePageResponse_LocalizedLiteralsEntry = HomePageResponse_LocalizedLiteralsEntry.new()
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
				homePageResponse_LocalizedLiteralsEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				homePageResponse_LocalizedLiteralsEntry.value = buffer.tostring(buf2)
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

	return homePageResponse_LocalizedLiteralsEntry
end

function HomePageResponse_LocalizedLiteralsEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function HomePageResponse_LocalizedLiteralsEntry:jsonDecode()
	local homePageResponse_LocalizedLiteralsEntry = HomePageResponse_LocalizedLiteralsEntry.new()

	if self.key ~= nil then
		homePageResponse_LocalizedLiteralsEntry.key = self.key
	end

	if self.value ~= nil then
		homePageResponse_LocalizedLiteralsEntry.value = self.value
	end

	return homePageResponse_LocalizedLiteralsEntry
end

HomePageResponse_LocalizedLiteralsEntry.descriptor = {
	name = "HomePageResponse_LocalizedLiteralsEntry",
	fullName = "roblox.apppageplatform.home.v1beta1.LocalizedLiteralsEntry",
}

v.HomePageResponse_LocalizedLiteralsEntry = HomePageResponse_LocalizedLiteralsEntry

typeRegistry.default:register(v.HomePageResponse_LocalizedLiteralsEntry)

return {
	HomePageRequest = v.HomePageRequest,
	HomeCollectionLayoutInfo = v.HomeCollectionLayoutInfo,
	HomePageResponse = v.HomePageResponse,
}