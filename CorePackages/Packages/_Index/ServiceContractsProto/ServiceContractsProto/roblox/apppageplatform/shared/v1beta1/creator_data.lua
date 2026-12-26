local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = {}

local CreatorData = {}
CreatorData.__index = CreatorData

function CreatorData.new(data)
	return setmetatable({
		creator_type = (data == nil or data.creator_type == nil) and "" or data.creator_type,
		creator_id = if data == nil or data.creator_id == nil then 0 else data.creator_id,
		creator_name = (data == nil or data.creator_name == nil) and "" or data.creator_name,
		is_verified = data ~= nil and data.is_verified ~= nil and data.is_verified,
	}, CreatorData)
end

function CreatorData:encode(): buffer
	local source = buffer.create(0)
	local v = 0

	if self.creator_type ~= nil and self.creator_type ~= "" then
		source, v = proto.writeTag(source, v, 1, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.creator_type)
	end

	if self.creator_id ~= nil and self.creator_id ~= 0 then
		source, v = proto.writeTag(source, v, 2, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.creator_id)
	end

	if self.creator_name ~= nil and self.creator_name ~= "" then
		source, v = proto.writeTag(source, v, 3, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.creator_name)
	end

	if self.is_verified then
		source, v = proto.writeTag(source, v, 4, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, if self.is_verified then 1 else 0)
	end

	local buf = buffer.create(v)
	buffer.copy(buf, 0, source, 0, v)
	return buf
end

function CreatorData.decode(buf: buffer)
	local creatorData = CreatorData.new()
	local v = 0

	while v < buffer.len(buf) do
		local tag, v2
		tag, v2, v = proto.readTag(buf, v)

		if v2 == proto.wireTypes.varint then
			if tag == 2 then
				local creator_id
				creator_id, v = proto.readVarIntI64(buf, v)
				creatorData.creator_id = creator_id
			elseif tag == 4 then
				local varInt
				varInt, v = proto.readVarInt(buf, v)
				creatorData.is_verified = varInt ~= 0
			else
				local _, v3 = proto.readVarInt(buf, v)
				v = v3
			end
		elseif v2 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				creatorData.creator_type = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				creatorData.creator_name = buffer.tostring(buf2)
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

	return creatorData
end

function CreatorData:jsonEncode()
	local v = {}

	if self.creator_type ~= nil and self.creator_type ~= "" then
		v.creatorType = self.creator_type
	end

	if self.creator_id ~= nil and self.creator_id ~= 0 then
		v.creatorId = self.creator_id
	end

	if self.creator_name ~= nil and self.creator_name ~= "" then
		v.creatorName = self.creator_name
	end

	if self.is_verified then
		v.isVerified = self.is_verified
	end

	return v
end

function CreatorData:jsonDecode()
	local creatorData = CreatorData.new()

	if self.creator_type ~= nil then
		creatorData.creator_type = self.creator_type
	end

	if self.creatorType ~= nil then
		creatorData.creator_type = self.creatorType
	end

	if self.creator_id ~= nil then
		creatorData.creator_id = self.creator_id
	end

	if self.creatorId ~= nil then
		creatorData.creator_id = self.creatorId
	end

	if self.creator_name ~= nil then
		creatorData.creator_name = self.creator_name
	end

	if self.creatorName ~= nil then
		creatorData.creator_name = self.creatorName
	end

	if self.is_verified ~= nil then
		creatorData.is_verified = self.is_verified
	end

	if self.isVerified ~= nil then
		creatorData.is_verified = self.isVerified
	end

	return creatorData
end

CreatorData.descriptor = {
	name = "CreatorData",
	fullName = "roblox.apppageplatform.shared.v1beta1.CreatorData",
}

v.CreatorData = CreatorData

typeRegistry.default:register(v.CreatorData)

return { CreatorData = v.CreatorData }