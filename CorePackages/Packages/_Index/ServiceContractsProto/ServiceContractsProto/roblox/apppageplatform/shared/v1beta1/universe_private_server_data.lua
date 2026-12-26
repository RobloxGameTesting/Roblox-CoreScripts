local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = {}

local UniversePrivateServerData = {}
UniversePrivateServerData.__index = UniversePrivateServerData

function UniversePrivateServerData.new(p)
	return setmetatable({
		private_servers_enabled = p ~= nil and p.private_servers_enabled ~= nil and p.private_servers_enabled,
	}, UniversePrivateServerData)
end

function UniversePrivateServerData:encode(): buffer
	local source = buffer.create(0)
	local v = 0

	if self.private_servers_enabled then
		source, v = proto.writeTag(source, v, 1, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, if self.private_servers_enabled then 1 else 0)
	end

	local buf = buffer.create(v)
	buffer.copy(buf, 0, source, 0, v)
	return buf
end

function UniversePrivateServerData.decode(buf: buffer)
	local universePrivateServerData = UniversePrivateServerData.new()
	local v = 0

	while v < buffer.len(buf) do
		local tag, v2
		tag, v2, v = proto.readTag(buf, v)

		if v2 == proto.wireTypes.varint then
			if tag == 1 then
				local varInt
				varInt, v = proto.readVarInt(buf, v)
				universePrivateServerData.private_servers_enabled = varInt ~= 0
			else
				local _, v3 = proto.readVarInt(buf, v)
				v = v3
			end
		elseif v2 == proto.wireTypes.lengthDelimited then
			local varInt
			varInt, v = proto.readVarInt(buf, v)

			v += varInt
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

	return universePrivateServerData
end

function UniversePrivateServerData:jsonEncode()
	local v = {}

	if self.private_servers_enabled then
		v.privateServersEnabled = self.private_servers_enabled
	end

	return v
end

function UniversePrivateServerData:jsonDecode()
	local universePrivateServerData = UniversePrivateServerData.new()

	if self.private_servers_enabled ~= nil then
		universePrivateServerData.private_servers_enabled = self.private_servers_enabled
	end

	if self.privateServersEnabled ~= nil then
		universePrivateServerData.private_servers_enabled = self.privateServersEnabled
	end

	return universePrivateServerData
end

UniversePrivateServerData.descriptor = {
	name = "UniversePrivateServerData",
	fullName = "roblox.apppageplatform.shared.v1beta1.UniversePrivateServerData",
}

v.UniversePrivateServerData = UniversePrivateServerData

typeRegistry.default:register(v.UniversePrivateServerData)

return { UniversePrivateServerData = v.UniversePrivateServerData }