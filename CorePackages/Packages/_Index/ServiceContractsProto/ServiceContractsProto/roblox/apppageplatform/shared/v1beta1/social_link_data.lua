local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = {}

local SocialLinkData = {}
SocialLinkData.__index = SocialLinkData

function SocialLinkData.new(data)
	return setmetatable({
		id = if data == nil or data.id == nil then 0 else data.id,
		title = (data == nil or data.title == nil) and "" or data.title,
		url = (data == nil or data.url == nil) and "" or data.url,
		type = (data == nil or data.type == nil) and "" or data.type,
		community_id = if data == nil or data.community_id == nil then 0 else data.community_id,
	}, SocialLinkData)
end

function SocialLinkData:encode(): buffer
	local source = buffer.create(0)
	local v = 0

	if self.id ~= nil and self.id ~= 0 then
		source, v = proto.writeTag(source, v, 1, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.id)
	end

	if self.title ~= nil and self.title ~= "" then
		source, v = proto.writeTag(source, v, 2, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.title)
	end

	if self.url ~= nil and self.url ~= "" then
		source, v = proto.writeTag(source, v, 3, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.url)
	end

	if self.type ~= nil and self.type ~= "" then
		source, v = proto.writeTag(source, v, 4, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.type)
	end

	if self.community_id ~= nil and self.community_id ~= 0 then
		source, v = proto.writeTag(source, v, 5, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.community_id)
	end

	local buf = buffer.create(v)
	buffer.copy(buf, 0, source, 0, v)
	return buf
end

function SocialLinkData.decode(buf: buffer)
	local socialLinkData = SocialLinkData.new()
	local v = 0

	while v < buffer.len(buf) do
		local tag, v2
		tag, v2, v = proto.readTag(buf, v)

		if v2 == proto.wireTypes.varint then
			if tag == 1 then
				local id
				id, v = proto.readVarIntI64(buf, v)
				socialLinkData.id = id
			elseif tag == 5 then
				local community_id
				community_id, v = proto.readVarIntI64(buf, v)
				socialLinkData.community_id = community_id
			else
				local _, v3 = proto.readVarInt(buf, v)
				v = v3
			end
		elseif v2 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				socialLinkData.title = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				socialLinkData.url = buffer.tostring(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				socialLinkData.type = buffer.tostring(buf2)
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

	return socialLinkData
end

function SocialLinkData:jsonEncode()
	local v = {}

	if self.id ~= nil and self.id ~= 0 then
		v.id = self.id
	end

	if self.title ~= nil and self.title ~= "" then
		v.title = self.title
	end

	if self.url ~= nil and self.url ~= "" then
		v.url = self.url
	end

	if self.type ~= nil and self.type ~= "" then
		v.type = self.type
	end

	if self.community_id ~= nil and self.community_id ~= 0 then
		v.communityId = self.community_id
	end

	return v
end

function SocialLinkData:jsonDecode()
	local socialLinkData = SocialLinkData.new()

	if self.id ~= nil then
		socialLinkData.id = self.id
	end

	if self.title ~= nil then
		socialLinkData.title = self.title
	end

	if self.url ~= nil then
		socialLinkData.url = self.url
	end

	if self.type ~= nil then
		socialLinkData.type = self.type
	end

	if self.community_id ~= nil then
		socialLinkData.community_id = self.community_id
	end

	if self.communityId ~= nil then
		socialLinkData.community_id = self.communityId
	end

	return socialLinkData
end

SocialLinkData.descriptor = {
	name = "SocialLinkData",
	fullName = "roblox.apppageplatform.shared.v1beta1.SocialLinkData",
}

v.SocialLinkData = SocialLinkData

typeRegistry.default:register(v.SocialLinkData)

return { SocialLinkData = v.SocialLinkData }