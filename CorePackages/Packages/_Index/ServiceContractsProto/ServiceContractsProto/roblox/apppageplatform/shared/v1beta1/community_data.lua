local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = {}

local CommunityData = {}
CommunityData.__index = CommunityData

function CommunityData.new(data)
	return setmetatable({
		id = (data == nil or data.id == nil) and "" or data.id,
		name = (data == nil or data.name == nil) and "" or data.name,
		member_count = if data == nil or data.member_count == nil then 0 else data.member_count,
		description = (data == nil or data.description == nil) and "" or data.description,
		is_verified = data ~= nil and data.is_verified ~= nil and data.is_verified,
	}, CommunityData)
end

function CommunityData:encode(): buffer
	local source = buffer.create(0)
	local v = 0

	if self.id ~= nil and self.id ~= "" then
		source, v = proto.writeTag(source, v, 1, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.id)
	end

	if self.name ~= nil and self.name ~= "" then
		source, v = proto.writeTag(source, v, 2, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.name)
	end

	if self.member_count ~= nil and self.member_count ~= 0 then
		source, v = proto.writeTag(source, v, 3, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.member_count)
	end

	if self.description ~= nil and self.description ~= "" then
		source, v = proto.writeTag(source, v, 4, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.description)
	end

	if self.is_verified then
		source, v = proto.writeTag(source, v, 5, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, if self.is_verified then 1 else 0)
	end

	local buf = buffer.create(v)
	buffer.copy(buf, 0, source, 0, v)
	return buf
end

function CommunityData.decode(buf: buffer)
	local communityData = CommunityData.new()
	local v = 0

	while v < buffer.len(buf) do
		local tag, v2
		tag, v2, v = proto.readTag(buf, v)

		if v2 == proto.wireTypes.varint then
			if tag == 3 then
				local member_count
				member_count, v = proto.readVarIntI64(buf, v)
				communityData.member_count = member_count
			elseif tag == 5 then
				local varInt
				varInt, v = proto.readVarInt(buf, v)
				communityData.is_verified = varInt ~= 0
			else
				local _, v3 = proto.readVarInt(buf, v)
				v = v3
			end
		elseif v2 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				communityData.id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				communityData.name = buffer.tostring(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				communityData.description = buffer.tostring(buf2)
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

	return communityData
end

function CommunityData:jsonEncode()
	local v = {}

	if self.id ~= nil and self.id ~= "" then
		v.id = self.id
	end

	if self.name ~= nil and self.name ~= "" then
		v.name = self.name
	end

	if self.member_count ~= nil and self.member_count ~= 0 then
		v.memberCount = self.member_count
	end

	if self.description ~= nil and self.description ~= "" then
		v.description = self.description
	end

	if self.is_verified then
		v.isVerified = self.is_verified
	end

	return v
end

function CommunityData:jsonDecode()
	local communityData = CommunityData.new()

	if self.id ~= nil then
		communityData.id = self.id
	end

	if self.name ~= nil then
		communityData.name = self.name
	end

	if self.member_count ~= nil then
		communityData.member_count = self.member_count
	end

	if self.memberCount ~= nil then
		communityData.member_count = self.memberCount
	end

	if self.description ~= nil then
		communityData.description = self.description
	end

	if self.is_verified ~= nil then
		communityData.is_verified = self.is_verified
	end

	if self.isVerified ~= nil then
		communityData.is_verified = self.isVerified
	end

	return communityData
end

CommunityData.descriptor = {
	name = "CommunityData",
	fullName = "roblox.apppageplatform.shared.v1beta1.CommunityData",
}

v.CommunityData = CommunityData

typeRegistry.default:register(v.CommunityData)

return { CommunityData = v.CommunityData }