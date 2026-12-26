local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = {}

local surfacing = require(script.Parent.surfacing)

local PageEntry = {}
PageEntry.__index = PageEntry

function PageEntry.new(data)
	return setmetatable({
		roblox_component = (data == nil or data.roblox_component == nil) and "" or data.roblox_component,
		identifier = (data == nil or data.identifier == nil) and "" or data.identifier,
		title = (data == nil or data.title == nil) and "" or data.title,
		category = (data == nil or data.category == nil) and "" or data.category,
		surfacing = if data == nil or data.surfacing == nil then nil else data.surfacing,
	}, PageEntry)
end

function PageEntry:encode(): buffer
	local source = buffer.create(0)
	local v = 0

	if self.roblox_component ~= nil and self.roblox_component ~= "" then
		source, v = proto.writeTag(source, v, 1, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.roblox_component)
	end

	if self.identifier ~= nil and self.identifier ~= "" then
		source, v = proto.writeTag(source, v, 2, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.identifier)
	end

	if self.title ~= nil and self.title ~= "" then
		source, v = proto.writeTag(source, v, 3, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.title)
	end

	if self.category ~= nil and self.category ~= "" then
		source, v = proto.writeTag(source, v, 4, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.category)
	end

	if self.surfacing ~= nil then
		local buf = self.surfacing:encode()
		source, v = proto.writeTag(source, v, 5, proto.wireTypes.lengthDelimited)
		source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
	end

	local buf = buffer.create(v)
	buffer.copy(buf, 0, source, 0, v)
	return buf
end

function PageEntry.decode(buf: buffer)
	local pageEntry = PageEntry.new()
	local v = 0

	while v < buffer.len(buf) do
		local tag, v2
		tag, v2, v = proto.readTag(buf, v)

		if v2 == proto.wireTypes.varint then
			local _, v3 = proto.readVarInt(buf, v)
			v = v3
		elseif v2 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				pageEntry.roblox_component = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				pageEntry.identifier = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				pageEntry.title = buffer.tostring(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				pageEntry.category = buffer.tostring(buf2)
			elseif tag == 5 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				pageEntry.surfacing = surfacing.Surfacing.decode(buf2)
			else
				local varInt
				varInt, v = proto.readVarInt(buf, v)

				v += varInt
			end
		elseif v2 == proto.wireTypes.i32 then
			local _, v3 = proto.readFixed32(buf, v)
			v = v3
		elseif v2 == proto.wireTypes.i64 then
			local _, v3 = proto.readFixed64(buf, v)
			v = v3
		else
			error("Unsupported wire type: " .. v2)
		end
	end

	return pageEntry
end

function PageEntry:jsonEncode()
	local v = {}

	if self.roblox_component ~= nil and self.roblox_component ~= "" then
		v.robloxComponent = self.roblox_component
	end

	if self.identifier ~= nil and self.identifier ~= "" then
		v.identifier = self.identifier
	end

	if self.title ~= nil and self.title ~= "" then
		v.title = self.title
	end

	if self.category ~= nil and self.category ~= "" then
		v.category = self.category
	end

	if self.surfacing ~= nil then
		v.surfacing = self.surfacing:jsonEncode()
	end

	return v
end

function PageEntry:jsonDecode()
	local pageEntry = PageEntry.new()

	if self.roblox_component ~= nil then
		pageEntry.roblox_component = self.roblox_component
	end

	if self.robloxComponent ~= nil then
		pageEntry.roblox_component = self.robloxComponent
	end

	if self.identifier ~= nil then
		pageEntry.identifier = self.identifier
	end

	if self.title ~= nil then
		pageEntry.title = self.title
	end

	if self.category ~= nil then
		pageEntry.category = self.category
	end

	if self.surfacing ~= nil then
		pageEntry.surfacing = surfacing.Surfacing.jsonDecode(self.surfacing)
	end

	return pageEntry
end

PageEntry.descriptor = {
	name = "PageEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.PageEntry",
}

v.PageEntry = PageEntry

typeRegistry.default:register(v.PageEntry)

return { PageEntry = v.PageEntry }