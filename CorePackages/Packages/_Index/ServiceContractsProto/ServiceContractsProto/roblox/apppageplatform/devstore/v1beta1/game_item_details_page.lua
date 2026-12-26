local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local client_capabilities = require(script.Parent.Parent.Parent.shared.v1beta1.client_capabilities)

local hydration_content = require(script.Parent.Parent.Parent.shared.v1beta1.hydration_content)

local template_entry = require(script.Parent.Parent.Parent.shared.v1beta1.template_entry)

local page_entry_content = require(script.Parent.Parent.Parent.shared.v1beta1.page_entry_content)

local GameItemDetailsPageRequest = {}
GameItemDetailsPageRequest.__index = GameItemDetailsPageRequest

function GameItemDetailsPageRequest.new(data)
	return setmetatable({
		item_id = (data == nil or data.item_id == nil) and "" or data.item_id,
		item_type = if data == nil or data.item_type == nil
			then assert(v.GameItemType.fromNumber(0), "Enum has no 0 default")
			else data.item_type,
		universe_id = if data == nil or data.universe_id == nil then 0 else data.universe_id,
		client_capabilities = if data == nil or data.client_capabilities == nil then nil else data.client_capabilities,
	}, GameItemDetailsPageRequest)
end

function GameItemDetailsPageRequest:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.item_id ~= nil and self.item_id ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.item_id)
	end

	if
		self.item_type ~= nil
		and (self.item_type ~= nil and self.item_type ~= 0 or self.item_type ~= v.GameItemType.fromNumber(0))
	then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, v.GameItemType.toNumber(self.item_type))
	end

	if self.universe_id ~= nil and self.universe_id ~= 0 then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.universe_id)
	end

	if self.client_capabilities ~= nil then
		local buf = self.client_capabilities:encode()
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function GameItemDetailsPageRequest.decode(buf: buffer)
	local gameItemDetailsPageRequest = GameItemDetailsPageRequest.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 2 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				gameItemDetailsPageRequest.item_type = v.GameItemType.fromNumber(varIntI32) or varIntI32
			elseif tag == 3 then
				local universe_id
				universe_id, v2 = proto.readVarIntI64(buf, v2)
				gameItemDetailsPageRequest.universe_id = universe_id
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				gameItemDetailsPageRequest.item_id = buffer.tostring(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				gameItemDetailsPageRequest.client_capabilities = client_capabilities.ClientCapabilities.decode(buf2)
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

	return gameItemDetailsPageRequest
end

function GameItemDetailsPageRequest:jsonEncode()
	local v2 = {}

	if self.item_id ~= nil and self.item_id ~= "" then
		v2.itemId = self.item_id
	end

	if
		self.item_type ~= nil
		and (self.item_type ~= nil and self.item_type ~= 0 or self.item_type ~= v.GameItemType.fromNumber(0))
	then
		if typeof(self.item_type) == "number" then
			v2.itemType = self.item_type
		else
			v2.itemType = v.GameItemType.toNumber(self.item_type)
		end
	end

	if self.universe_id ~= nil and self.universe_id ~= 0 then
		v2.universeId = self.universe_id
	end

	if self.client_capabilities ~= nil then
		v2.clientCapabilities = self.client_capabilities:jsonEncode()
	end

	return v2
end

function GameItemDetailsPageRequest:jsonDecode()
	local gameItemDetailsPageRequest = GameItemDetailsPageRequest.new()

	if self.item_id ~= nil then
		gameItemDetailsPageRequest.item_id = self.item_id
	end

	if self.itemId ~= nil then
		gameItemDetailsPageRequest.item_id = self.itemId
	end

	if self.item_type ~= nil then
		if typeof(self.item_type) == "number" then
			gameItemDetailsPageRequest.item_type = v.GameItemType.fromNumber(self.item_type) or self.item_type
		else
			gameItemDetailsPageRequest.item_type = v.GameItemType.fromName(self.item_type) or self.item_type
		end
	end

	if self.itemType ~= nil then
		if typeof(self.itemType) == "number" then
			gameItemDetailsPageRequest.item_type = v.GameItemType.fromNumber(self.itemType) or self.itemType
		else
			gameItemDetailsPageRequest.item_type = v.GameItemType.fromName(self.itemType) or self.itemType
		end
	end

	if self.universe_id ~= nil then
		gameItemDetailsPageRequest.universe_id = self.universe_id
	end

	if self.universeId ~= nil then
		gameItemDetailsPageRequest.universe_id = self.universeId
	end

	if self.client_capabilities ~= nil then
		gameItemDetailsPageRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.client_capabilities
		)
	end

	if self.clientCapabilities ~= nil then
		gameItemDetailsPageRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.clientCapabilities
		)
	end

	return gameItemDetailsPageRequest
end

GameItemDetailsPageRequest.descriptor = {
	name = "GameItemDetailsPageRequest",
	fullName = "roblox.apppageplatform.devstore.v1beta1.GameItemDetailsPageRequest",
}

v.GameItemDetailsPageRequest = GameItemDetailsPageRequest

typeRegistry.default:register(v.GameItemDetailsPageRequest)

local GameItemDetailsPageResponse = {}
GameItemDetailsPageResponse.__index = GameItemDetailsPageResponse

function GameItemDetailsPageResponse.new(data)
	return setmetatable({
		page_entries = if data == nil or data.page_entries == nil then {} else data.page_entries,
		hydration_data = if data == nil or data.hydration_data == nil then nil else data.hydration_data,
		templates = if data == nil or data.templates == nil then {} else data.templates,
		localized_literals = if data == nil or data.localized_literals == nil then {} else data.localized_literals,
	}, GameItemDetailsPageResponse)
end

function GameItemDetailsPageResponse:encode(): buffer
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

function GameItemDetailsPageResponse.decode(buf: buffer)
	local gameItemDetailsPageResponse = GameItemDetailsPageResponse.new()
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
					gameItemDetailsPageResponse.page_entries,
					page_entry_content.UniversalPageEntry.decode(buf2)
				)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				gameItemDetailsPageResponse.hydration_data = hydration_content.HydrationContent.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.GameItemDetailsPageResponse_TemplatesEntry.decode(buf2)

				local templateEntry = template_entry.TemplateEntry.new()

				gameItemDetailsPageResponse.templates[decoded.key or ""] = decoded.value or templateEntry
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.GameItemDetailsPageResponse_LocalizedLiteralsEntry.decode(buf2)

				gameItemDetailsPageResponse.localized_literals[decoded.key or ""] = decoded.value or ""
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

	return gameItemDetailsPageResponse
end

function GameItemDetailsPageResponse:jsonEncode()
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

function GameItemDetailsPageResponse:jsonDecode()
	local gameItemDetailsPageResponse = GameItemDetailsPageResponse.new()

	if self.page_entries ~= nil then
		local page_entries = {}
		for _, page_entry in self.page_entries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(page_entry)
			)
		end

		gameItemDetailsPageResponse.page_entries = page_entries
	end

	if self.pageEntries ~= nil then
		local page_entries = {}
		for _, pageEntry in self.pageEntries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(pageEntry)
			)
		end

		gameItemDetailsPageResponse.page_entries = page_entries
	end

	if self.hydration_data ~= nil then
		gameItemDetailsPageResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydration_data
		)
	end

	if self.hydrationData ~= nil then
		gameItemDetailsPageResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydrationData
		)
	end

	if self.templates ~= nil then
		local templates = {}
		for k, template in self.templates do
			templates[k] = template_entry.TemplateEntry.jsonDecode(template)
		end

		gameItemDetailsPageResponse.templates = templates
	end

	if self.localized_literals ~= nil then
		local localized_literals = {}
		for k, localized_literal in self.localized_literals do
			localized_literals[k] = localized_literal
		end

		gameItemDetailsPageResponse.localized_literals = localized_literals
	end

	if self.localizedLiterals ~= nil then
		local localized_literals = {}
		for k, localizedLiteral in self.localizedLiterals do
			localized_literals[k] = localizedLiteral
		end

		gameItemDetailsPageResponse.localized_literals = localized_literals
	end

	return gameItemDetailsPageResponse
end

GameItemDetailsPageResponse.descriptor = {
	name = "GameItemDetailsPageResponse",
	fullName = "roblox.apppageplatform.devstore.v1beta1.GameItemDetailsPageResponse",
}

v.GameItemDetailsPageResponse = GameItemDetailsPageResponse

typeRegistry.default:register(v.GameItemDetailsPageResponse)

local GameItemDetailsPageResponse_TemplatesEntry = {}
GameItemDetailsPageResponse_TemplatesEntry.__index = GameItemDetailsPageResponse_TemplatesEntry

function GameItemDetailsPageResponse_TemplatesEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, GameItemDetailsPageResponse_TemplatesEntry)
end

function GameItemDetailsPageResponse_TemplatesEntry:encode(): buffer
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

function GameItemDetailsPageResponse_TemplatesEntry.decode(buf: buffer)
	local gameItemDetailsPageResponse_TemplatesEntry = GameItemDetailsPageResponse_TemplatesEntry.new()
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
				gameItemDetailsPageResponse_TemplatesEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				gameItemDetailsPageResponse_TemplatesEntry.value = template_entry.TemplateEntry.decode(buf2)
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

	return gameItemDetailsPageResponse_TemplatesEntry
end

function GameItemDetailsPageResponse_TemplatesEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function GameItemDetailsPageResponse_TemplatesEntry:jsonDecode()
	local gameItemDetailsPageResponse_TemplatesEntry = GameItemDetailsPageResponse_TemplatesEntry.new()

	if self.key ~= nil then
		gameItemDetailsPageResponse_TemplatesEntry.key = self.key
	end

	if self.value ~= nil then
		gameItemDetailsPageResponse_TemplatesEntry.value = template_entry.TemplateEntry.jsonDecode(self.value)
	end

	return gameItemDetailsPageResponse_TemplatesEntry
end

GameItemDetailsPageResponse_TemplatesEntry.descriptor = {
	name = "GameItemDetailsPageResponse_TemplatesEntry",
	fullName = "roblox.apppageplatform.devstore.v1beta1.TemplatesEntry",
}

v.GameItemDetailsPageResponse_TemplatesEntry = GameItemDetailsPageResponse_TemplatesEntry

typeRegistry.default:register(v.GameItemDetailsPageResponse_TemplatesEntry)

local GameItemDetailsPageResponse_LocalizedLiteralsEntry = {}
GameItemDetailsPageResponse_LocalizedLiteralsEntry.__index = GameItemDetailsPageResponse_LocalizedLiteralsEntry

function GameItemDetailsPageResponse_LocalizedLiteralsEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, GameItemDetailsPageResponse_LocalizedLiteralsEntry)
end

function GameItemDetailsPageResponse_LocalizedLiteralsEntry:encode(): buffer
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

function GameItemDetailsPageResponse_LocalizedLiteralsEntry.decode(buf: buffer)
	local gameItemDetailsPageResponse_LocalizedLiteralsEntry = GameItemDetailsPageResponse_LocalizedLiteralsEntry.new()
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
				gameItemDetailsPageResponse_LocalizedLiteralsEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				gameItemDetailsPageResponse_LocalizedLiteralsEntry.value = buffer.tostring(buf2)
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

	return gameItemDetailsPageResponse_LocalizedLiteralsEntry
end

function GameItemDetailsPageResponse_LocalizedLiteralsEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function GameItemDetailsPageResponse_LocalizedLiteralsEntry:jsonDecode()
	local gameItemDetailsPageResponse_LocalizedLiteralsEntry = GameItemDetailsPageResponse_LocalizedLiteralsEntry.new()

	if self.key ~= nil then
		gameItemDetailsPageResponse_LocalizedLiteralsEntry.key = self.key
	end

	if self.value ~= nil then
		gameItemDetailsPageResponse_LocalizedLiteralsEntry.value = self.value
	end

	return gameItemDetailsPageResponse_LocalizedLiteralsEntry
end

GameItemDetailsPageResponse_LocalizedLiteralsEntry.descriptor = {
	name = "GameItemDetailsPageResponse_LocalizedLiteralsEntry",
	fullName = "roblox.apppageplatform.devstore.v1beta1.LocalizedLiteralsEntry",
}

v.GameItemDetailsPageResponse_LocalizedLiteralsEntry = GameItemDetailsPageResponse_LocalizedLiteralsEntry

typeRegistry.default:register(v.GameItemDetailsPageResponse_LocalizedLiteralsEntry)

v.GameItemType = {
	fromNumber = function(value: number): string?
		if value == 0 then
			return "GAME_ITEM_TYPE_INVALID"
		elseif value == 1 then
			return "GAME_ITEM_TYPE_GAME_PASS"
		elseif value == 2 then
			return "GAME_ITEM_TYPE_DEVELOPER_PRODUCT"
		elseif value == 3 then
			return "GAME_ITEM_TYPE_SUBSCRIPTION"
		end
		return nil
	end,

	toNumber = function(item_type)
		if item_type == "GAME_ITEM_TYPE_INVALID" then
			return 0
		elseif item_type == "GAME_ITEM_TYPE_GAME_PASS" then
			return 1
		elseif item_type == "GAME_ITEM_TYPE_DEVELOPER_PRODUCT" then
			return 2
		elseif item_type == "GAME_ITEM_TYPE_SUBSCRIPTION" then
			return 3
		end
		return item_type
	end,

	fromName = function(kind: string): string?
		if kind == "GAME_ITEM_TYPE_INVALID" then
			return "GAME_ITEM_TYPE_INVALID"
		elseif kind == "GAME_ITEM_TYPE_GAME_PASS" then
			return "GAME_ITEM_TYPE_GAME_PASS"
		elseif kind == "GAME_ITEM_TYPE_DEVELOPER_PRODUCT" then
			return "GAME_ITEM_TYPE_DEVELOPER_PRODUCT"
		elseif kind == "GAME_ITEM_TYPE_SUBSCRIPTION" then
			return "GAME_ITEM_TYPE_SUBSCRIPTION"
		end
		return nil
	end,
}

return {
	GameItemDetailsPageRequest = v.GameItemDetailsPageRequest,
	GameItemDetailsPageResponse = v.GameItemDetailsPageResponse,
	GameItemType = v.GameItemType,
}