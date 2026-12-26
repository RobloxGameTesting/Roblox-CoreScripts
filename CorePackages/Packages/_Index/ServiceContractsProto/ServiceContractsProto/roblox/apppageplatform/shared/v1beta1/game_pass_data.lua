local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local timestamp = require(script.Parent.Parent.Parent.Parent.Parent.google.protobuf.timestamp)
local custom_options = require(script.Parent.custom_options)

local PriceDiscountDetail = {}
PriceDiscountDetail.__index = PriceDiscountDetail

function PriceDiscountDetail.new(data)
	return setmetatable({
		type = (data == nil or data.type == nil) and "" or data.type,
		amount_in_robux = if data == nil or data.amount_in_robux == nil then 0 else data.amount_in_robux,
		percent = if data == nil or data.percent == nil then 0 else data.percent,
	}, PriceDiscountDetail)
end

function PriceDiscountDetail:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.type ~= nil and self.type ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.type)
	end

	if self.amount_in_robux ~= nil and self.amount_in_robux ~= 0 then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.amount_in_robux)
	end

	if self.percent ~= nil and self.percent ~= 0 then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.percent)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function PriceDiscountDetail.decode(buf: buffer)
	local priceDiscountDetail = PriceDiscountDetail.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 2 then
				local amount_in_robux
				amount_in_robux, v2 = proto.readVarIntI64(buf, v2)
				priceDiscountDetail.amount_in_robux = amount_in_robux
			elseif tag == 3 then
				local percent
				percent, v2 = proto.readVarIntI64(buf, v2)
				priceDiscountDetail.percent = percent
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				priceDiscountDetail.type = buffer.tostring(buf2)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return priceDiscountDetail
end

function PriceDiscountDetail:jsonEncode()
	local v2 = {}

	if self.type ~= nil and self.type ~= "" then
		v2.type = self.type
	end

	if self.amount_in_robux ~= nil and self.amount_in_robux ~= 0 then
		v2.amountInRobux = self.amount_in_robux
	end

	if self.percent ~= nil and self.percent ~= 0 then
		v2.percent = self.percent
	end

	return v2
end

function PriceDiscountDetail:jsonDecode()
	local priceDiscountDetail = PriceDiscountDetail.new()

	if self.type ~= nil then
		priceDiscountDetail.type = self.type
	end

	if self.amount_in_robux ~= nil then
		priceDiscountDetail.amount_in_robux = self.amount_in_robux
	end

	if self.amountInRobux ~= nil then
		priceDiscountDetail.amount_in_robux = self.amountInRobux
	end

	if self.percent ~= nil then
		priceDiscountDetail.percent = self.percent
	end

	return priceDiscountDetail
end

PriceDiscountDetail.descriptor = {
	name = "PriceDiscountDetail",
	fullName = "roblox.apppageplatform.shared.v1beta1.PriceDiscountDetail",
}

v.PriceDiscountDetail = PriceDiscountDetail

typeRegistry.default:register(v.PriceDiscountDetail)

local GamePassData = {}
GamePassData.__index = GamePassData

function GamePassData.new(data)
	return setmetatable({
		id = (data == nil or data.id == nil) and "" or data.id,
		display_name = (data == nil or data.display_name == nil) and "" or data.display_name,
		price = if data == nil or data.price == nil then 0 else data.price,
		product_id = if data == nil or data.product_id == nil then 0 else data.product_id,
		is_owned = data ~= nil and data.is_owned ~= nil and data.is_owned,
		display_icon_image_asset_id =
			if data == nil or data.display_icon_image_asset_id == nil then 0 else data.display_icon_image_asset_id,
		display_description = (data == nil or data.display_description == nil) and "" or data.display_description,
		price_discount_details =
			if data == nil or data.price_discount_details == nil then {} else data.price_discount_details,
		user_base_price_in_robux =
			if data == nil or data.user_base_price_in_robux == nil then 0 else data.user_base_price_in_robux,
		is_discounted = data ~= nil and data.is_discounted ~= nil and data.is_discounted,
		can_configure = data ~= nil and data.can_configure ~= nil and data.can_configure,
		created_time = if data == nil or data.created_time == nil then nil else data.created_time,
		updated_time = if data == nil or data.updated_time == nil then nil else data.updated_time,
		total_up_votes = if data == nil or data.total_up_votes == nil then nil else data.total_up_votes,
		total_down_votes = if data == nil or data.total_down_votes == nil then nil else data.total_down_votes,
		user_vote = if data == nil or data.user_vote == nil then nil else data.user_vote,
		is_purchasable = if data == nil or data.is_purchasable == nil then nil else data.is_purchasable,
	}, GamePassData)
end

function GamePassData:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.id ~= nil and self.id ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.id)
	end

	if self.display_name ~= nil and self.display_name ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.display_name)
	end

	if self.price ~= nil and self.price ~= 0 then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.price)
	end

	if self.product_id ~= nil and self.product_id ~= 0 then
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.product_id)
	end

	if self.is_owned then
		source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, if self.is_owned then 1 else 0)
	end

	if self.display_icon_image_asset_id ~= nil and self.display_icon_image_asset_id ~= 0 then
		source, v2 = proto.writeTag(source, v2, 6, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.display_icon_image_asset_id)
	end

	if self.display_description ~= nil and self.display_description ~= "" then
		source, v2 = proto.writeTag(source, v2, 7, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.display_description)
	end

	if self.price_discount_details ~= nil and #self.price_discount_details > 0 then
		for _, price_discount_detail in self.price_discount_details do
			local buf = price_discount_detail:encode()
			source, v2 = proto.writeTag(source, v2, 8, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	if self.user_base_price_in_robux ~= nil and self.user_base_price_in_robux ~= 0 then
		source, v2 = proto.writeTag(source, v2, 9, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.user_base_price_in_robux)
	end

	if self.is_discounted then
		source, v2 = proto.writeTag(source, v2, 10, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, if self.is_discounted then 1 else 0)
	end

	if self.can_configure then
		source, v2 = proto.writeTag(source, v2, 11, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, if self.can_configure then 1 else 0)
	end

	if self.created_time ~= nil then
		local buf = self.created_time:encode()
		source, v2 = proto.writeTag(source, v2, 12, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.updated_time ~= nil then
		local buf = self.updated_time:encode()
		source, v2 = proto.writeTag(source, v2, 13, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.total_up_votes ~= nil then
		source, v2 = proto.writeTag(source, v2, 14, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.total_up_votes)
	end

	if self.total_down_votes ~= nil then
		source, v2 = proto.writeTag(source, v2, 15, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.total_down_votes)
	end

	if self.user_vote ~= nil then
		source, v2 = proto.writeTag(source, v2, 16, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, if self.user_vote then 1 else 0)
	end

	if self.is_purchasable ~= nil then
		source, v2 = proto.writeTag(source, v2, 17, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, if self.is_purchasable then 1 else 0)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function GamePassData.decode(buf: buffer)
	local gamePassData = GamePassData.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 3 then
				local price
				price, v2 = proto.readVarIntI64(buf, v2)
				gamePassData.price = price
			elseif tag == 4 then
				local product_id
				product_id, v2 = proto.readVarIntI64(buf, v2)
				gamePassData.product_id = product_id
			elseif tag == 5 then
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)
				gamePassData.is_owned = varInt ~= 0
			elseif tag == 6 then
				local display_icon_image_asset_id
				display_icon_image_asset_id, v2 = proto.readVarIntI64(buf, v2)
				gamePassData.display_icon_image_asset_id = display_icon_image_asset_id
			elseif tag == 9 then
				local user_base_price_in_robux
				user_base_price_in_robux, v2 = proto.readVarIntI64(buf, v2)
				gamePassData.user_base_price_in_robux = user_base_price_in_robux
			elseif tag == 10 then
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)
				gamePassData.is_discounted = varInt ~= 0
			elseif tag == 11 then
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)
				gamePassData.can_configure = varInt ~= 0
			elseif tag == 14 then
				local total_up_votes
				total_up_votes, v2 = proto.readVarIntI64(buf, v2)
				gamePassData.total_up_votes = total_up_votes
			elseif tag == 15 then
				local total_down_votes
				total_down_votes, v2 = proto.readVarIntI64(buf, v2)
				gamePassData.total_down_votes = total_down_votes
			elseif tag == 16 then
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)
				gamePassData.user_vote = varInt ~= 0
			elseif tag == 17 then
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)
				gamePassData.is_purchasable = varInt ~= 0
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				gamePassData.id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				gamePassData.display_name = buffer.tostring(buf2)
			elseif tag == 7 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				gamePassData.display_description = buffer.tostring(buf2)
			elseif tag == 8 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				table.insert(gamePassData.price_discount_details, v.PriceDiscountDetail.decode(buf2))
			elseif tag == 12 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				gamePassData.created_time = timestamp.Timestamp.decode(buf2)
			elseif tag == 13 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				gamePassData.updated_time = timestamp.Timestamp.decode(buf2)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return gamePassData
end

function GamePassData:jsonEncode()
	local v2 = {}

	if self.id ~= nil and self.id ~= "" then
		v2.id = self.id
	end

	if self.display_name ~= nil and self.display_name ~= "" then
		v2.displayName = self.display_name
	end

	if self.price ~= nil and self.price ~= 0 then
		v2.price = self.price
	end

	if self.product_id ~= nil and self.product_id ~= 0 then
		v2.productId = self.product_id
	end

	if self.is_owned then
		v2.isOwned = self.is_owned
	end

	if self.display_icon_image_asset_id ~= nil and self.display_icon_image_asset_id ~= 0 then
		v2.displayIconImageAssetId = self.display_icon_image_asset_id
	end

	if self.display_description ~= nil and self.display_description ~= "" then
		v2.displayDescription = self.display_description
	end

	if self.price_discount_details ~= nil and #self.price_discount_details > 0 then
		local priceDiscountDetails = {}
		for _, price_discount_detail in self.price_discount_details do
			table.insert(priceDiscountDetails, price_discount_detail:jsonEncode())
		end
		v2.priceDiscountDetails = priceDiscountDetails
	end

	if self.user_base_price_in_robux ~= nil and self.user_base_price_in_robux ~= 0 then
		v2.userBasePriceInRobux = self.user_base_price_in_robux
	end

	if self.is_discounted then
		v2.isDiscounted = self.is_discounted
	end

	if self.can_configure then
		v2.canConfigure = self.can_configure
	end

	if self.created_time ~= nil then
		v2.createdTime = self.created_time:jsonEncode()
	end

	if self.updated_time ~= nil then
		v2.updatedTime = self.updated_time:jsonEncode()
	end

	if self.total_up_votes ~= nil then
		v2.totalUpVotes = self.total_up_votes
	end

	if self.total_down_votes ~= nil then
		v2.totalDownVotes = self.total_down_votes
	end

	if self.user_vote ~= nil then
		v2.userVote = self.user_vote
	end

	if self.is_purchasable ~= nil then
		v2.isPurchasable = self.is_purchasable
	end

	return v2
end

function GamePassData:jsonDecode()
	local gamePassData = GamePassData.new()

	if self.id ~= nil then
		gamePassData.id = self.id
	end

	if self.display_name ~= nil then
		gamePassData.display_name = self.display_name
	end

	if self.displayName ~= nil then
		gamePassData.display_name = self.displayName
	end

	if self.price ~= nil then
		gamePassData.price = self.price
	end

	if self.product_id ~= nil then
		gamePassData.product_id = self.product_id
	end

	if self.productId ~= nil then
		gamePassData.product_id = self.productId
	end

	if self.is_owned ~= nil then
		gamePassData.is_owned = self.is_owned
	end

	if self.isOwned ~= nil then
		gamePassData.is_owned = self.isOwned
	end

	if self.display_icon_image_asset_id ~= nil then
		gamePassData.display_icon_image_asset_id = self.display_icon_image_asset_id
	end

	if self.displayIconImageAssetId ~= nil then
		gamePassData.display_icon_image_asset_id = self.displayIconImageAssetId
	end

	if self.display_description ~= nil then
		gamePassData.display_description = self.display_description
	end

	if self.displayDescription ~= nil then
		gamePassData.display_description = self.displayDescription
	end

	if self.price_discount_details ~= nil then
		local price_discount_details = {}
		for _, price_discount_detail in self.price_discount_details do
			table.insert(price_discount_details, v.PriceDiscountDetail.jsonDecode(price_discount_detail))
		end

		gamePassData.price_discount_details = price_discount_details
	end

	if self.priceDiscountDetails ~= nil then
		local price_discount_details = {}
		for _, priceDiscountDetail in self.priceDiscountDetails do
			table.insert(price_discount_details, v.PriceDiscountDetail.jsonDecode(priceDiscountDetail))
		end

		gamePassData.price_discount_details = price_discount_details
	end

	if self.user_base_price_in_robux ~= nil then
		gamePassData.user_base_price_in_robux = self.user_base_price_in_robux
	end

	if self.userBasePriceInRobux ~= nil then
		gamePassData.user_base_price_in_robux = self.userBasePriceInRobux
	end

	if self.is_discounted ~= nil then
		gamePassData.is_discounted = self.is_discounted
	end

	if self.isDiscounted ~= nil then
		gamePassData.is_discounted = self.isDiscounted
	end

	if self.can_configure ~= nil then
		gamePassData.can_configure = self.can_configure
	end

	if self.canConfigure ~= nil then
		gamePassData.can_configure = self.canConfigure
	end

	if self.created_time ~= nil then
		gamePassData.created_time = timestamp.Timestamp.jsonDecode(self.created_time)
	end

	if self.createdTime ~= nil then
		gamePassData.created_time = timestamp.Timestamp.jsonDecode(self.createdTime)
	end

	if self.updated_time ~= nil then
		gamePassData.updated_time = timestamp.Timestamp.jsonDecode(self.updated_time)
	end

	if self.updatedTime ~= nil then
		gamePassData.updated_time = timestamp.Timestamp.jsonDecode(self.updatedTime)
	end

	if self.total_up_votes ~= nil then
		gamePassData.total_up_votes = self.total_up_votes
	end

	if self.totalUpVotes ~= nil then
		gamePassData.total_up_votes = self.totalUpVotes
	end

	if self.total_down_votes ~= nil then
		gamePassData.total_down_votes = self.total_down_votes
	end

	if self.totalDownVotes ~= nil then
		gamePassData.total_down_votes = self.totalDownVotes
	end

	if self.user_vote ~= nil then
		gamePassData.user_vote = self.user_vote
	end

	if self.userVote ~= nil then
		gamePassData.user_vote = self.userVote
	end

	if self.is_purchasable ~= nil then
		gamePassData.is_purchasable = self.is_purchasable
	end

	if self.isPurchasable ~= nil then
		gamePassData.is_purchasable = self.isPurchasable
	end

	return gamePassData
end

GamePassData.descriptor = {
	name = "GamePassData",
	fullName = "roblox.apppageplatform.shared.v1beta1.GamePassData",
}

v.GamePassData = GamePassData

typeRegistry.default:register(v.GamePassData)

return {
	PriceDiscountDetail = v.PriceDiscountDetail,
	GamePassData = v.GamePassData,
}