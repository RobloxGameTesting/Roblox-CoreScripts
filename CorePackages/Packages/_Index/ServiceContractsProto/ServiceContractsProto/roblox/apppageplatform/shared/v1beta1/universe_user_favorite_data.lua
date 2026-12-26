local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = {}

local UniverseUserFavoriteData = {}
UniverseUserFavoriteData.__index = UniverseUserFavoriteData

function UniverseUserFavoriteData.new(p)
	return setmetatable({
		is_favorited = p ~= nil and p.is_favorited ~= nil and p.is_favorited,
	}, UniverseUserFavoriteData)
end

function UniverseUserFavoriteData:encode(): buffer
	local source = buffer.create(0)
	local v = 0

	if self.is_favorited then
		source, v = proto.writeTag(source, v, 1, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, if self.is_favorited then 1 else 0)
	end

	local buf = buffer.create(v)
	buffer.copy(buf, 0, source, 0, v)
	return buf
end

function UniverseUserFavoriteData.decode(buf: buffer)
	local universeUserFavoriteData = UniverseUserFavoriteData.new()
	local v = 0

	while v < buffer.len(buf) do
		local tag, v2
		tag, v2, v = proto.readTag(buf, v)

		if v2 == proto.wireTypes.varint then
			if tag == 1 then
				local varInt
				varInt, v = proto.readVarInt(buf, v)
				universeUserFavoriteData.is_favorited = varInt ~= 0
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

	return universeUserFavoriteData
end

function UniverseUserFavoriteData:jsonEncode()
	local v = {}

	if self.is_favorited then
		v.isFavorited = self.is_favorited
	end

	return v
end

function UniverseUserFavoriteData:jsonDecode()
	local universeUserFavoriteData = UniverseUserFavoriteData.new()

	if self.is_favorited ~= nil then
		universeUserFavoriteData.is_favorited = self.is_favorited
	end

	if self.isFavorited ~= nil then
		universeUserFavoriteData.is_favorited = self.isFavorited
	end

	return universeUserFavoriteData
end

UniverseUserFavoriteData.descriptor = {
	name = "UniverseUserFavoriteData",
	fullName = "roblox.apppageplatform.shared.v1beta1.UniverseUserFavoriteData",
}

v.UniverseUserFavoriteData = UniverseUserFavoriteData

typeRegistry.default:register(v.UniverseUserFavoriteData)

return { UniverseUserFavoriteData = v.UniverseUserFavoriteData }