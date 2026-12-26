local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local hydration_content = require(script.Parent.Parent.Parent.shared.v1beta1.hydration_content)

local page_entry_content = require(script.Parent.Parent.Parent.shared.v1beta1.page_entry_content)

local GetSearchAutocompleteRequest = {}
GetSearchAutocompleteRequest.__index = GetSearchAutocompleteRequest

function GetSearchAutocompleteRequest.new(p)
	return setmetatable({
		prefix = (p == nil or p.prefix == nil) and "" or p.prefix,
	}, GetSearchAutocompleteRequest)
end

function GetSearchAutocompleteRequest:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.prefix ~= nil and self.prefix ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.prefix)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function GetSearchAutocompleteRequest.decode(buf: buffer)
	local getSearchAutocompleteRequest = GetSearchAutocompleteRequest.new()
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
				getSearchAutocompleteRequest.prefix = buffer.tostring(buf2)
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

	return getSearchAutocompleteRequest
end

function GetSearchAutocompleteRequest:jsonEncode()
	local v2 = {}

	if self.prefix ~= nil and self.prefix ~= "" then
		v2.prefix = self.prefix
	end

	return v2
end

function GetSearchAutocompleteRequest:jsonDecode()
	local getSearchAutocompleteRequest = GetSearchAutocompleteRequest.new()

	if self.prefix ~= nil then
		getSearchAutocompleteRequest.prefix = self.prefix
	end

	return getSearchAutocompleteRequest
end

GetSearchAutocompleteRequest.descriptor = {
	name = "GetSearchAutocompleteRequest",
	fullName = "roblox.apppageplatform.search.v1beta1.GetSearchAutocompleteRequest",
}

v.GetSearchAutocompleteRequest = GetSearchAutocompleteRequest

typeRegistry.default:register(v.GetSearchAutocompleteRequest)

local GetSearchAutocompleteResponse = {}
GetSearchAutocompleteResponse.__index = GetSearchAutocompleteResponse

function GetSearchAutocompleteResponse.new(p)
	return setmetatable({
		page_entries = if p == nil or p.page_entries == nil then {} else p.page_entries,
		hydration_data = if p == nil or p.hydration_data == nil then nil else p.hydration_data,
	}, GetSearchAutocompleteResponse)
end

function GetSearchAutocompleteResponse:encode(): buffer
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

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function GetSearchAutocompleteResponse.decode(buf: buffer)
	local getSearchAutocompleteResponse = GetSearchAutocompleteResponse.new()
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
					getSearchAutocompleteResponse.page_entries,
					page_entry_content.UniversalPageEntry.decode(buf2)
				)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getSearchAutocompleteResponse.hydration_data = hydration_content.HydrationContent.decode(buf2)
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

	return getSearchAutocompleteResponse
end

function GetSearchAutocompleteResponse:jsonEncode()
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

	return v2
end

function GetSearchAutocompleteResponse:jsonDecode()
	local getSearchAutocompleteResponse = GetSearchAutocompleteResponse.new()

	if self.page_entries ~= nil then
		local page_entries = {}
		for _, page_entry in self.page_entries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(page_entry)
			)
		end

		getSearchAutocompleteResponse.page_entries = page_entries
	end

	if self.pageEntries ~= nil then
		local page_entries = {}
		for _, pageEntry in self.pageEntries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(pageEntry)
			)
		end

		getSearchAutocompleteResponse.page_entries = page_entries
	end

	if self.hydration_data ~= nil then
		getSearchAutocompleteResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydration_data
		)
	end

	if self.hydrationData ~= nil then
		getSearchAutocompleteResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydrationData
		)
	end

	return getSearchAutocompleteResponse
end

GetSearchAutocompleteResponse.descriptor = {
	name = "GetSearchAutocompleteResponse",
	fullName = "roblox.apppageplatform.search.v1beta1.GetSearchAutocompleteResponse",
}

v.GetSearchAutocompleteResponse = GetSearchAutocompleteResponse

typeRegistry.default:register(v.GetSearchAutocompleteResponse)

return {
	GetSearchAutocompleteRequest = v.GetSearchAutocompleteRequest,
	GetSearchAutocompleteResponse = v.GetSearchAutocompleteResponse,
}