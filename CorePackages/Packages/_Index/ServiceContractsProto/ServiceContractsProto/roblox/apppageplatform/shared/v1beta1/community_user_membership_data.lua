local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = {}

local CommunityUserMembershipData = {}
CommunityUserMembershipData.__index = CommunityUserMembershipData

function CommunityUserMembershipData.new(p)
	return setmetatable({
		can_join = p ~= nil and p.can_join ~= nil and p.can_join,
		is_pending_approval = p ~= nil and p.is_pending_approval ~= nil and p.is_pending_approval,
	}, CommunityUserMembershipData)
end

function CommunityUserMembershipData:encode(): buffer
	local source = buffer.create(0)
	local v = 0

	if self.can_join then
		source, v = proto.writeTag(source, v, 1, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, if self.can_join then 1 else 0)
	end

	if self.is_pending_approval then
		source, v = proto.writeTag(source, v, 2, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, if self.is_pending_approval then 1 else 0)
	end

	local buf = buffer.create(v)
	buffer.copy(buf, 0, source, 0, v)
	return buf
end

function CommunityUserMembershipData.decode(buf: buffer)
	local communityUserMembershipData = CommunityUserMembershipData.new()
	local v = 0

	while v < buffer.len(buf) do
		local tag, v2
		tag, v2, v = proto.readTag(buf, v)

		if v2 == proto.wireTypes.varint then
			if tag == 1 then
				local varInt
				varInt, v = proto.readVarInt(buf, v)
				communityUserMembershipData.can_join = varInt ~= 0
			elseif tag == 2 then
				local varInt
				varInt, v = proto.readVarInt(buf, v)
				communityUserMembershipData.is_pending_approval = varInt ~= 0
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

	return communityUserMembershipData
end

function CommunityUserMembershipData:jsonEncode()
	local v = {}

	if self.can_join then
		v.canJoin = self.can_join
	end

	if self.is_pending_approval then
		v.isPendingApproval = self.is_pending_approval
	end

	return v
end

function CommunityUserMembershipData:jsonDecode()
	local communityUserMembershipData = CommunityUserMembershipData.new()

	if self.can_join ~= nil then
		communityUserMembershipData.can_join = self.can_join
	end

	if self.canJoin ~= nil then
		communityUserMembershipData.can_join = self.canJoin
	end

	if self.is_pending_approval ~= nil then
		communityUserMembershipData.is_pending_approval = self.is_pending_approval
	end

	if self.isPendingApproval ~= nil then
		communityUserMembershipData.is_pending_approval = self.isPendingApproval
	end

	return communityUserMembershipData
end

CommunityUserMembershipData.descriptor = {
	name = "CommunityUserMembershipData",
	fullName = "roblox.apppageplatform.shared.v1beta1.CommunityUserMembershipData",
}

v.CommunityUserMembershipData = CommunityUserMembershipData

typeRegistry.default:register(v.CommunityUserMembershipData)

return { CommunityUserMembershipData = v.CommunityUserMembershipData }