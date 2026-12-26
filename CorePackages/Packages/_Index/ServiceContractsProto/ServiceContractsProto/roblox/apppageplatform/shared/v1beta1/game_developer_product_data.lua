local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = {}

local GameDeveloperProductData = {}
GameDeveloperProductData.__index = GameDeveloperProductData

function GameDeveloperProductData.new(data)
	return setmetatable({
		id = (data == nil or data.id == nil) and "" or data.id,
		name = (data == nil or data.name == nil) and "" or data.name,
		description = (data == nil or data.description == nil) and "" or data.description,
		image_asset_id = if data == nil or data.image_asset_id == nil then 0 else data.image_asset_id,
		price_in_robux = if data == nil or data.price_in_robux == nil then 0 else data.price_in_robux,
		pending_receipt_count =
			if data == nil or data.pending_receipt_count == nil then 0 else data.pending_receipt_count,
		status_tooltip = (data == nil or data.status_tooltip == nil) and "" or data.status_tooltip,
		base_price_in_robux = if data == nil or data.base_price_in_robux == nil then 0 else data.base_price_in_robux,
		is_discounted = data ~= nil and data.is_discounted ~= nil and data.is_discounted,
		is_purchasable = if data == nil or data.is_purchasable == nil then nil else data.is_purchasable,
	}, GameDeveloperProductData)
end

function GameDeveloperProductData:encode(): buffer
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

	if self.price_in_robux ~= nil and self.price_in_robux ~= 0 then
		source, v = proto.writeTag(source, v, 5, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.price_in_robux)
	end

	if self.pending_receipt_count ~= nil and self.pending_receipt_count ~= 0 then
		source, v = proto.writeTag(source, v, 6, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.pending_receipt_count)
	end

	if self.status_tooltip ~= nil and self.status_tooltip ~= "" then
		source, v = proto.writeTag(source, v, 7, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.status_tooltip)
	end

	if self.base_price_in_robux ~= nil and self.base_price_in_robux ~= 0 then
		source, v = proto.writeTag(source, v, 8, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.base_price_in_robux)
	end

	if self.is_discounted then
		source, v = proto.writeTag(source, v, 9, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, if self.is_discounted then 1 else 0)
	end

	if self.is_purchasable ~= nil then
		source, v = proto.writeTag(source, v, 10, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, if self.is_purchasable then 1 else 0)
	end

	local buf = buffer.create(v)
	buffer.copy(buf, 0, source, 0, v)
	return buf
end

function GameDeveloperProductData.decode(buf: buffer)
	local gameDeveloperProductData = GameDeveloperProductData.new()
	local v = 0

	while v < buffer.len(buf) do
		local tag, v2
		tag, v2, v = proto.readTag(buf, v)

		if v2 == proto.wireTypes.varint then
			if tag == 4 then
				local image_asset_id
				image_asset_id, v = proto.readVarIntI64(buf, v)
				gameDeveloperProductData.image_asset_id = image_asset_id
			elseif tag == 5 then
				local price_in_robux
				price_in_robux, v = proto.readVarIntI64(buf, v)
				gameDeveloperProductData.price_in_robux = price_in_robux
			elseif tag == 6 then
				local pending_receipt_count
				pending_receipt_count, v = proto.readVarIntI32(buf, v)
				gameDeveloperProductData.pending_receipt_count = pending_receipt_count
			elseif tag == 8 then
				local base_price_in_robux
				base_price_in_robux, v = proto.readVarIntI64(buf, v)
				gameDeveloperProductData.base_price_in_robux = base_price_in_robux
			elseif tag == 9 then
				local varInt
				varInt, v = proto.readVarInt(buf, v)
				gameDeveloperProductData.is_discounted = varInt ~= 0
			elseif tag == 10 then
				local varInt
				varInt, v = proto.readVarInt(buf, v)
				gameDeveloperProductData.is_purchasable = varInt ~= 0
			else
				local _, v3 = proto.readVarInt(buf, v)
				v = v3
			end
		elseif v2 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				gameDeveloperProductData.id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				gameDeveloperProductData.name = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				gameDeveloperProductData.description = buffer.tostring(buf2)
			elseif tag == 7 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				gameDeveloperProductData.status_tooltip = buffer.tostring(buf2)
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

	return gameDeveloperProductData
end

function GameDeveloperProductData:jsonEncode()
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

	if self.price_in_robux ~= nil and self.price_in_robux ~= 0 then
		v.priceInRobux = self.price_in_robux
	end

	if self.pending_receipt_count ~= nil and self.pending_receipt_count ~= 0 then
		v.pendingReceiptCount = self.pending_receipt_count
	end

	if self.status_tooltip ~= nil and self.status_tooltip ~= "" then
		v.statusTooltip = self.status_tooltip
	end

	if self.base_price_in_robux ~= nil and self.base_price_in_robux ~= 0 then
		v.basePriceInRobux = self.base_price_in_robux
	end

	if self.is_discounted then
		v.isDiscounted = self.is_discounted
	end

	if self.is_purchasable ~= nil then
		v.isPurchasable = self.is_purchasable
	end

	return v
end

function GameDeveloperProductData:jsonDecode()
	local gameDeveloperProductData = GameDeveloperProductData.new()

	if self.id ~= nil then
		gameDeveloperProductData.id = self.id
	end

	if self.name ~= nil then
		gameDeveloperProductData.name = self.name
	end

	if self.description ~= nil then
		gameDeveloperProductData.description = self.description
	end

	if self.image_asset_id ~= nil then
		gameDeveloperProductData.image_asset_id = self.image_asset_id
	end

	if self.imageAssetId ~= nil then
		gameDeveloperProductData.image_asset_id = self.imageAssetId
	end

	if self.price_in_robux ~= nil then
		gameDeveloperProductData.price_in_robux = self.price_in_robux
	end

	if self.priceInRobux ~= nil then
		gameDeveloperProductData.price_in_robux = self.priceInRobux
	end

	if self.pending_receipt_count ~= nil then
		gameDeveloperProductData.pending_receipt_count = self.pending_receipt_count
	end

	if self.pendingReceiptCount ~= nil then
		gameDeveloperProductData.pending_receipt_count = self.pendingReceiptCount
	end

	if self.status_tooltip ~= nil then
		gameDeveloperProductData.status_tooltip = self.status_tooltip
	end

	if self.statusTooltip ~= nil then
		gameDeveloperProductData.status_tooltip = self.statusTooltip
	end

	if self.base_price_in_robux ~= nil then
		gameDeveloperProductData.base_price_in_robux = self.base_price_in_robux
	end

	if self.basePriceInRobux ~= nil then
		gameDeveloperProductData.base_price_in_robux = self.basePriceInRobux
	end

	if self.is_discounted ~= nil then
		gameDeveloperProductData.is_discounted = self.is_discounted
	end

	if self.isDiscounted ~= nil then
		gameDeveloperProductData.is_discounted = self.isDiscounted
	end

	if self.is_purchasable ~= nil then
		gameDeveloperProductData.is_purchasable = self.is_purchasable
	end

	if self.isPurchasable ~= nil then
		gameDeveloperProductData.is_purchasable = self.isPurchasable
	end

	return gameDeveloperProductData
end

GameDeveloperProductData.descriptor = {
	name = "GameDeveloperProductData",
	fullName = "roblox.apppageplatform.shared.v1beta1.GameDeveloperProductData",
}

v.GameDeveloperProductData = GameDeveloperProductData

typeRegistry.default:register(v.GameDeveloperProductData)

return { GameDeveloperProductData = v.GameDeveloperProductData }