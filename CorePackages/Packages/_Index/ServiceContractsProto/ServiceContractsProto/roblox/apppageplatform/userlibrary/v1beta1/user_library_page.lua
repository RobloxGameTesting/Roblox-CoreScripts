local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local client_capabilities = require(script.Parent.Parent.Parent.shared.v1beta1.client_capabilities)

local hydration_content = require(script.Parent.Parent.Parent.shared.v1beta1.hydration_content)

local page_entry_content = require(script.Parent.Parent.Parent.shared.v1beta1.page_entry_content)

local template_entry = require(script.Parent.Parent.Parent.shared.v1beta1.template_entry)

local LibraryPageRequest = {}
LibraryPageRequest.__index = LibraryPageRequest

function LibraryPageRequest.new(data)
	return setmetatable({
		view =
			if data == nil or data.view == nil then assert(v.View.fromNumber(0), "Enum has no 0 default") else data.view,
		cursor = (data == nil or data.cursor == nil) and "" or data.cursor,
		page_size = if data == nil or data.page_size == nil then 0 else data.page_size,
		config_key = (data == nil or data.config_key == nil) and "" or data.config_key,
		surface_key = (data == nil or data.surface_key == nil) and "" or data.surface_key,
		cached_roblox_component_to_template_id = if data == nil or data.cached_roblox_component_to_template_id == nil
			then {}
			else data.cached_roblox_component_to_template_id,
		client_capabilities = if data == nil or data.client_capabilities == nil then nil else data.client_capabilities,
		subcategory = if data == nil or data.subcategory == nil then nil else data.subcategory,
		owner_user_id = if data == nil or data.owner_user_id == nil then nil else data.owner_user_id,
		include_navigation = if data == nil or data.include_navigation == nil then nil else data.include_navigation,
	}, LibraryPageRequest)
end

function LibraryPageRequest:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.view ~= nil and (self.view ~= nil and self.view ~= 0 or self.view ~= v.View.fromNumber(0)) then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, v.View.toNumber(self.view))
	end

	if self.cursor ~= nil and self.cursor ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.cursor)
	end

	if self.page_size ~= nil and self.page_size ~= 0 then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.page_size)
	end

	if self.config_key ~= nil and self.config_key ~= "" then
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.config_key)
	end

	if self.surface_key ~= nil and self.surface_key ~= "" then
		source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.surface_key)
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
			source, v2 = proto.writeTag(source, v2, 6, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.client_capabilities ~= nil then
		local buf = self.client_capabilities:encode()
		source, v2 = proto.writeTag(source, v2, 7, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.subcategory ~= nil then
		source, v2 = proto.writeTag(source, v2, 8, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.subcategory)
	end

	if self.owner_user_id ~= nil then
		source, v2 = proto.writeTag(source, v2, 9, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.owner_user_id)
	end

	if self.include_navigation ~= nil then
		source, v2 = proto.writeTag(source, v2, 10, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, if self.include_navigation then 1 else 0)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function LibraryPageRequest.decode(buf: buffer)
	local libraryPageRequest = LibraryPageRequest.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				libraryPageRequest.view = v.View.fromNumber(varIntI32) or varIntI32
			elseif tag == 3 then
				local page_size
				page_size, v2 = proto.readVarIntI32(buf, v2)
				libraryPageRequest.page_size = page_size
			elseif tag == 9 then
				local owner_user_id
				owner_user_id, v2 = proto.readVarIntI64(buf, v2)
				libraryPageRequest.owner_user_id = owner_user_id
			elseif tag == 10 then
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)
				libraryPageRequest.include_navigation = varInt ~= 0
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				libraryPageRequest.cursor = buffer.tostring(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				libraryPageRequest.config_key = buffer.tostring(buf2)
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				libraryPageRequest.surface_key = buffer.tostring(buf2)
			elseif tag == 6 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.LibraryPageRequest_CachedRobloxComponentToTemplateIdEntry.decode(buf2)

				libraryPageRequest.cached_roblox_component_to_template_id[decoded.key or ""] = decoded.value or ""
			elseif tag == 7 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				libraryPageRequest.client_capabilities = client_capabilities.ClientCapabilities.decode(buf2)
			elseif tag == 8 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				libraryPageRequest.subcategory = buffer.tostring(buf2)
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

	return libraryPageRequest
end

function LibraryPageRequest:jsonEncode()
	local v2 = {}

	if self.view ~= nil and (self.view ~= nil and self.view ~= 0 or self.view ~= v.View.fromNumber(0)) then
		v2.view = if typeof(self.view) == "number" then self.view else v.View.toNumber(self.view)
	end

	if self.cursor ~= nil and self.cursor ~= "" then
		v2.cursor = self.cursor
	end

	if self.page_size ~= nil and self.page_size ~= 0 then
		v2.pageSize = self.page_size
	end

	if self.config_key ~= nil and self.config_key ~= "" then
		v2.configKey = self.config_key
	end

	if self.surface_key ~= nil and self.surface_key ~= "" then
		v2.surfaceKey = self.surface_key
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

	if self.subcategory ~= nil then
		v2.subcategory = self.subcategory
	end

	if self.owner_user_id ~= nil then
		v2.ownerUserId = self.owner_user_id
	end

	if self.include_navigation ~= nil then
		v2.includeNavigation = self.include_navigation
	end

	return v2
end

function LibraryPageRequest:jsonDecode()
	local libraryPageRequest = LibraryPageRequest.new()

	if self.view ~= nil then
		if typeof(self.view) == "number" then
			libraryPageRequest.view = v.View.fromNumber(self.view) or self.view
		else
			libraryPageRequest.view = v.View.fromName(self.view) or self.view
		end
	end

	if self.cursor ~= nil then
		libraryPageRequest.cursor = self.cursor
	end

	if self.page_size ~= nil then
		libraryPageRequest.page_size = self.page_size
	end

	if self.pageSize ~= nil then
		libraryPageRequest.page_size = self.pageSize
	end

	if self.config_key ~= nil then
		libraryPageRequest.config_key = self.config_key
	end

	if self.configKey ~= nil then
		libraryPageRequest.config_key = self.configKey
	end

	if self.surface_key ~= nil then
		libraryPageRequest.surface_key = self.surface_key
	end

	if self.surfaceKey ~= nil then
		libraryPageRequest.surface_key = self.surfaceKey
	end

	if self.cached_roblox_component_to_template_id ~= nil then
		local cached_roblox_component_to_template_id = {}
		for k, v2 in self.cached_roblox_component_to_template_id do
			cached_roblox_component_to_template_id[k] = v2
		end

		libraryPageRequest.cached_roblox_component_to_template_id = cached_roblox_component_to_template_id
	end

	if self.cachedRobloxComponentToTemplateId ~= nil then
		local cached_roblox_component_to_template_id = {}
		for k, v2 in self.cachedRobloxComponentToTemplateId do
			cached_roblox_component_to_template_id[k] = v2
		end

		libraryPageRequest.cached_roblox_component_to_template_id = cached_roblox_component_to_template_id
	end

	if self.client_capabilities ~= nil then
		libraryPageRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.client_capabilities
		)
	end

	if self.clientCapabilities ~= nil then
		libraryPageRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.clientCapabilities
		)
	end

	if self.subcategory ~= nil then
		libraryPageRequest.subcategory = self.subcategory
	end

	if self.owner_user_id ~= nil then
		libraryPageRequest.owner_user_id = self.owner_user_id
	end

	if self.ownerUserId ~= nil then
		libraryPageRequest.owner_user_id = self.ownerUserId
	end

	if self.include_navigation ~= nil then
		libraryPageRequest.include_navigation = self.include_navigation
	end

	if self.includeNavigation ~= nil then
		libraryPageRequest.include_navigation = self.includeNavigation
	end

	return libraryPageRequest
end

LibraryPageRequest.descriptor = {
	name = "LibraryPageRequest",
	fullName = "roblox.apppageplatform.userlibrary.v1beta1.LibraryPageRequest",
}

v.LibraryPageRequest = LibraryPageRequest

typeRegistry.default:register(v.LibraryPageRequest)

local LibraryPageRequest_CachedRobloxComponentToTemplateIdEntry = {}
LibraryPageRequest_CachedRobloxComponentToTemplateIdEntry.__index = LibraryPageRequest_CachedRobloxComponentToTemplateIdEntry

function LibraryPageRequest_CachedRobloxComponentToTemplateIdEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, LibraryPageRequest_CachedRobloxComponentToTemplateIdEntry)
end

function LibraryPageRequest_CachedRobloxComponentToTemplateIdEntry:encode(): buffer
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

function LibraryPageRequest_CachedRobloxComponentToTemplateIdEntry.decode(buf: buffer)
	local libraryPageRequest_CachedRobloxComponentToTemplateIdEntry = LibraryPageRequest_CachedRobloxComponentToTemplateIdEntry.new()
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
				libraryPageRequest_CachedRobloxComponentToTemplateIdEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				libraryPageRequest_CachedRobloxComponentToTemplateIdEntry.value = buffer.tostring(buf2)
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

	return libraryPageRequest_CachedRobloxComponentToTemplateIdEntry
end

function LibraryPageRequest_CachedRobloxComponentToTemplateIdEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function LibraryPageRequest_CachedRobloxComponentToTemplateIdEntry:jsonDecode()
	local libraryPageRequest_CachedRobloxComponentToTemplateIdEntry = LibraryPageRequest_CachedRobloxComponentToTemplateIdEntry.new()

	if self.key ~= nil then
		libraryPageRequest_CachedRobloxComponentToTemplateIdEntry.key = self.key
	end

	if self.value ~= nil then
		libraryPageRequest_CachedRobloxComponentToTemplateIdEntry.value = self.value
	end

	return libraryPageRequest_CachedRobloxComponentToTemplateIdEntry
end

LibraryPageRequest_CachedRobloxComponentToTemplateIdEntry.descriptor = {
	name = "LibraryPageRequest_CachedRobloxComponentToTemplateIdEntry",
	fullName = "roblox.apppageplatform.userlibrary.v1beta1.CachedRobloxComponentToTemplateIdEntry",
}

v.LibraryPageRequest_CachedRobloxComponentToTemplateIdEntry = LibraryPageRequest_CachedRobloxComponentToTemplateIdEntry

typeRegistry.default:register(v.LibraryPageRequest_CachedRobloxComponentToTemplateIdEntry)

local CollectionPageRequest = {}
CollectionPageRequest.__index = CollectionPageRequest

function CollectionPageRequest.new(data)
	return setmetatable({
		collection_id = (data == nil or data.collection_id == nil) and "" or data.collection_id,
		view =
			if data == nil or data.view == nil then assert(v.View.fromNumber(0), "Enum has no 0 default") else data.view,
		cursor = (data == nil or data.cursor == nil) and "" or data.cursor,
		page_size = if data == nil or data.page_size == nil then 0 else data.page_size,
		config_key = (data == nil or data.config_key == nil) and "" or data.config_key,
		surface_key = (data == nil or data.surface_key == nil) and "" or data.surface_key,
		cached_roblox_component_to_template_id = if data == nil or data.cached_roblox_component_to_template_id == nil
			then {}
			else data.cached_roblox_component_to_template_id,
		client_capabilities = if data == nil or data.client_capabilities == nil then nil else data.client_capabilities,
	}, CollectionPageRequest)
end

function CollectionPageRequest:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.collection_id ~= nil and self.collection_id ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.collection_id)
	end

	if self.view ~= nil and (self.view ~= nil and self.view ~= 0 or self.view ~= v.View.fromNumber(0)) then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, v.View.toNumber(self.view))
	end

	if self.cursor ~= nil and self.cursor ~= "" then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.cursor)
	end

	if self.page_size ~= nil and self.page_size ~= 0 then
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.page_size)
	end

	if self.config_key ~= nil and self.config_key ~= "" then
		source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.config_key)
	end

	if self.surface_key ~= nil and self.surface_key ~= "" then
		source, v2 = proto.writeTag(source, v2, 6, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.surface_key)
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
			source, v2 = proto.writeTag(source, v2, 7, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.client_capabilities ~= nil then
		local buf = self.client_capabilities:encode()
		source, v2 = proto.writeTag(source, v2, 8, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function CollectionPageRequest.decode(buf: buffer)
	local collectionPageRequest = CollectionPageRequest.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 2 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				collectionPageRequest.view = v.View.fromNumber(varIntI32) or varIntI32
			elseif tag == 4 then
				local page_size
				page_size, v2 = proto.readVarIntI32(buf, v2)
				collectionPageRequest.page_size = page_size
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				collectionPageRequest.collection_id = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				collectionPageRequest.cursor = buffer.tostring(buf2)
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				collectionPageRequest.config_key = buffer.tostring(buf2)
			elseif tag == 6 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				collectionPageRequest.surface_key = buffer.tostring(buf2)
			elseif tag == 7 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.CollectionPageRequest_CachedRobloxComponentToTemplateIdEntry.decode(buf2)

				collectionPageRequest.cached_roblox_component_to_template_id[decoded.key or ""] = decoded.value or ""
			elseif tag == 8 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				collectionPageRequest.client_capabilities = client_capabilities.ClientCapabilities.decode(buf2)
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

	return collectionPageRequest
end

function CollectionPageRequest:jsonEncode()
	local v2 = {}

	if self.collection_id ~= nil and self.collection_id ~= "" then
		v2.collectionId = self.collection_id
	end

	if self.view ~= nil and (self.view ~= nil and self.view ~= 0 or self.view ~= v.View.fromNumber(0)) then
		v2.view = if typeof(self.view) == "number" then self.view else v.View.toNumber(self.view)
	end

	if self.cursor ~= nil and self.cursor ~= "" then
		v2.cursor = self.cursor
	end

	if self.page_size ~= nil and self.page_size ~= 0 then
		v2.pageSize = self.page_size
	end

	if self.config_key ~= nil and self.config_key ~= "" then
		v2.configKey = self.config_key
	end

	if self.surface_key ~= nil and self.surface_key ~= "" then
		v2.surfaceKey = self.surface_key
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

function CollectionPageRequest:jsonDecode()
	local collectionPageRequest = CollectionPageRequest.new()

	if self.collection_id ~= nil then
		collectionPageRequest.collection_id = self.collection_id
	end

	if self.collectionId ~= nil then
		collectionPageRequest.collection_id = self.collectionId
	end

	if self.view ~= nil then
		if typeof(self.view) == "number" then
			collectionPageRequest.view = v.View.fromNumber(self.view) or self.view
		else
			collectionPageRequest.view = v.View.fromName(self.view) or self.view
		end
	end

	if self.cursor ~= nil then
		collectionPageRequest.cursor = self.cursor
	end

	if self.page_size ~= nil then
		collectionPageRequest.page_size = self.page_size
	end

	if self.pageSize ~= nil then
		collectionPageRequest.page_size = self.pageSize
	end

	if self.config_key ~= nil then
		collectionPageRequest.config_key = self.config_key
	end

	if self.configKey ~= nil then
		collectionPageRequest.config_key = self.configKey
	end

	if self.surface_key ~= nil then
		collectionPageRequest.surface_key = self.surface_key
	end

	if self.surfaceKey ~= nil then
		collectionPageRequest.surface_key = self.surfaceKey
	end

	if self.cached_roblox_component_to_template_id ~= nil then
		local cached_roblox_component_to_template_id = {}
		for k, v2 in self.cached_roblox_component_to_template_id do
			cached_roblox_component_to_template_id[k] = v2
		end

		collectionPageRequest.cached_roblox_component_to_template_id = cached_roblox_component_to_template_id
	end

	if self.cachedRobloxComponentToTemplateId ~= nil then
		local cached_roblox_component_to_template_id = {}
		for k, v2 in self.cachedRobloxComponentToTemplateId do
			cached_roblox_component_to_template_id[k] = v2
		end

		collectionPageRequest.cached_roblox_component_to_template_id = cached_roblox_component_to_template_id
	end

	if self.client_capabilities ~= nil then
		collectionPageRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.client_capabilities
		)
	end

	if self.clientCapabilities ~= nil then
		collectionPageRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.clientCapabilities
		)
	end

	return collectionPageRequest
end

CollectionPageRequest.descriptor = {
	name = "CollectionPageRequest",
	fullName = "roblox.apppageplatform.userlibrary.v1beta1.CollectionPageRequest",
}

v.CollectionPageRequest = CollectionPageRequest

typeRegistry.default:register(v.CollectionPageRequest)

local CollectionPageRequest_CachedRobloxComponentToTemplateIdEntry = {}
CollectionPageRequest_CachedRobloxComponentToTemplateIdEntry.__index = CollectionPageRequest_CachedRobloxComponentToTemplateIdEntry

function CollectionPageRequest_CachedRobloxComponentToTemplateIdEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, CollectionPageRequest_CachedRobloxComponentToTemplateIdEntry)
end

function CollectionPageRequest_CachedRobloxComponentToTemplateIdEntry:encode(): buffer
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

function CollectionPageRequest_CachedRobloxComponentToTemplateIdEntry.decode(buf: buffer)
	local collectionPageRequest_CachedRobloxComponentToTemplateIdEntry = CollectionPageRequest_CachedRobloxComponentToTemplateIdEntry.new()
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
				collectionPageRequest_CachedRobloxComponentToTemplateIdEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				collectionPageRequest_CachedRobloxComponentToTemplateIdEntry.value = buffer.tostring(buf2)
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

	return collectionPageRequest_CachedRobloxComponentToTemplateIdEntry
end

function CollectionPageRequest_CachedRobloxComponentToTemplateIdEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function CollectionPageRequest_CachedRobloxComponentToTemplateIdEntry:jsonDecode()
	local collectionPageRequest_CachedRobloxComponentToTemplateIdEntry = CollectionPageRequest_CachedRobloxComponentToTemplateIdEntry.new()

	if self.key ~= nil then
		collectionPageRequest_CachedRobloxComponentToTemplateIdEntry.key = self.key
	end

	if self.value ~= nil then
		collectionPageRequest_CachedRobloxComponentToTemplateIdEntry.value = self.value
	end

	return collectionPageRequest_CachedRobloxComponentToTemplateIdEntry
end

CollectionPageRequest_CachedRobloxComponentToTemplateIdEntry.descriptor = {
	name = "CollectionPageRequest_CachedRobloxComponentToTemplateIdEntry",
	fullName = "roblox.apppageplatform.userlibrary.v1beta1.CachedRobloxComponentToTemplateIdEntry",
}

v.CollectionPageRequest_CachedRobloxComponentToTemplateIdEntry = CollectionPageRequest_CachedRobloxComponentToTemplateIdEntry

typeRegistry.default:register(v.CollectionPageRequest_CachedRobloxComponentToTemplateIdEntry)

local PageResponse = {}
PageResponse.__index = PageResponse

function PageResponse.new(data)
	return setmetatable({
		page_entries = if data == nil or data.page_entries == nil then {} else data.page_entries,
		hydration_data = if data == nil or data.hydration_data == nil then nil else data.hydration_data,
		templates = if data == nil or data.templates == nil then {} else data.templates,
		localized_literals = if data == nil or data.localized_literals == nil then {} else data.localized_literals,
	}, PageResponse)
end

function PageResponse:encode(): buffer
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

function PageResponse.decode(buf: buffer)
	local pageResponse = PageResponse.new()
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
					pageResponse.page_entries,
					page_entry_content.UniversalPageEntry.decode(buf2)
				)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				pageResponse.hydration_data = hydration_content.HydrationContent.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.PageResponse_TemplatesEntry.decode(buf2)

				local templateEntry = template_entry.TemplateEntry.new()

				pageResponse.templates[decoded.key or ""] = decoded.value or templateEntry
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.PageResponse_LocalizedLiteralsEntry.decode(buf2)

				pageResponse.localized_literals[decoded.key or ""] = decoded.value or ""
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

	return pageResponse
end

function PageResponse:jsonEncode()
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

function PageResponse:jsonDecode()
	local pageResponse = PageResponse.new()

	if self.page_entries ~= nil then
		local page_entries = {}
		for _, page_entry in self.page_entries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(page_entry)
			)
		end

		pageResponse.page_entries = page_entries
	end

	if self.pageEntries ~= nil then
		local page_entries = {}
		for _, pageEntry in self.pageEntries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(pageEntry)
			)
		end

		pageResponse.page_entries = page_entries
	end

	if self.hydration_data ~= nil then
		pageResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydration_data
		)
	end

	if self.hydrationData ~= nil then
		pageResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydrationData
		)
	end

	if self.templates ~= nil then
		local templates = {}
		for k, template in self.templates do
			templates[k] = template_entry.TemplateEntry.jsonDecode(template)
		end

		pageResponse.templates = templates
	end

	if self.localized_literals ~= nil then
		local localized_literals = {}
		for k, localized_literal in self.localized_literals do
			localized_literals[k] = localized_literal
		end

		pageResponse.localized_literals = localized_literals
	end

	if self.localizedLiterals ~= nil then
		local localized_literals = {}
		for k, localizedLiteral in self.localizedLiterals do
			localized_literals[k] = localizedLiteral
		end

		pageResponse.localized_literals = localized_literals
	end

	return pageResponse
end

PageResponse.descriptor = {
	name = "PageResponse",
	fullName = "roblox.apppageplatform.userlibrary.v1beta1.PageResponse",
}

v.PageResponse = PageResponse

typeRegistry.default:register(v.PageResponse)

local PageResponse_TemplatesEntry = {}
PageResponse_TemplatesEntry.__index = PageResponse_TemplatesEntry

function PageResponse_TemplatesEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, PageResponse_TemplatesEntry)
end

function PageResponse_TemplatesEntry:encode(): buffer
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

function PageResponse_TemplatesEntry.decode(buf: buffer)
	local pageResponse_TemplatesEntry = PageResponse_TemplatesEntry.new()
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
				pageResponse_TemplatesEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				pageResponse_TemplatesEntry.value = template_entry.TemplateEntry.decode(buf2)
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

	return pageResponse_TemplatesEntry
end

function PageResponse_TemplatesEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function PageResponse_TemplatesEntry:jsonDecode()
	local pageResponse_TemplatesEntry = PageResponse_TemplatesEntry.new()

	if self.key ~= nil then
		pageResponse_TemplatesEntry.key = self.key
	end

	if self.value ~= nil then
		pageResponse_TemplatesEntry.value = template_entry.TemplateEntry.jsonDecode(self.value)
	end

	return pageResponse_TemplatesEntry
end

PageResponse_TemplatesEntry.descriptor = {
	name = "PageResponse_TemplatesEntry",
	fullName = "roblox.apppageplatform.userlibrary.v1beta1.TemplatesEntry",
}

v.PageResponse_TemplatesEntry = PageResponse_TemplatesEntry

typeRegistry.default:register(v.PageResponse_TemplatesEntry)

local PageResponse_LocalizedLiteralsEntry = {}
PageResponse_LocalizedLiteralsEntry.__index = PageResponse_LocalizedLiteralsEntry

function PageResponse_LocalizedLiteralsEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, PageResponse_LocalizedLiteralsEntry)
end

function PageResponse_LocalizedLiteralsEntry:encode(): buffer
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

function PageResponse_LocalizedLiteralsEntry.decode(buf: buffer)
	local pageResponse_LocalizedLiteralsEntry = PageResponse_LocalizedLiteralsEntry.new()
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
				pageResponse_LocalizedLiteralsEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				pageResponse_LocalizedLiteralsEntry.value = buffer.tostring(buf2)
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

	return pageResponse_LocalizedLiteralsEntry
end

function PageResponse_LocalizedLiteralsEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function PageResponse_LocalizedLiteralsEntry:jsonDecode()
	local pageResponse_LocalizedLiteralsEntry = PageResponse_LocalizedLiteralsEntry.new()

	if self.key ~= nil then
		pageResponse_LocalizedLiteralsEntry.key = self.key
	end

	if self.value ~= nil then
		pageResponse_LocalizedLiteralsEntry.value = self.value
	end

	return pageResponse_LocalizedLiteralsEntry
end

PageResponse_LocalizedLiteralsEntry.descriptor = {
	name = "PageResponse_LocalizedLiteralsEntry",
	fullName = "roblox.apppageplatform.userlibrary.v1beta1.LocalizedLiteralsEntry",
}

v.PageResponse_LocalizedLiteralsEntry = PageResponse_LocalizedLiteralsEntry

typeRegistry.default:register(v.PageResponse_LocalizedLiteralsEntry)

v.View = {
	fromNumber = function(value: number): string?
		if value == 0 then
			return "VIEW_INVALID"
		elseif value == 1 then
			return "VIEW_ALL"
		elseif value == 2 then
			return "VIEW_COLLECTIONS"
		elseif value == 3 then
			return "VIEW_GAMES"
		elseif value == 4 then
			return "VIEW_AVATARS"
		elseif value == 5 then
			return "VIEW_AVATAR_ITEMS"
		elseif value == 6 then
			return "VIEW_SONGS"
		end
		return nil
	end,

	toNumber = function(view)
		if view == "VIEW_INVALID" then
			return 0
		elseif view == "VIEW_ALL" then
			return 1
		elseif view == "VIEW_COLLECTIONS" then
			return 2
		elseif view == "VIEW_GAMES" then
			return 3
		elseif view == "VIEW_AVATARS" then
			return 4
		elseif view == "VIEW_AVATAR_ITEMS" then
			return 5
		elseif view == "VIEW_SONGS" then
			return 6
		end
		return view
	end,

	fromName = function(view: string): string?
		if view == "VIEW_INVALID" then
			return "VIEW_INVALID"
		elseif view == "VIEW_ALL" then
			return "VIEW_ALL"
		elseif view == "VIEW_COLLECTIONS" then
			return "VIEW_COLLECTIONS"
		elseif view == "VIEW_GAMES" then
			return "VIEW_GAMES"
		elseif view == "VIEW_AVATARS" then
			return "VIEW_AVATARS"
		elseif view == "VIEW_AVATAR_ITEMS" then
			return "VIEW_AVATAR_ITEMS"
		elseif view == "VIEW_SONGS" then
			return "VIEW_SONGS"
		end
		return nil
	end,
}

return {
	LibraryPageRequest = v.LibraryPageRequest,
	CollectionPageRequest = v.CollectionPageRequest,
	PageResponse = v.PageResponse,
	View = v.View,
}