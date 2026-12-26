local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local background_layer = require(script.Parent.background_layer)

local CatalogSortContentData = {}
CatalogSortContentData.__index = CatalogSortContentData

function CatalogSortContentData.new(data)
	return setmetatable({
		id = (data == nil or data.id == nil) and "" or data.id,
		type = (data == nil or data.type == nil) and "" or data.type,
		encrypted_ad_tracking_data =
			if data == nil or data.encrypted_ad_tracking_data == nil then nil else data.encrypted_ad_tracking_data,
	}, CatalogSortContentData)
end

function CatalogSortContentData:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.id ~= nil and self.id ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.id)
	end

	if self.type ~= nil and self.type ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.type)
	end

	if self.encrypted_ad_tracking_data ~= nil then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.encrypted_ad_tracking_data)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function CatalogSortContentData.decode(buf: buffer)
	local catalogSortContentData = CatalogSortContentData.new()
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
				catalogSortContentData.id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				catalogSortContentData.type = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				catalogSortContentData.encrypted_ad_tracking_data = buffer.tostring(buf2)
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

	return catalogSortContentData
end

function CatalogSortContentData:jsonEncode()
	local v2 = {}

	if self.id ~= nil and self.id ~= "" then
		v2.id = self.id
	end

	if self.type ~= nil and self.type ~= "" then
		v2.type = self.type
	end

	if self.encrypted_ad_tracking_data ~= nil then
		v2.encryptedAdTrackingData = self.encrypted_ad_tracking_data
	end

	return v2
end

function CatalogSortContentData:jsonDecode()
	local catalogSortContentData = CatalogSortContentData.new()

	if self.id ~= nil then
		catalogSortContentData.id = self.id
	end

	if self.type ~= nil then
		catalogSortContentData.type = self.type
	end

	if self.encrypted_ad_tracking_data ~= nil then
		catalogSortContentData.encrypted_ad_tracking_data = self.encrypted_ad_tracking_data
	end

	if self.encryptedAdTrackingData ~= nil then
		catalogSortContentData.encrypted_ad_tracking_data = self.encryptedAdTrackingData
	end

	return catalogSortContentData
end

CatalogSortContentData.descriptor = {
	name = "CatalogSortContentData",
	fullName = "roblox.apppageplatform.shared.v1beta1.CatalogSortContentData",
}

v.CatalogSortContentData = CatalogSortContentData

typeRegistry.default:register(v.CatalogSortContentData)

local CatalogSortCardItemFooter = {}
CatalogSortCardItemFooter.__index = CatalogSortCardItemFooter

function CatalogSortCardItemFooter.new(p)
	return setmetatable({
		content_type = (p == nil or p.content_type == nil) and "" or p.content_type,
	}, CatalogSortCardItemFooter)
end

function CatalogSortCardItemFooter:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.content_type ~= nil and self.content_type ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.content_type)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function CatalogSortCardItemFooter.decode(buf: buffer)
	local catalogSortCardItemFooter = CatalogSortCardItemFooter.new()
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
				catalogSortCardItemFooter.content_type = buffer.tostring(buf2)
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

	return catalogSortCardItemFooter
end

function CatalogSortCardItemFooter:jsonEncode()
	local v2 = {}

	if self.content_type ~= nil and self.content_type ~= "" then
		v2.contentType = self.content_type
	end

	return v2
end

function CatalogSortCardItemFooter:jsonDecode()
	local catalogSortCardItemFooter = CatalogSortCardItemFooter.new()

	if self.content_type ~= nil then
		catalogSortCardItemFooter.content_type = self.content_type
	end

	if self.contentType ~= nil then
		catalogSortCardItemFooter.content_type = self.contentType
	end

	return catalogSortCardItemFooter
end

CatalogSortCardItemFooter.descriptor = {
	name = "CatalogSortCardItemFooter",
	fullName = "roblox.apppageplatform.shared.v1beta1.CatalogSortCardItemFooter",
}

v.CatalogSortCardItemFooter = CatalogSortCardItemFooter

typeRegistry.default:register(v.CatalogSortCardItemFooter)

local CatalogSortCardStyle = {}
CatalogSortCardStyle.__index = CatalogSortCardStyle

function CatalogSortCardStyle.new(p)
	return setmetatable({
		thumbnail_aspect_ratio = (p == nil or p.thumbnail_aspect_ratio == nil) and "" or p.thumbnail_aspect_ratio,
		background_layers = if p == nil or p.background_layers == nil then {} else p.background_layers,
	}, CatalogSortCardStyle)
end

function CatalogSortCardStyle:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.thumbnail_aspect_ratio ~= nil and self.thumbnail_aspect_ratio ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.thumbnail_aspect_ratio)
	end

	if self.background_layers ~= nil and #self.background_layers > 0 then
		for _, background_layer in self.background_layers do
			local buf = background_layer:encode()
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function CatalogSortCardStyle.decode(buf: buffer)
	local catalogSortCardStyle = CatalogSortCardStyle.new()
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
				catalogSortCardStyle.thumbnail_aspect_ratio = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				table.insert(
					catalogSortCardStyle.background_layers,
					background_layer.BackgroundLayer.decode(buf2)
				)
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

	return catalogSortCardStyle
end

function CatalogSortCardStyle:jsonEncode()
	local v2 = {}

	if self.thumbnail_aspect_ratio ~= nil and self.thumbnail_aspect_ratio ~= "" then
		v2.thumbnailAspectRatio = self.thumbnail_aspect_ratio
	end

	if self.background_layers ~= nil and #self.background_layers > 0 then
		local backgroundLayers = {}
		for _, background_layer in self.background_layers do
			table.insert(backgroundLayers, background_layer:jsonEncode())
		end
		v2.backgroundLayers = backgroundLayers
	end

	return v2
end

function CatalogSortCardStyle:jsonDecode()
	local catalogSortCardStyle = CatalogSortCardStyle.new()

	if self.thumbnail_aspect_ratio ~= nil then
		catalogSortCardStyle.thumbnail_aspect_ratio = self.thumbnail_aspect_ratio
	end

	if self.thumbnailAspectRatio ~= nil then
		catalogSortCardStyle.thumbnail_aspect_ratio = self.thumbnailAspectRatio
	end

	if self.background_layers ~= nil then
		local background_layers = {}
		for _, background_layer2 in self.background_layers do
			table.insert(
				background_layers,
				background_layer.BackgroundLayer.jsonDecode(background_layer2)
			)
		end

		catalogSortCardStyle.background_layers = background_layers
	end

	if self.backgroundLayers ~= nil then
		local background_layers = {}
		for _, backgroundLayer in self.backgroundLayers do
			table.insert(
				background_layers,
				background_layer.BackgroundLayer.jsonDecode(backgroundLayer)
			)
		end

		catalogSortCardStyle.background_layers = background_layers
	end

	return catalogSortCardStyle
end

CatalogSortCardStyle.descriptor = {
	name = "CatalogSortCardStyle",
	fullName = "roblox.apppageplatform.shared.v1beta1.CatalogSortCardStyle",
}

v.CatalogSortCardStyle = CatalogSortCardStyle

typeRegistry.default:register(v.CatalogSortCardStyle)

local CatalogSortData = {}
CatalogSortData.__index = CatalogSortData

function CatalogSortData.new(data)
	return setmetatable({
		id = (data == nil or data.id == nil) and "" or data.id,
		type = (data == nil or data.type == nil) and "" or data.type,
		hydration_priority = if data == nil or data.hydration_priority == nil then 0 else data.hydration_priority,
		hydration_count = if data == nil or data.hydration_count == nil then 0 else data.hydration_count,
		content = if data == nil or data.content == nil then {} else data.content,
		preview_columns = if data == nil or data.preview_columns == nil then 0 else data.preview_columns,
		title = (data == nil or data.title == nil) and "" or data.title,
		description = (data == nil or data.description == nil) and "" or data.description,
		card_style = if data == nil or data.card_style == nil then nil else data.card_style,
		card_footers = if data == nil or data.card_footers == nil then {} else data.card_footers,
		tag_id = (data == nil or data.tag_id == nil) and "" or data.tag_id,
		preview_columns_by_screen_size = if data == nil or data.preview_columns_by_screen_size == nil
			then {}
			else data.preview_columns_by_screen_size,
	}, CatalogSortData)
end

function CatalogSortData:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.id ~= nil and self.id ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.id)
	end

	if self.type ~= nil and self.type ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.type)
	end

	if self.hydration_priority ~= nil and self.hydration_priority ~= 0 then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.hydration_priority)
	end

	if self.hydration_count ~= nil and self.hydration_count ~= 0 then
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.hydration_count)
	end

	if self.content ~= nil and #self.content > 0 then
		for _, v3 in self.content do
			local buf = v3:encode()
			source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	if self.preview_columns ~= nil and self.preview_columns ~= 0 then
		source, v2 = proto.writeTag(source, v2, 6, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.preview_columns)
	end

	if self.title ~= nil and self.title ~= "" then
		source, v2 = proto.writeTag(source, v2, 7, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.title)
	end

	if self.description ~= nil and self.description ~= "" then
		source, v2 = proto.writeTag(source, v2, 8, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.description)
	end

	if self.card_style ~= nil then
		local buf = self.card_style:encode()
		source, v2 = proto.writeTag(source, v2, 9, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.card_footers ~= nil and #self.card_footers > 0 then
		for _, card_footer in self.card_footers do
			local buf = card_footer:encode()
			source, v2 = proto.writeTag(source, v2, 10, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	if self.tag_id ~= nil and self.tag_id ~= "" then
		source, v2 = proto.writeTag(source, v2, 11, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.tag_id)
	end

	if self.preview_columns_by_screen_size ~= nil and next(self.preview_columns_by_screen_size) ~= nil then
		for k, v3 in self.preview_columns_by_screen_size do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.varint)
			v4, v5 = proto.writeVarInt(v4, v5, v3)
			source, v2 = proto.writeTag(source, v2, 12, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function CatalogSortData.decode(buf: buffer)
	local catalogSortData = CatalogSortData.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 3 then
				local hydration_priority
				hydration_priority, v2 = proto.readVarIntI32(buf, v2)
				catalogSortData.hydration_priority = hydration_priority
			elseif tag == 4 then
				local hydration_count
				hydration_count, v2 = proto.readVarIntI32(buf, v2)
				catalogSortData.hydration_count = hydration_count
			elseif tag == 6 then
				local preview_columns
				preview_columns, v2 = proto.readVarIntI64(buf, v2)
				catalogSortData.preview_columns = preview_columns
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				catalogSortData.id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				catalogSortData.type = buffer.tostring(buf2)
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				table.insert(catalogSortData.content, v.CatalogSortContentData.decode(buf2))
			elseif tag == 7 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				catalogSortData.title = buffer.tostring(buf2)
			elseif tag == 8 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				catalogSortData.description = buffer.tostring(buf2)
			elseif tag == 9 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				catalogSortData.card_style = v.CatalogSortCardStyle.decode(buf2)
			elseif tag == 10 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				table.insert(catalogSortData.card_footers, v.CatalogSortCardItemFooter.decode(buf2))
			elseif tag == 11 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				catalogSortData.tag_id = buffer.tostring(buf2)
			elseif tag == 12 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.CatalogSortData_PreviewColumnsByScreenSizeEntry.decode(buf2)

				catalogSortData.preview_columns_by_screen_size[decoded.key or ""] = decoded.value or 0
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

	return catalogSortData
end

function CatalogSortData:jsonEncode()
	local v2 = {}

	if self.id ~= nil and self.id ~= "" then
		v2.id = self.id
	end

	if self.type ~= nil and self.type ~= "" then
		v2.type = self.type
	end

	if self.hydration_priority ~= nil and self.hydration_priority ~= 0 then
		v2.hydrationPriority = self.hydration_priority
	end

	if self.hydration_count ~= nil and self.hydration_count ~= 0 then
		v2.hydrationCount = self.hydration_count
	end

	if self.content ~= nil and #self.content > 0 then
		local content = {}
		for _, v3 in self.content do
			table.insert(content, v3:jsonEncode())
		end
		v2.content = content
	end

	if self.preview_columns ~= nil and self.preview_columns ~= 0 then
		v2.previewColumns = self.preview_columns
	end

	if self.title ~= nil and self.title ~= "" then
		v2.title = self.title
	end

	if self.description ~= nil and self.description ~= "" then
		v2.description = self.description
	end

	if self.card_style ~= nil then
		v2.cardStyle = self.card_style:jsonEncode()
	end

	if self.card_footers ~= nil and #self.card_footers > 0 then
		local cardFooters = {}
		for _, card_footer in self.card_footers do
			table.insert(cardFooters, card_footer:jsonEncode())
		end
		v2.cardFooters = cardFooters
	end

	if self.tag_id ~= nil and self.tag_id ~= "" then
		v2.tagId = self.tag_id
	end

	if self.preview_columns_by_screen_size ~= nil and next(self.preview_columns_by_screen_size) ~= nil then
		local previewColumnsByScreenSize = {}
		for k, previewColumn in self.preview_columns_by_screen_size do
			previewColumnsByScreenSize[k] = previewColumn
		end
		v2.previewColumnsByScreenSize = previewColumnsByScreenSize
	end

	return v2
end

function CatalogSortData:jsonDecode()
	local catalogSortData = CatalogSortData.new()

	if self.id ~= nil then
		catalogSortData.id = self.id
	end

	if self.type ~= nil then
		catalogSortData.type = self.type
	end

	if self.hydration_priority ~= nil then
		catalogSortData.hydration_priority = self.hydration_priority
	end

	if self.hydrationPriority ~= nil then
		catalogSortData.hydration_priority = self.hydrationPriority
	end

	if self.hydration_count ~= nil then
		catalogSortData.hydration_count = self.hydration_count
	end

	if self.hydrationCount ~= nil then
		catalogSortData.hydration_count = self.hydrationCount
	end

	if self.content ~= nil then
		local content = {}
		for _, v2 in self.content do
			table.insert(content, v.CatalogSortContentData.jsonDecode(v2))
		end

		catalogSortData.content = content
	end

	if self.preview_columns ~= nil then
		catalogSortData.preview_columns = self.preview_columns
	end

	if self.previewColumns ~= nil then
		catalogSortData.preview_columns = self.previewColumns
	end

	if self.title ~= nil then
		catalogSortData.title = self.title
	end

	if self.description ~= nil then
		catalogSortData.description = self.description
	end

	if self.card_style ~= nil then
		catalogSortData.card_style = v.CatalogSortCardStyle.jsonDecode(self.card_style)
	end

	if self.cardStyle ~= nil then
		catalogSortData.card_style = v.CatalogSortCardStyle.jsonDecode(self.cardStyle)
	end

	if self.card_footers ~= nil then
		local card_footers = {}
		for _, card_footer in self.card_footers do
			table.insert(card_footers, v.CatalogSortCardItemFooter.jsonDecode(card_footer))
		end

		catalogSortData.card_footers = card_footers
	end

	if self.cardFooters ~= nil then
		local card_footers = {}
		for _, cardFooter in self.cardFooters do
			table.insert(card_footers, v.CatalogSortCardItemFooter.jsonDecode(cardFooter))
		end

		catalogSortData.card_footers = card_footers
	end

	if self.tag_id ~= nil then
		catalogSortData.tag_id = self.tag_id
	end

	if self.tagId ~= nil then
		catalogSortData.tag_id = self.tagId
	end

	if self.preview_columns_by_screen_size ~= nil then
		local preview_columns_by_screen_size = {}
		for k, v2 in self.preview_columns_by_screen_size do
			preview_columns_by_screen_size[k] = v2
		end

		catalogSortData.preview_columns_by_screen_size = preview_columns_by_screen_size
	end

	if self.previewColumnsByScreenSize ~= nil then
		local preview_columns_by_screen_size = {}
		for k, previewColumn in self.previewColumnsByScreenSize do
			preview_columns_by_screen_size[k] = previewColumn
		end

		catalogSortData.preview_columns_by_screen_size = preview_columns_by_screen_size
	end

	return catalogSortData
end

CatalogSortData.descriptor = {
	name = "CatalogSortData",
	fullName = "roblox.apppageplatform.shared.v1beta1.CatalogSortData",
}

v.CatalogSortData = CatalogSortData

typeRegistry.default:register(v.CatalogSortData)

local CatalogSortData_PreviewColumnsByScreenSizeEntry = {}
CatalogSortData_PreviewColumnsByScreenSizeEntry.__index = CatalogSortData_PreviewColumnsByScreenSizeEntry

function CatalogSortData_PreviewColumnsByScreenSizeEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then 0 else p.value,
	}, CatalogSortData_PreviewColumnsByScreenSizeEntry)
end

function CatalogSortData_PreviewColumnsByScreenSizeEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil and self.value ~= 0 then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.value)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function CatalogSortData_PreviewColumnsByScreenSizeEntry.decode(buf: buffer)
	local catalogSortData_PreviewColumnsByScreenSizeEntry = CatalogSortData_PreviewColumnsByScreenSizeEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 2 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				catalogSortData_PreviewColumnsByScreenSizeEntry.value = varIntI32
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				catalogSortData_PreviewColumnsByScreenSizeEntry.key = buffer.tostring(buf2)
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

	return catalogSortData_PreviewColumnsByScreenSizeEntry
end

function CatalogSortData_PreviewColumnsByScreenSizeEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= 0 then
		v2.value = self.value
	end

	return v2
end

function CatalogSortData_PreviewColumnsByScreenSizeEntry:jsonDecode()
	local catalogSortData_PreviewColumnsByScreenSizeEntry = CatalogSortData_PreviewColumnsByScreenSizeEntry.new()

	if self.key ~= nil then
		catalogSortData_PreviewColumnsByScreenSizeEntry.key = self.key
	end

	if self.value ~= nil then
		catalogSortData_PreviewColumnsByScreenSizeEntry.value = self.value
	end

	return catalogSortData_PreviewColumnsByScreenSizeEntry
end

CatalogSortData_PreviewColumnsByScreenSizeEntry.descriptor = {
	name = "CatalogSortData_PreviewColumnsByScreenSizeEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.PreviewColumnsByScreenSizeEntry",
}

v.CatalogSortData_PreviewColumnsByScreenSizeEntry = CatalogSortData_PreviewColumnsByScreenSizeEntry

typeRegistry.default:register(v.CatalogSortData_PreviewColumnsByScreenSizeEntry)

return {
	CatalogSortContentData = v.CatalogSortContentData,
	CatalogSortCardItemFooter = v.CatalogSortCardItemFooter,
	CatalogSortCardStyle = v.CatalogSortCardStyle,
	CatalogSortData = v.CatalogSortData,
}