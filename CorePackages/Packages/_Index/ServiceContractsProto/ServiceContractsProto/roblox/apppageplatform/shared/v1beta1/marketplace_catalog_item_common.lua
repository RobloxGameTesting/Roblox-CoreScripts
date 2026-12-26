local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local MarketplaceCatalogTaxonomyNode = {}
MarketplaceCatalogTaxonomyNode.__index = MarketplaceCatalogTaxonomyNode

function MarketplaceCatalogTaxonomyNode.new(p)
	return setmetatable({
		taxonomy_id = if p == nil or p.taxonomy_id == nil then nil else p.taxonomy_id,
		taxonomy_name = (p == nil or p.taxonomy_name == nil) and "" or p.taxonomy_name,
	}, MarketplaceCatalogTaxonomyNode)
end

function MarketplaceCatalogTaxonomyNode:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.taxonomy_id ~= nil then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.taxonomy_id)
	end

	if self.taxonomy_name ~= nil and self.taxonomy_name ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.taxonomy_name)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function MarketplaceCatalogTaxonomyNode.decode(buf: buffer)
	local marketplaceCatalogTaxonomyNode = MarketplaceCatalogTaxonomyNode.new()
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
				marketplaceCatalogTaxonomyNode.taxonomy_id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				marketplaceCatalogTaxonomyNode.taxonomy_name = buffer.tostring(buf2)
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

	return marketplaceCatalogTaxonomyNode
end

function MarketplaceCatalogTaxonomyNode:jsonEncode()
	local v2 = {}

	if self.taxonomy_id ~= nil then
		v2.taxonomyId = self.taxonomy_id
	end

	if self.taxonomy_name ~= nil and self.taxonomy_name ~= "" then
		v2.taxonomyName = self.taxonomy_name
	end

	return v2
end

function MarketplaceCatalogTaxonomyNode:jsonDecode()
	local marketplaceCatalogTaxonomyNode = MarketplaceCatalogTaxonomyNode.new()

	if self.taxonomy_id ~= nil then
		marketplaceCatalogTaxonomyNode.taxonomy_id = self.taxonomy_id
	end

	if self.taxonomyId ~= nil then
		marketplaceCatalogTaxonomyNode.taxonomy_id = self.taxonomyId
	end

	if self.taxonomy_name ~= nil then
		marketplaceCatalogTaxonomyNode.taxonomy_name = self.taxonomy_name
	end

	if self.taxonomyName ~= nil then
		marketplaceCatalogTaxonomyNode.taxonomy_name = self.taxonomyName
	end

	return marketplaceCatalogTaxonomyNode
end

MarketplaceCatalogTaxonomyNode.descriptor = {
	name = "MarketplaceCatalogTaxonomyNode",
	fullName = "roblox.apppageplatform.shared.v1beta1.MarketplaceCatalogTaxonomyNode",
}

v.MarketplaceCatalogTaxonomyNode = MarketplaceCatalogTaxonomyNode

typeRegistry.default:register(v.MarketplaceCatalogTaxonomyNode)

local MarketplaceCatalogTimedOption = {}
MarketplaceCatalogTimedOption.__index = MarketplaceCatalogTimedOption

function MarketplaceCatalogTimedOption.new(data)
	return setmetatable({
		days = if data == nil or data.days == nil then 0 else data.days,
		price = if data == nil or data.price == nil then 0 else data.price,
		selected = if data == nil or data.selected == nil then nil else data.selected,
	}, MarketplaceCatalogTimedOption)
end

function MarketplaceCatalogTimedOption:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.days ~= nil and self.days ~= 0 then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.days)
	end

	if self.price ~= nil and self.price ~= 0 then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.price)
	end

	if self.selected ~= nil then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, if self.selected then 1 else 0)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function MarketplaceCatalogTimedOption.decode(buf: buffer)
	local marketplaceCatalogTimedOption = MarketplaceCatalogTimedOption.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local days
				days, v2 = proto.readVarIntI32(buf, v2)
				marketplaceCatalogTimedOption.days = days
			elseif tag == 2 then
				local price
				price, v2 = proto.readVarIntI64(buf, v2)
				marketplaceCatalogTimedOption.price = price
			elseif tag == 3 then
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)
				marketplaceCatalogTimedOption.selected = varInt ~= 0
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			local varInt
			varInt, v2 = proto.readVarInt(buf, v2)

			v2 += varInt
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

	return marketplaceCatalogTimedOption
end

function MarketplaceCatalogTimedOption:jsonEncode()
	local v2 = {}

	if self.days ~= nil and self.days ~= 0 then
		v2.days = self.days
	end

	if self.price ~= nil and self.price ~= 0 then
		v2.price = self.price
	end

	if self.selected ~= nil then
		v2.selected = self.selected
	end

	return v2
end

function MarketplaceCatalogTimedOption:jsonDecode()
	local marketplaceCatalogTimedOption = MarketplaceCatalogTimedOption.new()

	if self.days ~= nil then
		marketplaceCatalogTimedOption.days = self.days
	end

	if self.price ~= nil then
		marketplaceCatalogTimedOption.price = self.price
	end

	if self.selected ~= nil then
		marketplaceCatalogTimedOption.selected = self.selected
	end

	return marketplaceCatalogTimedOption
end

MarketplaceCatalogTimedOption.descriptor = {
	name = "MarketplaceCatalogTimedOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.MarketplaceCatalogTimedOption",
}

v.MarketplaceCatalogTimedOption = MarketplaceCatalogTimedOption

typeRegistry.default:register(v.MarketplaceCatalogTimedOption)

local MarketplaceCatalogVariantAttribute = {}
MarketplaceCatalogVariantAttribute.__index = MarketplaceCatalogVariantAttribute

function MarketplaceCatalogVariantAttribute.new(p)
	return setmetatable({
		name = (p == nil or p.name == nil) and "" or p.name,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, MarketplaceCatalogVariantAttribute)
end

function MarketplaceCatalogVariantAttribute:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.name ~= nil and self.name ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.name)
	end

	if self.value ~= nil and self.value ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.value)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function MarketplaceCatalogVariantAttribute.decode(buf: buffer)
	local marketplaceCatalogVariantAttribute = MarketplaceCatalogVariantAttribute.new()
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
				marketplaceCatalogVariantAttribute.name = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				marketplaceCatalogVariantAttribute.value = buffer.tostring(buf2)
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

	return marketplaceCatalogVariantAttribute
end

function MarketplaceCatalogVariantAttribute:jsonEncode()
	local v2 = {}

	if self.name ~= nil and self.name ~= "" then
		v2.name = self.name
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function MarketplaceCatalogVariantAttribute:jsonDecode()
	local marketplaceCatalogVariantAttribute = MarketplaceCatalogVariantAttribute.new()

	if self.name ~= nil then
		marketplaceCatalogVariantAttribute.name = self.name
	end

	if self.value ~= nil then
		marketplaceCatalogVariantAttribute.value = self.value
	end

	return marketplaceCatalogVariantAttribute
end

MarketplaceCatalogVariantAttribute.descriptor = {
	name = "MarketplaceCatalogVariantAttribute",
	fullName = "roblox.apppageplatform.shared.v1beta1.MarketplaceCatalogVariantAttribute",
}

v.MarketplaceCatalogVariantAttribute = MarketplaceCatalogVariantAttribute

typeRegistry.default:register(v.MarketplaceCatalogVariantAttribute)

local MarketplaceCatalogBundledItem = {}
MarketplaceCatalogBundledItem.__index = MarketplaceCatalogBundledItem

function MarketplaceCatalogBundledItem.new(data)
	return setmetatable({
		id = (data == nil or data.id == nil) and "" or data.id,
		asset_type = if data == nil or data.asset_type == nil then nil else data.asset_type,
		type = (data == nil or data.type == nil) and "" or data.type,
	}, MarketplaceCatalogBundledItem)
end

function MarketplaceCatalogBundledItem:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.id ~= nil and self.id ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.id)
	end

	if self.asset_type ~= nil then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.asset_type)
	end

	if self.type ~= nil and self.type ~= "" then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.type)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function MarketplaceCatalogBundledItem.decode(buf: buffer)
	local marketplaceCatalogBundledItem = MarketplaceCatalogBundledItem.new()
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
				marketplaceCatalogBundledItem.id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				marketplaceCatalogBundledItem.asset_type = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				marketplaceCatalogBundledItem.type = buffer.tostring(buf2)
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

	return marketplaceCatalogBundledItem
end

function MarketplaceCatalogBundledItem:jsonEncode()
	local v2 = {}

	if self.id ~= nil and self.id ~= "" then
		v2.id = self.id
	end

	if self.asset_type ~= nil then
		v2.assetType = self.asset_type
	end

	if self.type ~= nil and self.type ~= "" then
		v2.type = self.type
	end

	return v2
end

function MarketplaceCatalogBundledItem:jsonDecode()
	local marketplaceCatalogBundledItem = MarketplaceCatalogBundledItem.new()

	if self.id ~= nil then
		marketplaceCatalogBundledItem.id = self.id
	end

	if self.asset_type ~= nil then
		marketplaceCatalogBundledItem.asset_type = self.asset_type
	end

	if self.assetType ~= nil then
		marketplaceCatalogBundledItem.asset_type = self.assetType
	end

	if self.type ~= nil then
		marketplaceCatalogBundledItem.type = self.type
	end

	return marketplaceCatalogBundledItem
end

MarketplaceCatalogBundledItem.descriptor = {
	name = "MarketplaceCatalogBundledItem",
	fullName = "roblox.apppageplatform.shared.v1beta1.MarketplaceCatalogBundledItem",
}

v.MarketplaceCatalogBundledItem = MarketplaceCatalogBundledItem

typeRegistry.default:register(v.MarketplaceCatalogBundledItem)

local MarketplaceCatalogItemLicensing = {}
MarketplaceCatalogItemLicensing.__index = MarketplaceCatalogItemLicensing

function MarketplaceCatalogItemLicensing.new(data)
	return setmetatable({
		id = if data == nil or data.id == nil then nil else data.id,
		license_type = (data == nil or data.license_type == nil) and "" or data.license_type,
		badge_asset_id = if data == nil or data.badge_asset_id == nil then nil else data.badge_asset_id,
		name = if data == nil or data.name == nil then nil else data.name,
		license_display_name =
			if data == nil or data.license_display_name == nil then nil else data.license_display_name,
	}, MarketplaceCatalogItemLicensing)
end

function MarketplaceCatalogItemLicensing:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.id ~= nil then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.id)
	end

	if self.license_type ~= nil and self.license_type ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.license_type)
	end

	if self.badge_asset_id ~= nil then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.badge_asset_id)
	end

	if self.name ~= nil then
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.name)
	end

	if self.license_display_name ~= nil then
		source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.license_display_name)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function MarketplaceCatalogItemLicensing.decode(buf: buffer)
	local marketplaceCatalogItemLicensing = MarketplaceCatalogItemLicensing.new()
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
				marketplaceCatalogItemLicensing.id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				marketplaceCatalogItemLicensing.license_type = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				marketplaceCatalogItemLicensing.badge_asset_id = buffer.tostring(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				marketplaceCatalogItemLicensing.name = buffer.tostring(buf2)
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				marketplaceCatalogItemLicensing.license_display_name = buffer.tostring(buf2)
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

	return marketplaceCatalogItemLicensing
end

function MarketplaceCatalogItemLicensing:jsonEncode()
	local v2 = {}

	if self.id ~= nil then
		v2.id = self.id
	end

	if self.license_type ~= nil and self.license_type ~= "" then
		v2.licenseType = self.license_type
	end

	if self.badge_asset_id ~= nil then
		v2.badgeAssetId = self.badge_asset_id
	end

	if self.name ~= nil then
		v2.name = self.name
	end

	if self.license_display_name ~= nil then
		v2.licenseDisplayName = self.license_display_name
	end

	return v2
end

function MarketplaceCatalogItemLicensing:jsonDecode()
	local marketplaceCatalogItemLicensing = MarketplaceCatalogItemLicensing.new()

	if self.id ~= nil then
		marketplaceCatalogItemLicensing.id = self.id
	end

	if self.license_type ~= nil then
		marketplaceCatalogItemLicensing.license_type = self.license_type
	end

	if self.licenseType ~= nil then
		marketplaceCatalogItemLicensing.license_type = self.licenseType
	end

	if self.badge_asset_id ~= nil then
		marketplaceCatalogItemLicensing.badge_asset_id = self.badge_asset_id
	end

	if self.badgeAssetId ~= nil then
		marketplaceCatalogItemLicensing.badge_asset_id = self.badgeAssetId
	end

	if self.name ~= nil then
		marketplaceCatalogItemLicensing.name = self.name
	end

	if self.license_display_name ~= nil then
		marketplaceCatalogItemLicensing.license_display_name = self.license_display_name
	end

	if self.licenseDisplayName ~= nil then
		marketplaceCatalogItemLicensing.license_display_name = self.licenseDisplayName
	end

	return marketplaceCatalogItemLicensing
end

MarketplaceCatalogItemLicensing.descriptor = {
	name = "MarketplaceCatalogItemLicensing",
	fullName = "roblox.apppageplatform.shared.v1beta1.MarketplaceCatalogItemLicensing",
}

v.MarketplaceCatalogItemLicensing = MarketplaceCatalogItemLicensing

typeRegistry.default:register(v.MarketplaceCatalogItemLicensing)

return {
	MarketplaceCatalogTaxonomyNode = v.MarketplaceCatalogTaxonomyNode,
	MarketplaceCatalogTimedOption = v.MarketplaceCatalogTimedOption,
	MarketplaceCatalogVariantAttribute = v.MarketplaceCatalogVariantAttribute,
	MarketplaceCatalogBundledItem = v.MarketplaceCatalogBundledItem,
	MarketplaceCatalogItemLicensing = v.MarketplaceCatalogItemLicensing,
}