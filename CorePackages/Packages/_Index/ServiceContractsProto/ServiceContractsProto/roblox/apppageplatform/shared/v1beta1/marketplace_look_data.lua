local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = {}

local MarketplaceLookData = {}
MarketplaceLookData.__index = MarketplaceLookData

function MarketplaceLookData.new(data)
	return setmetatable({
		id = (data == nil or data.id == nil) and "" or data.id,
		creator_name = if data == nil or data.creator_name == nil then nil else data.creator_name,
		creator_has_verified_badge =
			if data == nil or data.creator_has_verified_badge == nil then nil else data.creator_has_verified_badge,
		price = if data == nil or data.price == nil then nil else data.price,
	}, MarketplaceLookData)
end

function MarketplaceLookData:encode(): buffer
	local source = buffer.create(0)
	local v = 0

	if self.id ~= nil and self.id ~= "" then
		source, v = proto.writeTag(source, v, 1, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.id)
	end

	if self.creator_name ~= nil then
		source, v = proto.writeTag(source, v, 2, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.creator_name)
	end

	if self.creator_has_verified_badge ~= nil then
		source, v = proto.writeTag(source, v, 3, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, if self.creator_has_verified_badge then 1 else 0)
	end

	if self.price ~= nil then
		source, v = proto.writeTag(source, v, 4, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.price)
	end

	local buf = buffer.create(v)
	buffer.copy(buf, 0, source, 0, v)
	return buf
end

function MarketplaceLookData.decode(buf: buffer)
	local marketplaceLookData = MarketplaceLookData.new()
	local v = 0

	while v < buffer.len(buf) do
		local tag, v2
		tag, v2, v = proto.readTag(buf, v)

		if v2 == proto.wireTypes.varint then
			if tag == 3 then
				local varInt
				varInt, v = proto.readVarInt(buf, v)
				marketplaceLookData.creator_has_verified_badge = varInt ~= 0
			elseif tag == 4 then
				local price
				price, v = proto.readVarIntI64(buf, v)
				marketplaceLookData.price = price
			else
				local _, v3 = proto.readVarInt(buf, v)
				v = v3
			end
		elseif v2 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				marketplaceLookData.id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				marketplaceLookData.creator_name = buffer.tostring(buf2)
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

	return marketplaceLookData
end

function MarketplaceLookData:jsonEncode()
	local v = {}

	if self.id ~= nil and self.id ~= "" then
		v.id = self.id
	end

	if self.creator_name ~= nil then
		v.creatorName = self.creator_name
	end

	if self.creator_has_verified_badge ~= nil then
		v.creatorHasVerifiedBadge = self.creator_has_verified_badge
	end

	if self.price ~= nil then
		v.price = self.price
	end

	return v
end

function MarketplaceLookData:jsonDecode()
	local marketplaceLookData = MarketplaceLookData.new()

	if self.id ~= nil then
		marketplaceLookData.id = self.id
	end

	if self.creator_name ~= nil then
		marketplaceLookData.creator_name = self.creator_name
	end

	if self.creatorName ~= nil then
		marketplaceLookData.creator_name = self.creatorName
	end

	if self.creator_has_verified_badge ~= nil then
		marketplaceLookData.creator_has_verified_badge = self.creator_has_verified_badge
	end

	if self.creatorHasVerifiedBadge ~= nil then
		marketplaceLookData.creator_has_verified_badge = self.creatorHasVerifiedBadge
	end

	if self.price ~= nil then
		marketplaceLookData.price = self.price
	end

	return marketplaceLookData
end

MarketplaceLookData.descriptor = {
	name = "MarketplaceLookData",
	fullName = "roblox.apppageplatform.shared.v1beta1.MarketplaceLookData",
}

v.MarketplaceLookData = MarketplaceLookData

typeRegistry.default:register(v.MarketplaceLookData)

return { MarketplaceLookData = v.MarketplaceLookData }