local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = {}

local MarketplaceCatalogCategoryData = {}
MarketplaceCatalogCategoryData.__index = MarketplaceCatalogCategoryData

function MarketplaceCatalogCategoryData.new(data)
	return setmetatable({
		id = (data == nil or data.id == nil) and "" or data.id,
		title = (data == nil or data.title == nil) and "" or data.title,
		name = (data == nil or data.name == nil) and "" or data.name,
		taxonomy_id = (data == nil or data.taxonomy_id == nil) and "" or data.taxonomy_id,
		buttons_enabled = if data == nil or data.buttons_enabled == nil then {} else data.buttons_enabled,
		subcategories = if data == nil or data.subcategories == nil then {} else data.subcategories,
		default_subcategory_id = (data == nil or data.default_subcategory_id == nil) and ""
			or data.default_subcategory_id,
		asset_types = if data == nil or data.asset_types == nil then {} else data.asset_types,
		bundle_types = if data == nil or data.bundle_types == nil then {} else data.bundle_types,
		can_animate_camera_based_mood = data ~= nil
			and data.can_animate_camera_based_mood ~= nil
			and data.can_animate_camera_based_mood,
		camera_focus = (data == nil or data.camera_focus == nil) and "" or data.camera_focus,
		camera_zoom_radius = if data == nil or data.camera_zoom_radius == nil then 0 else data.camera_zoom_radius,
		tile_type = (data == nil or data.tile_type == nil) and "" or data.tile_type,
		looks_widget_context_for_organic_content = (
			data == nil
			or data.looks_widget_context_for_organic_content == nil
		)
			and ""
			or data.looks_widget_context_for_organic_content,
		time_to_refresh = if data == nil or data.time_to_refresh == nil then 0 else data.time_to_refresh,
		category_id = if data == nil or data.category_id == nil then 0 else data.category_id,
		subcategory_id = if data == nil or data.subcategory_id == nil then 0 else data.subcategory_id,
	}, MarketplaceCatalogCategoryData)
end

function MarketplaceCatalogCategoryData:encode(): buffer
	local source = buffer.create(0)
	local v = 0

	if self.id ~= nil and self.id ~= "" then
		source, v = proto.writeTag(source, v, 1, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.id)
	end

	if self.title ~= nil and self.title ~= "" then
		source, v = proto.writeTag(source, v, 2, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.title)
	end

	if self.name ~= nil and self.name ~= "" then
		source, v = proto.writeTag(source, v, 3, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.name)
	end

	if self.taxonomy_id ~= nil and self.taxonomy_id ~= "" then
		source, v = proto.writeTag(source, v, 4, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.taxonomy_id)
	end

	if self.buttons_enabled ~= nil and #self.buttons_enabled > 0 then
		for _, v2 in self.buttons_enabled do
			source, v = proto.writeTag(source, v, 5, proto.wireTypes.lengthDelimited)
			source, v = proto.writeString(source, v, v2)
		end
	end

	if self.subcategories ~= nil and #self.subcategories > 0 then
		for _, subcategory in self.subcategories do
			source, v = proto.writeTag(source, v, 6, proto.wireTypes.lengthDelimited)
			source, v = proto.writeString(source, v, subcategory)
		end
	end

	if self.default_subcategory_id ~= nil and self.default_subcategory_id ~= "" then
		source, v = proto.writeTag(source, v, 7, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.default_subcategory_id)
	end

	if self.asset_types ~= nil and #self.asset_types > 0 then
		for _, asset_type in self.asset_types do
			source, v = proto.writeTag(source, v, 8, proto.wireTypes.lengthDelimited)
			source, v = proto.writeString(source, v, asset_type)
		end
	end

	if self.bundle_types ~= nil and #self.bundle_types > 0 then
		for _, bundle_type in self.bundle_types do
			source, v = proto.writeTag(source, v, 9, proto.wireTypes.lengthDelimited)
			source, v = proto.writeString(source, v, bundle_type)
		end
	end

	if self.can_animate_camera_based_mood then
		source, v = proto.writeTag(source, v, 10, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, if self.can_animate_camera_based_mood then 1 else 0)
	end

	if self.camera_focus ~= nil and self.camera_focus ~= "" then
		source, v = proto.writeTag(source, v, 11, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.camera_focus)
	end

	if self.camera_zoom_radius ~= nil and self.camera_zoom_radius ~= 0 then
		source, v = proto.writeTag(source, v, 12, proto.wireTypes.i32)
		source, v = proto.writeFloat(source, v, self.camera_zoom_radius)
	end

	if self.tile_type ~= nil and self.tile_type ~= "" then
		source, v = proto.writeTag(source, v, 13, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.tile_type)
	end

	if self.looks_widget_context_for_organic_content ~= nil and self.looks_widget_context_for_organic_content ~= "" then
		source, v = proto.writeTag(source, v, 14, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.looks_widget_context_for_organic_content)
	end

	if self.time_to_refresh ~= nil and self.time_to_refresh ~= 0 then
		source, v = proto.writeTag(source, v, 15, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.time_to_refresh)
	end

	if self.category_id ~= nil and self.category_id ~= 0 then
		source, v = proto.writeTag(source, v, 16, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.category_id)
	end

	if self.subcategory_id ~= nil and self.subcategory_id ~= 0 then
		source, v = proto.writeTag(source, v, 17, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.subcategory_id)
	end

	local buf = buffer.create(v)
	buffer.copy(buf, 0, source, 0, v)
	return buf
end

function MarketplaceCatalogCategoryData.decode(buf: buffer)
	local marketplaceCatalogCategoryData = MarketplaceCatalogCategoryData.new()
	local v = 0

	while v < buffer.len(buf) do
		local tag, v2
		tag, v2, v = proto.readTag(buf, v)

		if v2 == proto.wireTypes.varint then
			if tag == 10 then
				local varInt
				varInt, v = proto.readVarInt(buf, v)
				marketplaceCatalogCategoryData.can_animate_camera_based_mood = varInt ~= 0
			elseif tag == 15 then
				local time_to_refresh
				time_to_refresh, v = proto.readVarIntI64(buf, v)
				marketplaceCatalogCategoryData.time_to_refresh = time_to_refresh
			elseif tag == 16 then
				local category_id
				category_id, v = proto.readVarIntI64(buf, v)
				marketplaceCatalogCategoryData.category_id = category_id
			elseif tag == 17 then
				local subcategory_id
				subcategory_id, v = proto.readVarIntI64(buf, v)
				marketplaceCatalogCategoryData.subcategory_id = subcategory_id
			else
				local _, v3 = proto.readVarInt(buf, v)
				v = v3
			end
		elseif v2 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				marketplaceCatalogCategoryData.id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				marketplaceCatalogCategoryData.title = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				marketplaceCatalogCategoryData.name = buffer.tostring(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				marketplaceCatalogCategoryData.taxonomy_id = buffer.tostring(buf2)
			elseif tag == 5 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				table.insert(marketplaceCatalogCategoryData.buttons_enabled, buffer.tostring(buf2))
			elseif tag == 6 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				table.insert(marketplaceCatalogCategoryData.subcategories, buffer.tostring(buf2))
			elseif tag == 7 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				marketplaceCatalogCategoryData.default_subcategory_id = buffer.tostring(buf2)
			elseif tag == 8 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				table.insert(marketplaceCatalogCategoryData.asset_types, buffer.tostring(buf2))
			elseif tag == 9 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				table.insert(marketplaceCatalogCategoryData.bundle_types, buffer.tostring(buf2))
			elseif tag == 11 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				marketplaceCatalogCategoryData.camera_focus = buffer.tostring(buf2)
			elseif tag == 13 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				marketplaceCatalogCategoryData.tile_type = buffer.tostring(buf2)
			elseif tag == 14 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				marketplaceCatalogCategoryData.looks_widget_context_for_organic_content = buffer.tostring(buf2)
			else
				local varInt
				varInt, v = proto.readVarInt(buf, v)

				v += varInt
			end
		elseif v2 == proto.wireTypes.i32 then
			if tag == 12 then
				local camera_zoom_radius
				camera_zoom_radius, v = proto.readFloat(buf, v)
				marketplaceCatalogCategoryData.camera_zoom_radius = camera_zoom_radius
			else
				local _, v3 = proto.readFixed32(buf, v)
				v = v3
			end
		elseif v2 == proto.wireTypes.i64 then
			local _, v3 = proto.readFixed64(buf, v)
			v = v3
		else
			error("Unsupported wire type: " .. v2)
		end
	end

	return marketplaceCatalogCategoryData
end

function MarketplaceCatalogCategoryData:jsonEncode()
	local v = {}

	if self.id ~= nil and self.id ~= "" then
		v.id = self.id
	end

	if self.title ~= nil and self.title ~= "" then
		v.title = self.title
	end

	if self.name ~= nil and self.name ~= "" then
		v.name = self.name
	end

	if self.taxonomy_id ~= nil and self.taxonomy_id ~= "" then
		v.taxonomyId = self.taxonomy_id
	end

	if self.buttons_enabled ~= nil and #self.buttons_enabled > 0 then
		local buttonsEnabled = {}
		for _, v2 in self.buttons_enabled do
			table.insert(buttonsEnabled, v2)
		end
		v.buttonsEnabled = buttonsEnabled
	end

	if self.subcategories ~= nil and #self.subcategories > 0 then
		local subcategories = {}
		for _, subcategory in self.subcategories do
			table.insert(subcategories, subcategory)
		end
		v.subcategories = subcategories
	end

	if self.default_subcategory_id ~= nil and self.default_subcategory_id ~= "" then
		v.defaultSubcategoryId = self.default_subcategory_id
	end

	if self.asset_types ~= nil and #self.asset_types > 0 then
		local assetTypes = {}
		for _, asset_type in self.asset_types do
			table.insert(assetTypes, asset_type)
		end
		v.assetTypes = assetTypes
	end

	if self.bundle_types ~= nil and #self.bundle_types > 0 then
		local bundleTypes = {}
		for _, bundle_type in self.bundle_types do
			table.insert(bundleTypes, bundle_type)
		end
		v.bundleTypes = bundleTypes
	end

	if self.can_animate_camera_based_mood then
		v.canAnimateCameraBasedMood = self.can_animate_camera_based_mood
	end

	if self.camera_focus ~= nil and self.camera_focus ~= "" then
		v.cameraFocus = self.camera_focus
	end

	if self.camera_zoom_radius ~= nil and self.camera_zoom_radius ~= 0 then
		v.cameraZoomRadius = proto.json.serializeNumber(self.camera_zoom_radius)
	end

	if self.tile_type ~= nil and self.tile_type ~= "" then
		v.tileType = self.tile_type
	end

	if self.looks_widget_context_for_organic_content ~= nil and self.looks_widget_context_for_organic_content ~= "" then
		v.looksWidgetContextForOrganicContent = self.looks_widget_context_for_organic_content
	end

	if self.time_to_refresh ~= nil and self.time_to_refresh ~= 0 then
		v.timeToRefresh = self.time_to_refresh
	end

	if self.category_id ~= nil and self.category_id ~= 0 then
		v.categoryId = self.category_id
	end

	if self.subcategory_id ~= nil and self.subcategory_id ~= 0 then
		v.subcategoryId = self.subcategory_id
	end

	return v
end

function MarketplaceCatalogCategoryData:jsonDecode()
	local marketplaceCatalogCategoryData = MarketplaceCatalogCategoryData.new()

	if self.id ~= nil then
		marketplaceCatalogCategoryData.id = self.id
	end

	if self.title ~= nil then
		marketplaceCatalogCategoryData.title = self.title
	end

	if self.name ~= nil then
		marketplaceCatalogCategoryData.name = self.name
	end

	if self.taxonomy_id ~= nil then
		marketplaceCatalogCategoryData.taxonomy_id = self.taxonomy_id
	end

	if self.taxonomyId ~= nil then
		marketplaceCatalogCategoryData.taxonomy_id = self.taxonomyId
	end

	if self.buttons_enabled ~= nil then
		local buttons_enabled = {}
		for _, v in self.buttons_enabled do
			table.insert(buttons_enabled, v)
		end

		marketplaceCatalogCategoryData.buttons_enabled = buttons_enabled
	end

	if self.buttonsEnabled ~= nil then
		local buttons_enabled = {}
		for _, v in self.buttonsEnabled do
			table.insert(buttons_enabled, v)
		end

		marketplaceCatalogCategoryData.buttons_enabled = buttons_enabled
	end

	if self.subcategories ~= nil then
		local subcategories = {}
		for _, subcategory in self.subcategories do
			table.insert(subcategories, subcategory)
		end

		marketplaceCatalogCategoryData.subcategories = subcategories
	end

	if self.default_subcategory_id ~= nil then
		marketplaceCatalogCategoryData.default_subcategory_id = self.default_subcategory_id
	end

	if self.defaultSubcategoryId ~= nil then
		marketplaceCatalogCategoryData.default_subcategory_id = self.defaultSubcategoryId
	end

	if self.asset_types ~= nil then
		local asset_types = {}
		for _, asset_type in self.asset_types do
			table.insert(asset_types, asset_type)
		end

		marketplaceCatalogCategoryData.asset_types = asset_types
	end

	if self.assetTypes ~= nil then
		local asset_types = {}
		for _, assetType in self.assetTypes do
			table.insert(asset_types, assetType)
		end

		marketplaceCatalogCategoryData.asset_types = asset_types
	end

	if self.bundle_types ~= nil then
		local bundle_types = {}
		for _, bundle_type in self.bundle_types do
			table.insert(bundle_types, bundle_type)
		end

		marketplaceCatalogCategoryData.bundle_types = bundle_types
	end

	if self.bundleTypes ~= nil then
		local bundle_types = {}
		for _, bundleType in self.bundleTypes do
			table.insert(bundle_types, bundleType)
		end

		marketplaceCatalogCategoryData.bundle_types = bundle_types
	end

	if self.can_animate_camera_based_mood ~= nil then
		marketplaceCatalogCategoryData.can_animate_camera_based_mood = self.can_animate_camera_based_mood
	end

	if self.canAnimateCameraBasedMood ~= nil then
		marketplaceCatalogCategoryData.can_animate_camera_based_mood = self.canAnimateCameraBasedMood
	end

	if self.camera_focus ~= nil then
		marketplaceCatalogCategoryData.camera_focus = self.camera_focus
	end

	if self.cameraFocus ~= nil then
		marketplaceCatalogCategoryData.camera_focus = self.cameraFocus
	end

	if self.camera_zoom_radius ~= nil then
		marketplaceCatalogCategoryData.camera_zoom_radius = proto.json.deserializeNumber(self.camera_zoom_radius)
	end

	if self.cameraZoomRadius ~= nil then
		marketplaceCatalogCategoryData.camera_zoom_radius = proto.json.deserializeNumber(self.cameraZoomRadius)
	end

	if self.tile_type ~= nil then
		marketplaceCatalogCategoryData.tile_type = self.tile_type
	end

	if self.tileType ~= nil then
		marketplaceCatalogCategoryData.tile_type = self.tileType
	end

	if self.looks_widget_context_for_organic_content ~= nil then
		marketplaceCatalogCategoryData.looks_widget_context_for_organic_content = self.looks_widget_context_for_organic_content
	end

	if self.looksWidgetContextForOrganicContent ~= nil then
		marketplaceCatalogCategoryData.looks_widget_context_for_organic_content = self.looksWidgetContextForOrganicContent
	end

	if self.time_to_refresh ~= nil then
		marketplaceCatalogCategoryData.time_to_refresh = self.time_to_refresh
	end

	if self.timeToRefresh ~= nil then
		marketplaceCatalogCategoryData.time_to_refresh = self.timeToRefresh
	end

	if self.category_id ~= nil then
		marketplaceCatalogCategoryData.category_id = self.category_id
	end

	if self.categoryId ~= nil then
		marketplaceCatalogCategoryData.category_id = self.categoryId
	end

	if self.subcategory_id ~= nil then
		marketplaceCatalogCategoryData.subcategory_id = self.subcategory_id
	end

	if self.subcategoryId ~= nil then
		marketplaceCatalogCategoryData.subcategory_id = self.subcategoryId
	end

	return marketplaceCatalogCategoryData
end

MarketplaceCatalogCategoryData.descriptor = {
	name = "MarketplaceCatalogCategoryData",
	fullName = "roblox.apppageplatform.shared.v1beta1.MarketplaceCatalogCategoryData",
}

v.MarketplaceCatalogCategoryData = MarketplaceCatalogCategoryData

typeRegistry.default:register(v.MarketplaceCatalogCategoryData)

return { MarketplaceCatalogCategoryData = v.MarketplaceCatalogCategoryData }