local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = {}

local struct = require(script.Parent.Parent.Parent.Parent.Parent.google.protobuf.struct)

local ConfigDrivenFormInputData = {}
ConfigDrivenFormInputData.__index = ConfigDrivenFormInputData

function ConfigDrivenFormInputData.new(data)
	return setmetatable({
		saved = if data == nil or data.saved == nil then nil else data.saved,
		catalogs = if data == nil or data.catalogs == nil then nil else data.catalogs,
		capabilities = if data == nil or data.capabilities == nil then nil else data.capabilities,
	}, ConfigDrivenFormInputData)
end

function ConfigDrivenFormInputData:encode(): buffer
	local source = buffer.create(0)
	local v = 0

	if self.saved ~= nil then
		local buf = self.saved:encode()
		source, v = proto.writeTag(source, v, 1, proto.wireTypes.lengthDelimited)
		source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
	end

	if self.catalogs ~= nil then
		local buf = self.catalogs:encode()
		source, v = proto.writeTag(source, v, 2, proto.wireTypes.lengthDelimited)
		source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
	end

	if self.capabilities ~= nil then
		local buf = self.capabilities:encode()
		source, v = proto.writeTag(source, v, 3, proto.wireTypes.lengthDelimited)
		source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
	end

	local buf = buffer.create(v)
	buffer.copy(buf, 0, source, 0, v)
	return buf
end

function ConfigDrivenFormInputData.decode(buf: buffer)
	local configDrivenFormInputData = ConfigDrivenFormInputData.new()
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
				configDrivenFormInputData.saved = struct.Struct.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				configDrivenFormInputData.catalogs = struct.Struct.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				configDrivenFormInputData.capabilities = struct.Struct.decode(buf2)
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

	return configDrivenFormInputData
end

function ConfigDrivenFormInputData:jsonEncode()
	local v = {}

	if self.saved ~= nil then
		v.saved = self.saved:jsonEncode()
	end

	if self.catalogs ~= nil then
		v.catalogs = self.catalogs:jsonEncode()
	end

	if self.capabilities ~= nil then
		v.capabilities = self.capabilities:jsonEncode()
	end

	return v
end

function ConfigDrivenFormInputData:jsonDecode()
	local configDrivenFormInputData = ConfigDrivenFormInputData.new()

	if self.saved ~= nil then
		configDrivenFormInputData.saved = struct.Struct.jsonDecode(self.saved)
	end

	if self.catalogs ~= nil then
		configDrivenFormInputData.catalogs = struct.Struct.jsonDecode(self.catalogs)
	end

	if self.capabilities ~= nil then
		configDrivenFormInputData.capabilities = struct.Struct.jsonDecode(self.capabilities)
	end

	return configDrivenFormInputData
end

ConfigDrivenFormInputData.descriptor = {
	name = "ConfigDrivenFormInputData",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConfigDrivenFormInputData",
}

v.ConfigDrivenFormInputData = ConfigDrivenFormInputData

typeRegistry.default:register(v.ConfigDrivenFormInputData)

return { ConfigDrivenFormInputData = v.ConfigDrivenFormInputData }