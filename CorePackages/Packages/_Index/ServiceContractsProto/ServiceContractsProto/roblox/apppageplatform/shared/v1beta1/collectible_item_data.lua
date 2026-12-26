local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local CollectibleItemCreator = {}
CollectibleItemCreator.__index = CollectibleItemCreator

function CollectibleItemCreator.new(data)
	return setmetatable({
		id = if data == nil or data.id == nil then nil else data.id,
		name = if data == nil or data.name == nil then nil else data.name,
		type = if data == nil or data.type == nil then nil else data.type,
		target_id = if data == nil or data.target_id == nil then nil else data.target_id,
		has_verified_badge = if data == nil or data.has_verified_badge == nil then nil else data.has_verified_badge,
	}, CollectibleItemCreator)
end

function CollectibleItemCreator:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.id ~= nil then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.id)
	end

	if self.name ~= nil then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.name)
	end

	if self.type ~= nil then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.type)
	end

	if self.target_id ~= nil then
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.target_id)
	end

	if self.has_verified_badge ~= nil then
		source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, if self.has_verified_badge then 1 else 0)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function CollectibleItemCreator.decode(buf: buffer)
	local collectibleItemCreator = CollectibleItemCreator.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 5 then
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)
				collectibleItemCreator.has_verified_badge = varInt ~= 0
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				collectibleItemCreator.id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				collectibleItemCreator.name = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				collectibleItemCreator.type = buffer.tostring(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				collectibleItemCreator.target_id = buffer.tostring(buf2)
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

	return collectibleItemCreator
end

function CollectibleItemCreator:jsonEncode()
	local v2 = {}

	if self.id ~= nil then
		v2.id = self.id
	end

	if self.name ~= nil then
		v2.name = self.name
	end

	if self.type ~= nil then
		v2.type = self.type
	end

	if self.target_id ~= nil then
		v2.targetId = self.target_id
	end

	if self.has_verified_badge ~= nil then
		v2.hasVerifiedBadge = self.has_verified_badge
	end

	return v2
end

function CollectibleItemCreator:jsonDecode()
	local collectibleItemCreator = CollectibleItemCreator.new()

	if self.id ~= nil then
		collectibleItemCreator.id = self.id
	end

	if self.name ~= nil then
		collectibleItemCreator.name = self.name
	end

	if self.type ~= nil then
		collectibleItemCreator.type = self.type
	end

	if self.target_id ~= nil then
		collectibleItemCreator.target_id = self.target_id
	end

	if self.targetId ~= nil then
		collectibleItemCreator.target_id = self.targetId
	end

	if self.has_verified_badge ~= nil then
		collectibleItemCreator.has_verified_badge = self.has_verified_badge
	end

	if self.hasVerifiedBadge ~= nil then
		collectibleItemCreator.has_verified_badge = self.hasVerifiedBadge
	end

	return collectibleItemCreator
end

CollectibleItemCreator.descriptor = {
	name = "CollectibleItemCreator",
	fullName = "roblox.apppageplatform.shared.v1beta1.CollectibleItemCreator",
}

v.CollectibleItemCreator = CollectibleItemCreator

typeRegistry.default:register(v.CollectibleItemCreator)

local CollectibleItemExperience = {}
CollectibleItemExperience.__index = CollectibleItemExperience

function CollectibleItemExperience.new(data)
	return setmetatable({
		id = (data == nil or data.id == nil) and "" or data.id,
		name = if data == nil or data.name == nil then nil else data.name,
		detail_page_link = if data == nil or data.detail_page_link == nil then nil else data.detail_page_link,
	}, CollectibleItemExperience)
end

function CollectibleItemExperience:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.id ~= nil and self.id ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.id)
	end

	if self.name ~= nil then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.name)
	end

	if self.detail_page_link ~= nil then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.detail_page_link)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function CollectibleItemExperience.decode(buf: buffer)
	local collectibleItemExperience = CollectibleItemExperience.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				collectibleItemExperience.id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				collectibleItemExperience.name = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				collectibleItemExperience.detail_page_link = buffer.tostring(buf2)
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

	return collectibleItemExperience
end

function CollectibleItemExperience:jsonEncode()
	local v2 = {}

	if self.id ~= nil and self.id ~= "" then
		v2.id = self.id
	end

	if self.name ~= nil then
		v2.name = self.name
	end

	if self.detail_page_link ~= nil then
		v2.detailPageLink = self.detail_page_link
	end

	return v2
end

function CollectibleItemExperience:jsonDecode()
	local collectibleItemExperience = CollectibleItemExperience.new()

	if self.id ~= nil then
		collectibleItemExperience.id = self.id
	end

	if self.name ~= nil then
		collectibleItemExperience.name = self.name
	end

	if self.detail_page_link ~= nil then
		collectibleItemExperience.detail_page_link = self.detail_page_link
	end

	if self.detailPageLink ~= nil then
		collectibleItemExperience.detail_page_link = self.detailPageLink
	end

	return collectibleItemExperience
end

CollectibleItemExperience.descriptor = {
	name = "CollectibleItemExperience",
	fullName = "roblox.apppageplatform.shared.v1beta1.CollectibleItemExperience",
}

v.CollectibleItemExperience = CollectibleItemExperience

typeRegistry.default:register(v.CollectibleItemExperience)

local CollectibleItemData = {}
CollectibleItemData.__index = CollectibleItemData

function CollectibleItemData.new(data)
	return setmetatable({
		id = (data == nil or data.id == nil) and "" or data.id,
		collectible_product_id =
			if data == nil or data.collectible_product_id == nil then nil else data.collectible_product_id,
		name = if data == nil or data.name == nil then nil else data.name,
		description = if data == nil or data.description == nil then nil else data.description,
		creator = if data == nil or data.creator == nil then nil else data.creator,
		price = if data == nil or data.price == nil then nil else data.price,
		lowest_price = if data == nil or data.lowest_price == nil then nil else data.lowest_price,
		units_available_for_consumption = if data == nil or data.units_available_for_consumption == nil
			then nil
			else data.units_available_for_consumption,
		offsale_deadline = if data == nil or data.offsale_deadline == nil then nil else data.offsale_deadline,
		asset_stock = if data == nil or data.asset_stock == nil then nil else data.asset_stock,
		has_resellers = if data == nil or data.has_resellers == nil then nil else data.has_resellers,
		universe_ids = if data == nil or data.universe_ids == nil then {} else data.universe_ids,
		sale_location_type = if data == nil or data.sale_location_type == nil then nil else data.sale_location_type,
		quantity_limit_per_user =
			if data == nil or data.quantity_limit_per_user == nil then nil else data.quantity_limit_per_user,
		resale_restriction = if data == nil or data.resale_restriction == nil then nil else data.resale_restriction,
		lowest_available_resale_product_id = if data == nil or data.lowest_available_resale_product_id == nil
			then nil
			else data.lowest_available_resale_product_id,
		lowest_available_resale_item_instance_id = if data == nil or data.lowest_available_resale_item_instance_id == nil
			then nil
			else data.lowest_available_resale_item_instance_id,
		experiences = if data == nil or data.experiences == nil then {} else data.experiences,
	}, CollectibleItemData)
end

function CollectibleItemData:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.id ~= nil and self.id ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.id)
	end

	if self.collectible_product_id ~= nil then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.collectible_product_id)
	end

	if self.name ~= nil then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.name)
	end

	if self.description ~= nil then
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.description)
	end

	if self.creator ~= nil then
		local buf = self.creator:encode()
		source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.price ~= nil then
		source, v2 = proto.writeTag(source, v2, 6, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.price)
	end

	if self.lowest_price ~= nil then
		source, v2 = proto.writeTag(source, v2, 7, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.lowest_price)
	end

	if self.units_available_for_consumption ~= nil then
		source, v2 = proto.writeTag(source, v2, 8, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.units_available_for_consumption)
	end

	if self.offsale_deadline ~= nil then
		source, v2 = proto.writeTag(source, v2, 9, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.offsale_deadline)
	end

	if self.asset_stock ~= nil then
		source, v2 = proto.writeTag(source, v2, 10, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.asset_stock)
	end

	if self.has_resellers ~= nil then
		source, v2 = proto.writeTag(source, v2, 11, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, if self.has_resellers then 1 else 0)
	end

	if self.universe_ids ~= nil and #self.universe_ids > 0 then
		for _, universe_id in self.universe_ids do
			source, v2 = proto.writeTag(source, v2, 12, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, universe_id)
		end
	end

	if self.sale_location_type ~= nil then
		source, v2 = proto.writeTag(source, v2, 13, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.sale_location_type)
	end

	if self.quantity_limit_per_user ~= nil then
		source, v2 = proto.writeTag(source, v2, 14, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.quantity_limit_per_user)
	end

	if self.resale_restriction ~= nil then
		source, v2 = proto.writeTag(source, v2, 15, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.resale_restriction)
	end

	if self.lowest_available_resale_product_id ~= nil then
		source, v2 = proto.writeTag(source, v2, 16, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.lowest_available_resale_product_id)
	end

	if self.lowest_available_resale_item_instance_id ~= nil then
		source, v2 = proto.writeTag(source, v2, 17, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.lowest_available_resale_item_instance_id)
	end

	if self.experiences ~= nil and #self.experiences > 0 then
		for _, experience in self.experiences do
			local buf = experience:encode()
			source, v2 = proto.writeTag(source, v2, 18, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function CollectibleItemData.decode(buf: buffer)
	local collectibleItemData = CollectibleItemData.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 6 then
				local price
				price, v2 = proto.readVarIntI64(buf, v2)
				collectibleItemData.price = price
			elseif tag == 7 then
				local lowest_price
				lowest_price, v2 = proto.readVarIntI64(buf, v2)
				collectibleItemData.lowest_price = lowest_price
			elseif tag == 8 then
				local units_available_for_consumption
				units_available_for_consumption, v2 = proto.readVarIntI64(buf, v2)
				collectibleItemData.units_available_for_consumption = units_available_for_consumption
			elseif tag == 10 then
				local asset_stock
				asset_stock, v2 = proto.readVarIntI64(buf, v2)
				collectibleItemData.asset_stock = asset_stock
			elseif tag == 11 then
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)
				collectibleItemData.has_resellers = varInt ~= 0
			elseif tag == 14 then
				local quantity_limit_per_user
				quantity_limit_per_user, v2 = proto.readVarIntI32(buf, v2)
				collectibleItemData.quantity_limit_per_user = quantity_limit_per_user
			elseif tag == 15 then
				local resale_restriction
				resale_restriction, v2 = proto.readVarIntI32(buf, v2)
				collectibleItemData.resale_restriction = resale_restriction
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				collectibleItemData.id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				collectibleItemData.collectible_product_id = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				collectibleItemData.name = buffer.tostring(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				collectibleItemData.description = buffer.tostring(buf2)
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				collectibleItemData.creator = v.CollectibleItemCreator.decode(buf2)
			elseif tag == 9 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				collectibleItemData.offsale_deadline = buffer.tostring(buf2)
			elseif tag == 12 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				table.insert(collectibleItemData.universe_ids, buffer.tostring(buf2))
			elseif tag == 13 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				collectibleItemData.sale_location_type = buffer.tostring(buf2)
			elseif tag == 16 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				collectibleItemData.lowest_available_resale_product_id = buffer.tostring(buf2)
			elseif tag == 17 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				collectibleItemData.lowest_available_resale_item_instance_id = buffer.tostring(buf2)
			elseif tag == 18 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				table.insert(collectibleItemData.experiences, v.CollectibleItemExperience.decode(buf2))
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

	return collectibleItemData
end

function CollectibleItemData:jsonEncode()
	local v2 = {}

	if self.id ~= nil and self.id ~= "" then
		v2.id = self.id
	end

	if self.collectible_product_id ~= nil then
		v2.collectibleProductId = self.collectible_product_id
	end

	if self.name ~= nil then
		v2.name = self.name
	end

	if self.description ~= nil then
		v2.description = self.description
	end

	if self.creator ~= nil then
		v2.creator = self.creator:jsonEncode()
	end

	if self.price ~= nil then
		v2.price = self.price
	end

	if self.lowest_price ~= nil then
		v2.lowestPrice = self.lowest_price
	end

	if self.units_available_for_consumption ~= nil then
		v2.unitsAvailableForConsumption = self.units_available_for_consumption
	end

	if self.offsale_deadline ~= nil then
		v2.offsaleDeadline = self.offsale_deadline
	end

	if self.asset_stock ~= nil then
		v2.assetStock = self.asset_stock
	end

	if self.has_resellers ~= nil then
		v2.hasResellers = self.has_resellers
	end

	if self.universe_ids ~= nil and #self.universe_ids > 0 then
		local universeIds = {}
		for _, universe_id in self.universe_ids do
			table.insert(universeIds, universe_id)
		end
		v2.universeIds = universeIds
	end

	if self.sale_location_type ~= nil then
		v2.saleLocationType = self.sale_location_type
	end

	if self.quantity_limit_per_user ~= nil then
		v2.quantityLimitPerUser = self.quantity_limit_per_user
	end

	if self.resale_restriction ~= nil then
		v2.resaleRestriction = self.resale_restriction
	end

	if self.lowest_available_resale_product_id ~= nil then
		v2.lowestAvailableResaleProductId = self.lowest_available_resale_product_id
	end

	if self.lowest_available_resale_item_instance_id ~= nil then
		v2.lowestAvailableResaleItemInstanceId = self.lowest_available_resale_item_instance_id
	end

	if self.experiences ~= nil and #self.experiences > 0 then
		local experiences = {}
		for _, experience in self.experiences do
			table.insert(experiences, experience:jsonEncode())
		end
		v2.experiences = experiences
	end

	return v2
end

function CollectibleItemData:jsonDecode()
	local collectibleItemData = CollectibleItemData.new()

	if self.id ~= nil then
		collectibleItemData.id = self.id
	end

	if self.collectible_product_id ~= nil then
		collectibleItemData.collectible_product_id = self.collectible_product_id
	end

	if self.collectibleProductId ~= nil then
		collectibleItemData.collectible_product_id = self.collectibleProductId
	end

	if self.name ~= nil then
		collectibleItemData.name = self.name
	end

	if self.description ~= nil then
		collectibleItemData.description = self.description
	end

	if self.creator ~= nil then
		collectibleItemData.creator = v.CollectibleItemCreator.jsonDecode(self.creator)
	end

	if self.price ~= nil then
		collectibleItemData.price = self.price
	end

	if self.lowest_price ~= nil then
		collectibleItemData.lowest_price = self.lowest_price
	end

	if self.lowestPrice ~= nil then
		collectibleItemData.lowest_price = self.lowestPrice
	end

	if self.units_available_for_consumption ~= nil then
		collectibleItemData.units_available_for_consumption = self.units_available_for_consumption
	end

	if self.unitsAvailableForConsumption ~= nil then
		collectibleItemData.units_available_for_consumption = self.unitsAvailableForConsumption
	end

	if self.offsale_deadline ~= nil then
		collectibleItemData.offsale_deadline = self.offsale_deadline
	end

	if self.offsaleDeadline ~= nil then
		collectibleItemData.offsale_deadline = self.offsaleDeadline
	end

	if self.asset_stock ~= nil then
		collectibleItemData.asset_stock = self.asset_stock
	end

	if self.assetStock ~= nil then
		collectibleItemData.asset_stock = self.assetStock
	end

	if self.has_resellers ~= nil then
		collectibleItemData.has_resellers = self.has_resellers
	end

	if self.hasResellers ~= nil then
		collectibleItemData.has_resellers = self.hasResellers
	end

	if self.universe_ids ~= nil then
		local universe_ids = {}
		for _, universe_id in self.universe_ids do
			table.insert(universe_ids, universe_id)
		end

		collectibleItemData.universe_ids = universe_ids
	end

	if self.universeIds ~= nil then
		local universe_ids = {}
		for _, universeId in self.universeIds do
			table.insert(universe_ids, universeId)
		end

		collectibleItemData.universe_ids = universe_ids
	end

	if self.sale_location_type ~= nil then
		collectibleItemData.sale_location_type = self.sale_location_type
	end

	if self.saleLocationType ~= nil then
		collectibleItemData.sale_location_type = self.saleLocationType
	end

	if self.quantity_limit_per_user ~= nil then
		collectibleItemData.quantity_limit_per_user = self.quantity_limit_per_user
	end

	if self.quantityLimitPerUser ~= nil then
		collectibleItemData.quantity_limit_per_user = self.quantityLimitPerUser
	end

	if self.resale_restriction ~= nil then
		collectibleItemData.resale_restriction = self.resale_restriction
	end

	if self.resaleRestriction ~= nil then
		collectibleItemData.resale_restriction = self.resaleRestriction
	end

	if self.lowest_available_resale_product_id ~= nil then
		collectibleItemData.lowest_available_resale_product_id = self.lowest_available_resale_product_id
	end

	if self.lowestAvailableResaleProductId ~= nil then
		collectibleItemData.lowest_available_resale_product_id = self.lowestAvailableResaleProductId
	end

	if self.lowest_available_resale_item_instance_id ~= nil then
		collectibleItemData.lowest_available_resale_item_instance_id = self.lowest_available_resale_item_instance_id
	end

	if self.lowestAvailableResaleItemInstanceId ~= nil then
		collectibleItemData.lowest_available_resale_item_instance_id = self.lowestAvailableResaleItemInstanceId
	end

	if self.experiences ~= nil then
		local experiences = {}
		for _, experience in self.experiences do
			table.insert(experiences, v.CollectibleItemExperience.jsonDecode(experience))
		end

		collectibleItemData.experiences = experiences
	end

	return collectibleItemData
end

CollectibleItemData.descriptor = {
	name = "CollectibleItemData",
	fullName = "roblox.apppageplatform.shared.v1beta1.CollectibleItemData",
}

v.CollectibleItemData = CollectibleItemData

typeRegistry.default:register(v.CollectibleItemData)

return {
	CollectibleItemCreator = v.CollectibleItemCreator,
	CollectibleItemExperience = v.CollectibleItemExperience,
	CollectibleItemData = v.CollectibleItemData,
}