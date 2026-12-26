local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = {}

local custom_options = require(script.Parent.custom_options)

local marketplace_catalog_item_common = require(script.Parent.marketplace_catalog_item_common)

local MarketplaceBundleData = {}
MarketplaceBundleData.__index = MarketplaceBundleData

function MarketplaceBundleData.new(data)
	return setmetatable({
		id = (data == nil or data.id == nil) and "" or data.id,
		name = (data == nil or data.name == nil) and "" or data.name,
		creator_name = (data == nil or data.creator_name == nil) and "" or data.creator_name,
		creator_has_verified_badge = data ~= nil
			and data.creator_has_verified_badge ~= nil
			and data.creator_has_verified_badge,
		bundle_type = (data == nil or data.bundle_type == nil) and "" or data.bundle_type,
		price = if data == nil or data.price == nil then 0 else data.price,
		description = if data == nil or data.description == nil then nil else data.description,
		creator_id = if data == nil or data.creator_id == nil then nil else data.creator_id,
		creator_type = if data == nil or data.creator_type == nil then nil else data.creator_type,
		creating_universe_id =
			if data == nil or data.creating_universe_id == nil then nil else data.creating_universe_id,
		taxonomy = if data == nil or data.taxonomy == nil then {} else data.taxonomy,
		render_properties = if data == nil or data.render_properties == nil then {} else data.render_properties,
		item_restrictions = if data == nil or data.item_restrictions == nil then {} else data.item_restrictions,
		is_high_definition = if data == nil or data.is_high_definition == nil then nil else data.is_high_definition,
		is_pbr = if data == nil or data.is_pbr == nil then nil else data.is_pbr,
		has_resellers = if data == nil or data.has_resellers == nil then nil else data.has_resellers,
		lowest_price = if data == nil or data.lowest_price == nil then nil else data.lowest_price,
		lowest_resale_price = if data == nil or data.lowest_resale_price == nil then nil else data.lowest_resale_price,
		total_quantity = if data == nil or data.total_quantity == nil then nil else data.total_quantity,
		units_available_for_consumption = if data == nil or data.units_available_for_consumption == nil
			then nil
			else data.units_available_for_consumption,
		favorite_count = if data == nil or data.favorite_count == nil then nil else data.favorite_count,
		timed_options = if data == nil or data.timed_options == nil then {} else data.timed_options,
		collectible_item_id = if data == nil or data.collectible_item_id == nil then nil else data.collectible_item_id,
		is_off_sale = if data == nil or data.is_off_sale == nil then nil else data.is_off_sale,
		sale_location_type = if data == nil or data.sale_location_type == nil then nil else data.sale_location_type,
		item_status = if data == nil or data.item_status == nil then {} else data.item_status,
		price_status = if data == nil or data.price_status == nil then nil else data.price_status,
		product_id = if data == nil or data.product_id == nil then nil else data.product_id,
		owned = if data == nil or data.owned == nil then nil else data.owned,
		is_purchasable = if data == nil or data.is_purchasable == nil then nil else data.is_purchasable,
		variant_attributes = if data == nil or data.variant_attributes == nil then {} else data.variant_attributes,
		genres = if data == nil or data.genres == nil then {} else data.genres,
		bundled_items = if data == nil or data.bundled_items == nil then {} else data.bundled_items,
		is_recolorable = if data == nil or data.is_recolorable == nil then nil else data.is_recolorable,
		licensing = if data == nil or data.licensing == nil then nil else data.licensing,
		original_price = if data == nil or data.original_price == nil then nil else data.original_price,
	}, MarketplaceBundleData)
end

function MarketplaceBundleData:encode(): buffer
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

	if self.creator_name ~= nil and self.creator_name ~= "" then
		source, v = proto.writeTag(source, v, 3, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.creator_name)
	end

	if self.creator_has_verified_badge then
		source, v = proto.writeTag(source, v, 4, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, if self.creator_has_verified_badge then 1 else 0)
	end

	if self.bundle_type ~= nil and self.bundle_type ~= "" then
		source, v = proto.writeTag(source, v, 5, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.bundle_type)
	end

	if self.price ~= nil and self.price ~= 0 then
		source, v = proto.writeTag(source, v, 6, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.price)
	end

	if self.description ~= nil then
		source, v = proto.writeTag(source, v, 7, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.description)
	end

	if self.creator_id ~= nil then
		source, v = proto.writeTag(source, v, 8, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.creator_id)
	end

	if self.creator_type ~= nil then
		source, v = proto.writeTag(source, v, 9, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.creator_type)
	end

	if self.creating_universe_id ~= nil then
		source, v = proto.writeTag(source, v, 10, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.creating_universe_id)
	end

	if self.taxonomy ~= nil and #self.taxonomy > 0 then
		for _, v2 in self.taxonomy do
			local buf = v2:encode()
			source, v = proto.writeTag(source, v, 11, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		end
	end

	if self.render_properties ~= nil and #self.render_properties > 0 then
		for _, render_property in self.render_properties do
			source, v = proto.writeTag(source, v, 12, proto.wireTypes.lengthDelimited)
			source, v = proto.writeString(source, v, render_property)
		end
	end

	if self.item_restrictions ~= nil and #self.item_restrictions > 0 then
		for _, item_restriction in self.item_restrictions do
			source, v = proto.writeTag(source, v, 13, proto.wireTypes.lengthDelimited)
			source, v = proto.writeString(source, v, item_restriction)
		end
	end

	if self.is_high_definition ~= nil then
		source, v = proto.writeTag(source, v, 14, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, if self.is_high_definition then 1 else 0)
	end

	if self.is_pbr ~= nil then
		source, v = proto.writeTag(source, v, 15, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, if self.is_pbr then 1 else 0)
	end

	if self.has_resellers ~= nil then
		source, v = proto.writeTag(source, v, 16, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, if self.has_resellers then 1 else 0)
	end

	if self.lowest_price ~= nil then
		source, v = proto.writeTag(source, v, 17, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.lowest_price)
	end

	if self.lowest_resale_price ~= nil then
		source, v = proto.writeTag(source, v, 18, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.lowest_resale_price)
	end

	if self.total_quantity ~= nil then
		source, v = proto.writeTag(source, v, 19, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.total_quantity)
	end

	if self.units_available_for_consumption ~= nil then
		source, v = proto.writeTag(source, v, 20, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.units_available_for_consumption)
	end

	if self.favorite_count ~= nil then
		source, v = proto.writeTag(source, v, 21, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.favorite_count)
	end

	if self.timed_options ~= nil and #self.timed_options > 0 then
		for _, timed_option in self.timed_options do
			local buf = timed_option:encode()
			source, v = proto.writeTag(source, v, 22, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		end
	end

	if self.collectible_item_id ~= nil then
		source, v = proto.writeTag(source, v, 23, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.collectible_item_id)
	end

	if self.is_off_sale ~= nil then
		source, v = proto.writeTag(source, v, 24, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, if self.is_off_sale then 1 else 0)
	end

	if self.sale_location_type ~= nil then
		source, v = proto.writeTag(source, v, 25, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.sale_location_type)
	end

	if self.item_status ~= nil and #self.item_status > 0 then
		for _, v2 in self.item_status do
			source, v = proto.writeTag(source, v, 26, proto.wireTypes.lengthDelimited)
			source, v = proto.writeString(source, v, v2)
		end
	end

	if self.price_status ~= nil then
		source, v = proto.writeTag(source, v, 27, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.price_status)
	end

	if self.product_id ~= nil then
		source, v = proto.writeTag(source, v, 28, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.product_id)
	end

	if self.owned ~= nil then
		source, v = proto.writeTag(source, v, 29, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, if self.owned then 1 else 0)
	end

	if self.is_purchasable ~= nil then
		source, v = proto.writeTag(source, v, 30, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, if self.is_purchasable then 1 else 0)
	end

	if self.variant_attributes ~= nil and #self.variant_attributes > 0 then
		for _, variant_attribute in self.variant_attributes do
			local buf = variant_attribute:encode()
			source, v = proto.writeTag(source, v, 31, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		end
	end

	if self.genres ~= nil and #self.genres > 0 then
		for _, genre in self.genres do
			source, v = proto.writeTag(source, v, 32, proto.wireTypes.lengthDelimited)
			source, v = proto.writeString(source, v, genre)
		end
	end

	if self.bundled_items ~= nil and #self.bundled_items > 0 then
		for _, bundled_item in self.bundled_items do
			local buf = bundled_item:encode()
			source, v = proto.writeTag(source, v, 33, proto.wireTypes.lengthDelimited)
			source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
		end
	end

	if self.is_recolorable ~= nil then
		source, v = proto.writeTag(source, v, 34, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, if self.is_recolorable then 1 else 0)
	end

	if self.licensing ~= nil then
		local buf = self.licensing:encode()
		source, v = proto.writeTag(source, v, 35, proto.wireTypes.lengthDelimited)
		source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
	end

	if self.original_price ~= nil then
		source, v = proto.writeTag(source, v, 36, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.original_price)
	end

	local buf = buffer.create(v)
	buffer.copy(buf, 0, source, 0, v)
	return buf
end

function MarketplaceBundleData.decode(buf: buffer)
	local marketplaceBundleData = MarketplaceBundleData.new()
	local v = 0

	while v < buffer.len(buf) do
		local tag, v2
		tag, v2, v = proto.readTag(buf, v)

		if v2 == proto.wireTypes.varint then
			if tag == 4 then
				local varInt
				varInt, v = proto.readVarInt(buf, v)
				marketplaceBundleData.creator_has_verified_badge = varInt ~= 0
			elseif tag == 6 then
				local price
				price, v = proto.readVarIntI64(buf, v)
				marketplaceBundleData.price = price
			elseif tag == 14 then
				local varInt
				varInt, v = proto.readVarInt(buf, v)
				marketplaceBundleData.is_high_definition = varInt ~= 0
			elseif tag == 15 then
				local varInt
				varInt, v = proto.readVarInt(buf, v)
				marketplaceBundleData.is_pbr = varInt ~= 0
			elseif tag == 16 then
				local varInt
				varInt, v = proto.readVarInt(buf, v)
				marketplaceBundleData.has_resellers = varInt ~= 0
			elseif tag == 17 then
				local lowest_price
				lowest_price, v = proto.readVarIntI64(buf, v)
				marketplaceBundleData.lowest_price = lowest_price
			elseif tag == 18 then
				local lowest_resale_price
				lowest_resale_price, v = proto.readVarIntI64(buf, v)
				marketplaceBundleData.lowest_resale_price = lowest_resale_price
			elseif tag == 19 then
				local total_quantity
				total_quantity, v = proto.readVarIntI64(buf, v)
				marketplaceBundleData.total_quantity = total_quantity
			elseif tag == 20 then
				local units_available_for_consumption
				units_available_for_consumption, v = proto.readVarIntI64(buf, v)
				marketplaceBundleData.units_available_for_consumption = units_available_for_consumption
			elseif tag == 21 then
				local favorite_count
				favorite_count, v = proto.readVarIntI32(buf, v)
				marketplaceBundleData.favorite_count = favorite_count
			elseif tag == 24 then
				local varInt
				varInt, v = proto.readVarInt(buf, v)
				marketplaceBundleData.is_off_sale = varInt ~= 0
			elseif tag == 29 then
				local varInt
				varInt, v = proto.readVarInt(buf, v)
				marketplaceBundleData.owned = varInt ~= 0
			elseif tag == 30 then
				local varInt
				varInt, v = proto.readVarInt(buf, v)
				marketplaceBundleData.is_purchasable = varInt ~= 0
			elseif tag == 34 then
				local varInt
				varInt, v = proto.readVarInt(buf, v)
				marketplaceBundleData.is_recolorable = varInt ~= 0
			elseif tag == 36 then
				local original_price
				original_price, v = proto.readVarIntI64(buf, v)
				marketplaceBundleData.original_price = original_price
			else
				local _, v3 = proto.readVarInt(buf, v)
				v = v3
			end
		elseif v2 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				marketplaceBundleData.id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				marketplaceBundleData.name = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				marketplaceBundleData.creator_name = buffer.tostring(buf2)
			elseif tag == 5 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				marketplaceBundleData.bundle_type = buffer.tostring(buf2)
			elseif tag == 7 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				marketplaceBundleData.description = buffer.tostring(buf2)
			elseif tag == 8 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				marketplaceBundleData.creator_id = buffer.tostring(buf2)
			elseif tag == 9 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				marketplaceBundleData.creator_type = buffer.tostring(buf2)
			elseif tag == 10 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				marketplaceBundleData.creating_universe_id = buffer.tostring(buf2)
			elseif tag == 11 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				table.insert(
					marketplaceBundleData.taxonomy,
					marketplace_catalog_item_common.MarketplaceCatalogTaxonomyNode.decode(buf2)
				)
			elseif tag == 12 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				table.insert(marketplaceBundleData.render_properties, buffer.tostring(buf2))
			elseif tag == 13 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				table.insert(marketplaceBundleData.item_restrictions, buffer.tostring(buf2))
			elseif tag == 22 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				table.insert(
					marketplaceBundleData.timed_options,
					marketplace_catalog_item_common.MarketplaceCatalogTimedOption.decode(buf2)
				)
			elseif tag == 23 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				marketplaceBundleData.collectible_item_id = buffer.tostring(buf2)
			elseif tag == 25 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				marketplaceBundleData.sale_location_type = buffer.tostring(buf2)
			elseif tag == 26 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				table.insert(marketplaceBundleData.item_status, buffer.tostring(buf2))
			elseif tag == 27 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				marketplaceBundleData.price_status = buffer.tostring(buf2)
			elseif tag == 28 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				marketplaceBundleData.product_id = buffer.tostring(buf2)
			elseif tag == 31 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				table.insert(
					marketplaceBundleData.variant_attributes,
					marketplace_catalog_item_common.MarketplaceCatalogVariantAttribute.decode(buf2)
				)
			elseif tag == 32 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				table.insert(marketplaceBundleData.genres, buffer.tostring(buf2))
			elseif tag == 33 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				table.insert(
					marketplaceBundleData.bundled_items,
					marketplace_catalog_item_common.MarketplaceCatalogBundledItem.decode(buf2)
				)
			elseif tag == 35 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				marketplaceBundleData.licensing = marketplace_catalog_item_common.MarketplaceCatalogItemLicensing.decode(
					buf2
				)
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

	return marketplaceBundleData
end

function MarketplaceBundleData:jsonEncode()
	local v = {}

	if self.id ~= nil and self.id ~= "" then
		v.id = self.id
	end

	if self.name ~= nil and self.name ~= "" then
		v.name = self.name
	end

	if self.creator_name ~= nil and self.creator_name ~= "" then
		v.creatorName = self.creator_name
	end

	if self.creator_has_verified_badge then
		v.creatorHasVerifiedBadge = self.creator_has_verified_badge
	end

	if self.bundle_type ~= nil and self.bundle_type ~= "" then
		v.bundleType = self.bundle_type
	end

	if self.price ~= nil and self.price ~= 0 then
		v.price = self.price
	end

	if self.description ~= nil then
		v.description = self.description
	end

	if self.creator_id ~= nil then
		v.creatorId = self.creator_id
	end

	if self.creator_type ~= nil then
		v.creatorType = self.creator_type
	end

	if self.creating_universe_id ~= nil then
		v.creatingUniverseId = self.creating_universe_id
	end

	if self.taxonomy ~= nil and #self.taxonomy > 0 then
		local taxonomy = {}
		for _, v2 in self.taxonomy do
			table.insert(taxonomy, v2:jsonEncode())
		end
		v.taxonomy = taxonomy
	end

	if self.render_properties ~= nil and #self.render_properties > 0 then
		local renderProperties = {}
		for _, render_property in self.render_properties do
			table.insert(renderProperties, render_property)
		end
		v.renderProperties = renderProperties
	end

	if self.item_restrictions ~= nil and #self.item_restrictions > 0 then
		local itemRestrictions = {}
		for _, item_restriction in self.item_restrictions do
			table.insert(itemRestrictions, item_restriction)
		end
		v.itemRestrictions = itemRestrictions
	end

	if self.is_high_definition ~= nil then
		v.isHighDefinition = self.is_high_definition
	end

	if self.is_pbr ~= nil then
		v.isPbr = self.is_pbr
	end

	if self.has_resellers ~= nil then
		v.hasResellers = self.has_resellers
	end

	if self.lowest_price ~= nil then
		v.lowestPrice = self.lowest_price
	end

	if self.lowest_resale_price ~= nil then
		v.lowestResalePrice = self.lowest_resale_price
	end

	if self.total_quantity ~= nil then
		v.totalQuantity = self.total_quantity
	end

	if self.units_available_for_consumption ~= nil then
		v.unitsAvailableForConsumption = self.units_available_for_consumption
	end

	if self.favorite_count ~= nil then
		v.favoriteCount = self.favorite_count
	end

	if self.timed_options ~= nil and #self.timed_options > 0 then
		local timedOptions = {}
		for _, timed_option in self.timed_options do
			table.insert(timedOptions, timed_option:jsonEncode())
		end
		v.timedOptions = timedOptions
	end

	if self.collectible_item_id ~= nil then
		v.collectibleItemId = self.collectible_item_id
	end

	if self.is_off_sale ~= nil then
		v.isOffSale = self.is_off_sale
	end

	if self.sale_location_type ~= nil then
		v.saleLocationType = self.sale_location_type
	end

	if self.item_status ~= nil and #self.item_status > 0 then
		local itemStatus = {}
		for _, v2 in self.item_status do
			table.insert(itemStatus, v2)
		end
		v.itemStatus = itemStatus
	end

	if self.price_status ~= nil then
		v.priceStatus = self.price_status
	end

	if self.product_id ~= nil then
		v.productId = self.product_id
	end

	if self.owned ~= nil then
		v.owned = self.owned
	end

	if self.is_purchasable ~= nil then
		v.isPurchasable = self.is_purchasable
	end

	if self.variant_attributes ~= nil and #self.variant_attributes > 0 then
		local variantAttributes = {}
		for _, variant_attribute in self.variant_attributes do
			table.insert(variantAttributes, variant_attribute:jsonEncode())
		end
		v.variantAttributes = variantAttributes
	end

	if self.genres ~= nil and #self.genres > 0 then
		local genres = {}
		for _, genre in self.genres do
			table.insert(genres, genre)
		end
		v.genres = genres
	end

	if self.bundled_items ~= nil and #self.bundled_items > 0 then
		local bundledItems = {}
		for _, bundled_item in self.bundled_items do
			table.insert(bundledItems, bundled_item:jsonEncode())
		end
		v.bundledItems = bundledItems
	end

	if self.is_recolorable ~= nil then
		v.isRecolorable = self.is_recolorable
	end

	if self.licensing ~= nil then
		v.licensing = self.licensing:jsonEncode()
	end

	if self.original_price ~= nil then
		v.originalPrice = self.original_price
	end

	return v
end

function MarketplaceBundleData:jsonDecode()
	local marketplaceBundleData = MarketplaceBundleData.new()

	if self.id ~= nil then
		marketplaceBundleData.id = self.id
	end

	if self.name ~= nil then
		marketplaceBundleData.name = self.name
	end

	if self.creator_name ~= nil then
		marketplaceBundleData.creator_name = self.creator_name
	end

	if self.creatorName ~= nil then
		marketplaceBundleData.creator_name = self.creatorName
	end

	if self.creator_has_verified_badge ~= nil then
		marketplaceBundleData.creator_has_verified_badge = self.creator_has_verified_badge
	end

	if self.creatorHasVerifiedBadge ~= nil then
		marketplaceBundleData.creator_has_verified_badge = self.creatorHasVerifiedBadge
	end

	if self.bundle_type ~= nil then
		marketplaceBundleData.bundle_type = self.bundle_type
	end

	if self.bundleType ~= nil then
		marketplaceBundleData.bundle_type = self.bundleType
	end

	if self.price ~= nil then
		marketplaceBundleData.price = self.price
	end

	if self.description ~= nil then
		marketplaceBundleData.description = self.description
	end

	if self.creator_id ~= nil then
		marketplaceBundleData.creator_id = self.creator_id
	end

	if self.creatorId ~= nil then
		marketplaceBundleData.creator_id = self.creatorId
	end

	if self.creator_type ~= nil then
		marketplaceBundleData.creator_type = self.creator_type
	end

	if self.creatorType ~= nil then
		marketplaceBundleData.creator_type = self.creatorType
	end

	if self.creating_universe_id ~= nil then
		marketplaceBundleData.creating_universe_id = self.creating_universe_id
	end

	if self.creatingUniverseId ~= nil then
		marketplaceBundleData.creating_universe_id = self.creatingUniverseId
	end

	if self.taxonomy ~= nil then
		local taxonomy = {}
		for _, v in self.taxonomy do
			table.insert(
				taxonomy,
				marketplace_catalog_item_common.MarketplaceCatalogTaxonomyNode.jsonDecode(v)
			)
		end

		marketplaceBundleData.taxonomy = taxonomy
	end

	if self.render_properties ~= nil then
		local render_properties = {}
		for _, render_property in self.render_properties do
			table.insert(render_properties, render_property)
		end

		marketplaceBundleData.render_properties = render_properties
	end

	if self.renderProperties ~= nil then
		local render_properties = {}
		for _, renderProperty in self.renderProperties do
			table.insert(render_properties, renderProperty)
		end

		marketplaceBundleData.render_properties = render_properties
	end

	if self.item_restrictions ~= nil then
		local item_restrictions = {}
		for _, item_restriction in self.item_restrictions do
			table.insert(item_restrictions, item_restriction)
		end

		marketplaceBundleData.item_restrictions = item_restrictions
	end

	if self.itemRestrictions ~= nil then
		local item_restrictions = {}
		for _, itemRestriction in self.itemRestrictions do
			table.insert(item_restrictions, itemRestriction)
		end

		marketplaceBundleData.item_restrictions = item_restrictions
	end

	if self.is_high_definition ~= nil then
		marketplaceBundleData.is_high_definition = self.is_high_definition
	end

	if self.isHighDefinition ~= nil then
		marketplaceBundleData.is_high_definition = self.isHighDefinition
	end

	if self.is_pbr ~= nil then
		marketplaceBundleData.is_pbr = self.is_pbr
	end

	if self.isPbr ~= nil then
		marketplaceBundleData.is_pbr = self.isPbr
	end

	if self.has_resellers ~= nil then
		marketplaceBundleData.has_resellers = self.has_resellers
	end

	if self.hasResellers ~= nil then
		marketplaceBundleData.has_resellers = self.hasResellers
	end

	if self.lowest_price ~= nil then
		marketplaceBundleData.lowest_price = self.lowest_price
	end

	if self.lowestPrice ~= nil then
		marketplaceBundleData.lowest_price = self.lowestPrice
	end

	if self.lowest_resale_price ~= nil then
		marketplaceBundleData.lowest_resale_price = self.lowest_resale_price
	end

	if self.lowestResalePrice ~= nil then
		marketplaceBundleData.lowest_resale_price = self.lowestResalePrice
	end

	if self.total_quantity ~= nil then
		marketplaceBundleData.total_quantity = self.total_quantity
	end

	if self.totalQuantity ~= nil then
		marketplaceBundleData.total_quantity = self.totalQuantity
	end

	if self.units_available_for_consumption ~= nil then
		marketplaceBundleData.units_available_for_consumption = self.units_available_for_consumption
	end

	if self.unitsAvailableForConsumption ~= nil then
		marketplaceBundleData.units_available_for_consumption = self.unitsAvailableForConsumption
	end

	if self.favorite_count ~= nil then
		marketplaceBundleData.favorite_count = self.favorite_count
	end

	if self.favoriteCount ~= nil then
		marketplaceBundleData.favorite_count = self.favoriteCount
	end

	if self.timed_options ~= nil then
		local timed_options = {}
		for _, timed_option in self.timed_options do
			table.insert(
				timed_options,
				marketplace_catalog_item_common.MarketplaceCatalogTimedOption.jsonDecode(
					timed_option
				)
			)
		end

		marketplaceBundleData.timed_options = timed_options
	end

	if self.timedOptions ~= nil then
		local timed_options = {}
		for _, timedOption in self.timedOptions do
			table.insert(
				timed_options,
				marketplace_catalog_item_common.MarketplaceCatalogTimedOption.jsonDecode(
					timedOption
				)
			)
		end

		marketplaceBundleData.timed_options = timed_options
	end

	if self.collectible_item_id ~= nil then
		marketplaceBundleData.collectible_item_id = self.collectible_item_id
	end

	if self.collectibleItemId ~= nil then
		marketplaceBundleData.collectible_item_id = self.collectibleItemId
	end

	if self.is_off_sale ~= nil then
		marketplaceBundleData.is_off_sale = self.is_off_sale
	end

	if self.isOffSale ~= nil then
		marketplaceBundleData.is_off_sale = self.isOffSale
	end

	if self.sale_location_type ~= nil then
		marketplaceBundleData.sale_location_type = self.sale_location_type
	end

	if self.saleLocationType ~= nil then
		marketplaceBundleData.sale_location_type = self.saleLocationType
	end

	if self.item_status ~= nil then
		local item_status = {}
		for _, v in self.item_status do
			table.insert(item_status, v)
		end

		marketplaceBundleData.item_status = item_status
	end

	if self.itemStatus ~= nil then
		local item_status = {}
		for _, v in self.itemStatus do
			table.insert(item_status, v)
		end

		marketplaceBundleData.item_status = item_status
	end

	if self.price_status ~= nil then
		marketplaceBundleData.price_status = self.price_status
	end

	if self.priceStatus ~= nil then
		marketplaceBundleData.price_status = self.priceStatus
	end

	if self.product_id ~= nil then
		marketplaceBundleData.product_id = self.product_id
	end

	if self.productId ~= nil then
		marketplaceBundleData.product_id = self.productId
	end

	if self.owned ~= nil then
		marketplaceBundleData.owned = self.owned
	end

	if self.is_purchasable ~= nil then
		marketplaceBundleData.is_purchasable = self.is_purchasable
	end

	if self.isPurchasable ~= nil then
		marketplaceBundleData.is_purchasable = self.isPurchasable
	end

	if self.variant_attributes ~= nil then
		local variant_attributes = {}
		for _, variant_attribute in self.variant_attributes do
			table.insert(
				variant_attributes,
				marketplace_catalog_item_common.MarketplaceCatalogVariantAttribute.jsonDecode(
					variant_attribute
				)
			)
		end

		marketplaceBundleData.variant_attributes = variant_attributes
	end

	if self.variantAttributes ~= nil then
		local variant_attributes = {}
		for _, variantAttribute in self.variantAttributes do
			table.insert(
				variant_attributes,
				marketplace_catalog_item_common.MarketplaceCatalogVariantAttribute.jsonDecode(
					variantAttribute
				)
			)
		end

		marketplaceBundleData.variant_attributes = variant_attributes
	end

	if self.genres ~= nil then
		local genres = {}
		for _, genre in self.genres do
			table.insert(genres, genre)
		end

		marketplaceBundleData.genres = genres
	end

	if self.bundled_items ~= nil then
		local bundled_items = {}
		for _, bundled_item in self.bundled_items do
			table.insert(
				bundled_items,
				marketplace_catalog_item_common.MarketplaceCatalogBundledItem.jsonDecode(
					bundled_item
				)
			)
		end

		marketplaceBundleData.bundled_items = bundled_items
	end

	if self.bundledItems ~= nil then
		local bundled_items = {}
		for _, bundledItem in self.bundledItems do
			table.insert(
				bundled_items,
				marketplace_catalog_item_common.MarketplaceCatalogBundledItem.jsonDecode(
					bundledItem
				)
			)
		end

		marketplaceBundleData.bundled_items = bundled_items
	end

	if self.is_recolorable ~= nil then
		marketplaceBundleData.is_recolorable = self.is_recolorable
	end

	if self.isRecolorable ~= nil then
		marketplaceBundleData.is_recolorable = self.isRecolorable
	end

	if self.licensing ~= nil then
		marketplaceBundleData.licensing = marketplace_catalog_item_common.MarketplaceCatalogItemLicensing.jsonDecode(
			self.licensing
		)
	end

	if self.original_price ~= nil then
		marketplaceBundleData.original_price = self.original_price
	end

	if self.originalPrice ~= nil then
		marketplaceBundleData.original_price = self.originalPrice
	end

	return marketplaceBundleData
end

MarketplaceBundleData.descriptor = {
	name = "MarketplaceBundleData",
	fullName = "roblox.apppageplatform.shared.v1beta1.MarketplaceBundleData",
}

v.MarketplaceBundleData = MarketplaceBundleData

typeRegistry.default:register(v.MarketplaceBundleData)

return { MarketplaceBundleData = v.MarketplaceBundleData }