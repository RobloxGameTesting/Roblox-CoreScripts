local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = {}

local UniverseUserFollowData = {}
UniverseUserFollowData.__index = UniverseUserFollowData

function UniverseUserFollowData.new(p)
	return setmetatable({
		can_follow = p ~= nil and p.can_follow ~= nil and p.can_follow,
		is_following = p ~= nil and p.is_following ~= nil and p.is_following,
	}, UniverseUserFollowData)
end

function UniverseUserFollowData:encode(): buffer
	local source = buffer.create(0)
	local v = 0

	if self.can_follow then
		source, v = proto.writeTag(source, v, 1, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, if self.can_follow then 1 else 0)
	end

	if self.is_following then
		source, v = proto.writeTag(source, v, 2, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, if self.is_following then 1 else 0)
	end

	local buf = buffer.create(v)
	buffer.copy(buf, 0, source, 0, v)
	return buf
end

function UniverseUserFollowData.decode(buf: buffer)
	local universeUserFollowData = UniverseUserFollowData.new()
	local v = 0

	while v < buffer.len(buf) do
		local tag, v2
		tag, v2, v = proto.readTag(buf, v)

		if v2 == proto.wireTypes.varint then
			if tag == 1 then
				local varInt
				varInt, v = proto.readVarInt(buf, v)
				universeUserFollowData.can_follow = varInt ~= 0
			elseif tag == 2 then
				local varInt
				varInt, v = proto.readVarInt(buf, v)
				universeUserFollowData.is_following = varInt ~= 0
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

	return universeUserFollowData
end

function UniverseUserFollowData:jsonEncode()
	local v = {}

	if self.can_follow then
		v.canFollow = self.can_follow
	end

	if self.is_following then
		v.isFollowing = self.is_following
	end

	return v
end

function UniverseUserFollowData:jsonDecode()
	local universeUserFollowData = UniverseUserFollowData.new()

	if self.can_follow ~= nil then
		universeUserFollowData.can_follow = self.can_follow
	end

	if self.canFollow ~= nil then
		universeUserFollowData.can_follow = self.canFollow
	end

	if self.is_following ~= nil then
		universeUserFollowData.is_following = self.is_following
	end

	if self.isFollowing ~= nil then
		universeUserFollowData.is_following = self.isFollowing
	end

	return universeUserFollowData
end

UniverseUserFollowData.descriptor = {
	name = "UniverseUserFollowData",
	fullName = "roblox.apppageplatform.shared.v1beta1.UniverseUserFollowData",
}

v.UniverseUserFollowData = UniverseUserFollowData

typeRegistry.default:register(v.UniverseUserFollowData)

return { UniverseUserFollowData = v.UniverseUserFollowData }