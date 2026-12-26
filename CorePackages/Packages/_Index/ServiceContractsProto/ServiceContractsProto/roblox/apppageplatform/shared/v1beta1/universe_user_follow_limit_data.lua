local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = {}

local UniverseUserFollowLimitData = {}
UniverseUserFollowLimitData.__index = UniverseUserFollowLimitData

function UniverseUserFollowLimitData.new(p)
	return setmetatable({
		following_count_by_type = if p == nil or p.following_count_by_type == nil then 0 else p.following_count_by_type,
		following_limit_by_type = if p == nil or p.following_limit_by_type == nil then 0 else p.following_limit_by_type,
	}, UniverseUserFollowLimitData)
end

function UniverseUserFollowLimitData:encode(): buffer
	local source = buffer.create(0)
	local v = 0

	if self.following_count_by_type ~= nil and self.following_count_by_type ~= 0 then
		source, v = proto.writeTag(source, v, 1, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.following_count_by_type)
	end

	if self.following_limit_by_type ~= nil and self.following_limit_by_type ~= 0 then
		source, v = proto.writeTag(source, v, 2, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.following_limit_by_type)
	end

	local buf = buffer.create(v)
	buffer.copy(buf, 0, source, 0, v)
	return buf
end

function UniverseUserFollowLimitData.decode(buf: buffer)
	local universeUserFollowLimitData = UniverseUserFollowLimitData.new()
	local v = 0

	while v < buffer.len(buf) do
		local tag, v2
		tag, v2, v = proto.readTag(buf, v)

		if v2 == proto.wireTypes.varint then
			if tag == 1 then
				local following_count_by_type
				following_count_by_type, v = proto.readVarIntI32(buf, v)
				universeUserFollowLimitData.following_count_by_type = following_count_by_type
			elseif tag == 2 then
				local following_limit_by_type
				following_limit_by_type, v = proto.readVarIntI32(buf, v)
				universeUserFollowLimitData.following_limit_by_type = following_limit_by_type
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

	return universeUserFollowLimitData
end

function UniverseUserFollowLimitData:jsonEncode()
	local v = {}

	if self.following_count_by_type ~= nil and self.following_count_by_type ~= 0 then
		v.followingCountByType = self.following_count_by_type
	end

	if self.following_limit_by_type ~= nil and self.following_limit_by_type ~= 0 then
		v.followingLimitByType = self.following_limit_by_type
	end

	return v
end

function UniverseUserFollowLimitData:jsonDecode()
	local universeUserFollowLimitData = UniverseUserFollowLimitData.new()

	if self.following_count_by_type ~= nil then
		universeUserFollowLimitData.following_count_by_type = self.following_count_by_type
	end

	if self.followingCountByType ~= nil then
		universeUserFollowLimitData.following_count_by_type = self.followingCountByType
	end

	if self.following_limit_by_type ~= nil then
		universeUserFollowLimitData.following_limit_by_type = self.following_limit_by_type
	end

	if self.followingLimitByType ~= nil then
		universeUserFollowLimitData.following_limit_by_type = self.followingLimitByType
	end

	return universeUserFollowLimitData
end

UniverseUserFollowLimitData.descriptor = {
	name = "UniverseUserFollowLimitData",
	fullName = "roblox.apppageplatform.shared.v1beta1.UniverseUserFollowLimitData",
}

v.UniverseUserFollowLimitData = UniverseUserFollowLimitData

typeRegistry.default:register(v.UniverseUserFollowLimitData)

return { UniverseUserFollowLimitData = v.UniverseUserFollowLimitData }