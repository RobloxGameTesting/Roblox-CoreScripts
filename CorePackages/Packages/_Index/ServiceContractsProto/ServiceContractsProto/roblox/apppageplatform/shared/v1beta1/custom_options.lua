local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = {}

local ClientSideHydrationField = {}
ClientSideHydrationField.__index = ClientSideHydrationField

function ClientSideHydrationField.new(p)
	return setmetatable({
		name = (p == nil or p.name == nil) and "" or p.name,
		description = (p == nil or p.description == nil) and "" or p.description,
	}, ClientSideHydrationField)
end

function ClientSideHydrationField:encode(): buffer
	local source = buffer.create(0)
	local v = 0

	if self.name ~= nil and self.name ~= "" then
		source, v = proto.writeTag(source, v, 1, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.name)
	end

	if self.description ~= nil and self.description ~= "" then
		source, v = proto.writeTag(source, v, 2, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.description)
	end

	local buf = buffer.create(v)
	buffer.copy(buf, 0, source, 0, v)
	return buf
end

function ClientSideHydrationField.decode(buf: buffer)
	local clientSideHydrationField = ClientSideHydrationField.new()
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
				clientSideHydrationField.name = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				clientSideHydrationField.description = buffer.tostring(buf2)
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

	return clientSideHydrationField
end

function ClientSideHydrationField:jsonEncode()
	local v = {}

	if self.name ~= nil and self.name ~= "" then
		v.name = self.name
	end

	if self.description ~= nil and self.description ~= "" then
		v.description = self.description
	end

	return v
end

function ClientSideHydrationField:jsonDecode()
	local clientSideHydrationField = ClientSideHydrationField.new()

	if self.name ~= nil then
		clientSideHydrationField.name = self.name
	end

	if self.description ~= nil then
		clientSideHydrationField.description = self.description
	end

	return clientSideHydrationField
end

ClientSideHydrationField.descriptor = {
	name = "ClientSideHydrationField",
	fullName = "roblox.apppageplatform.shared.v1beta1.ClientSideHydrationField",
}

v.ClientSideHydrationField = ClientSideHydrationField

typeRegistry.default:register(v.ClientSideHydrationField)

return { ClientSideHydrationField = v.ClientSideHydrationField }