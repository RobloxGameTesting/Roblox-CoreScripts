local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = {}

local GameSubscriptionData = {}
GameSubscriptionData.__index = GameSubscriptionData

function GameSubscriptionData.new(data)
	return setmetatable({
		id = (data == nil or data.id == nil) and "" or data.id,
		name = (data == nil or data.name == nil) and "" or data.name,
		description = (data == nil or data.description == nil) and "" or data.description,
		image_asset_id = if data == nil or data.image_asset_id == nil then 0 else data.image_asset_id,
		price_display = (data == nil or data.price_display == nil) and "" or data.price_display,
		period_type = (data == nil or data.period_type == nil) and "" or data.period_type,
		is_subscribed = data ~= nil and data.is_subscribed ~= nil and data.is_subscribed,
		price_in_robux = if data == nil or data.price_in_robux == nil then 0 else data.price_in_robux,
		price_tier = if data == nil or data.price_tier == nil then 0 else data.price_tier,
	}, GameSubscriptionData)
end

function GameSubscriptionData:encode(): buffer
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

	if self.description ~= nil and self.description ~= "" then
		source, v = proto.writeTag(source, v, 3, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.description)
	end

	if self.image_asset_id ~= nil and self.image_asset_id ~= 0 then
		source, v = proto.writeTag(source, v, 4, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.image_asset_id)
	end

	if self.price_display ~= nil and self.price_display ~= "" then
		source, v = proto.writeTag(source, v, 5, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.price_display)
	end

	if self.period_type ~= nil and self.period_type ~= "" then
		source, v = proto.writeTag(source, v, 6, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.period_type)
	end

	if self.is_subscribed then
		source, v = proto.writeTag(source, v, 7, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, if self.is_subscribed then 1 else 0)
	end

	if self.price_in_robux ~= nil and self.price_in_robux ~= 0 then
		source, v = proto.writeTag(source, v, 8, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.price_in_robux)
	end

	if self.price_tier ~= nil and self.price_tier ~= 0 then
		source, v = proto.writeTag(source, v, 9, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.price_tier)
	end

	local buf = buffer.create(v)
	buffer.copy(buf, 0, source, 0, v)
	return buf
end

function GameSubscriptionData.decode(buf: buffer)
	local gameSubscriptionData = GameSubscriptionData.new()
	local v = 0

	while v < buffer.len(buf) do
		local tag, v2
		tag, v2, v = proto.readTag(buf, v)

		if v2 == proto.wireTypes.varint then
			if tag == 4 then
				local image_asset_id
				image_asset_id, v = proto.readVarIntI64(buf, v)
				gameSubscriptionData.image_asset_id = image_asset_id
			elseif tag == 7 then
				local varInt
				varInt, v = proto.readVarInt(buf, v)
				gameSubscriptionData.is_subscribed = varInt ~= 0
			elseif tag == 8 then
				local price_in_robux
				price_in_robux, v = proto.readVarIntI64(buf, v)
				gameSubscriptionData.price_in_robux = price_in_robux
			elseif tag == 9 then
				local price_tier
				price_tier, v = proto.readVarIntI64(buf, v)
				gameSubscriptionData.price_tier = price_tier
			else
				local _, v3 = proto.readVarInt(buf, v)
				v = v3
			end
		elseif v2 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				gameSubscriptionData.id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				gameSubscriptionData.name = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				gameSubscriptionData.description = buffer.tostring(buf2)
			elseif tag == 5 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				gameSubscriptionData.price_display = buffer.tostring(buf2)
			elseif tag == 6 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				gameSubscriptionData.period_type = buffer.tostring(buf2)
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

	return gameSubscriptionData
end

function GameSubscriptionData:jsonEncode()
	local v = {}

	if self.id ~= nil and self.id ~= "" then
		v.id = self.id
	end

	if self.name ~= nil and self.name ~= "" then
		v.name = self.name
	end

	if self.description ~= nil and self.description ~= "" then
		v.description = self.description
	end

	if self.image_asset_id ~= nil and self.image_asset_id ~= 0 then
		v.imageAssetId = self.image_asset_id
	end

	if self.price_display ~= nil and self.price_display ~= "" then
		v.priceDisplay = self.price_display
	end

	if self.period_type ~= nil and self.period_type ~= "" then
		v.periodType = self.period_type
	end

	if self.is_subscribed then
		v.isSubscribed = self.is_subscribed
	end

	if self.price_in_robux ~= nil and self.price_in_robux ~= 0 then
		v.priceInRobux = self.price_in_robux
	end

	if self.price_tier ~= nil and self.price_tier ~= 0 then
		v.priceTier = self.price_tier
	end

	return v
end

function GameSubscriptionData:jsonDecode()
	local gameSubscriptionData = GameSubscriptionData.new()

	if self.id ~= nil then
		gameSubscriptionData.id = self.id
	end

	if self.name ~= nil then
		gameSubscriptionData.name = self.name
	end

	if self.description ~= nil then
		gameSubscriptionData.description = self.description
	end

	if self.image_asset_id ~= nil then
		gameSubscriptionData.image_asset_id = self.image_asset_id
	end

	if self.imageAssetId ~= nil then
		gameSubscriptionData.image_asset_id = self.imageAssetId
	end

	if self.price_display ~= nil then
		gameSubscriptionData.price_display = self.price_display
	end

	if self.priceDisplay ~= nil then
		gameSubscriptionData.price_display = self.priceDisplay
	end

	if self.period_type ~= nil then
		gameSubscriptionData.period_type = self.period_type
	end

	if self.periodType ~= nil then
		gameSubscriptionData.period_type = self.periodType
	end

	if self.is_subscribed ~= nil then
		gameSubscriptionData.is_subscribed = self.is_subscribed
	end

	if self.isSubscribed ~= nil then
		gameSubscriptionData.is_subscribed = self.isSubscribed
	end

	if self.price_in_robux ~= nil then
		gameSubscriptionData.price_in_robux = self.price_in_robux
	end

	if self.priceInRobux ~= nil then
		gameSubscriptionData.price_in_robux = self.priceInRobux
	end

	if self.price_tier ~= nil then
		gameSubscriptionData.price_tier = self.price_tier
	end

	if self.priceTier ~= nil then
		gameSubscriptionData.price_tier = self.priceTier
	end

	return gameSubscriptionData
end

GameSubscriptionData.descriptor = {
	name = "GameSubscriptionData",
	fullName = "roblox.apppageplatform.shared.v1beta1.GameSubscriptionData",
}

v.GameSubscriptionData = GameSubscriptionData

typeRegistry.default:register(v.GameSubscriptionData)

return { GameSubscriptionData = v.GameSubscriptionData }