local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local background_layer = require(script.Parent.background_layer)
local catalog_sort_data = require(script.Parent.catalog_sort_data)
local hydration_data_spec = require(script.Parent.hydration_data_spec)
local prop_condition = require(script.Parent.prop_condition)
local prop_types = require(script.Parent.prop_types)

local ItemFooter = {}
ItemFooter.__index = ItemFooter

function ItemFooter.new(p)
	return setmetatable({
		content_type = if p == nil or p.content_type == nil then nil else p.content_type,
	}, ItemFooter)
end

function ItemFooter:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.content_type ~= nil then
		local buf = self.content_type:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ItemFooter.decode(buf: buffer)
	local itemFooter = ItemFooter.new()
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
				itemFooter.content_type = prop_types.StringProp.decode(buf2)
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

	return itemFooter
end

function ItemFooter:jsonEncode()
	local v2 = {}

	if self.content_type ~= nil then
		v2.contentType = self.content_type:jsonEncode()
	end

	return v2
end

function ItemFooter:jsonDecode()
	local itemFooter = ItemFooter.new()

	if self.content_type ~= nil then
		itemFooter.content_type = prop_types.StringProp.jsonDecode(self.content_type)
	end

	if self.contentType ~= nil then
		itemFooter.content_type = prop_types.StringProp.jsonDecode(self.contentType)
	end

	return itemFooter
end

ItemFooter.descriptor = {
	name = "ItemFooter",
	fullName = "roblox.apppageplatform.shared.v1beta1.ItemFooter",
}

v.ItemFooter = ItemFooter

typeRegistry.default:register(v.ItemFooter)

local ArrayOfItemFooterProp = {}
ArrayOfItemFooterProp.__index = ArrayOfItemFooterProp

function ArrayOfItemFooterProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, ArrayOfItemFooterProp)
end

function ArrayOfItemFooterProp:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "conditional" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.kind.type == "array_map" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ArrayOfItemFooterProp.decode(buf: buffer)
	local arrayOfItemFooterProp = ArrayOfItemFooterProp.new()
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
				arrayOfItemFooterProp.kind = {
					type = "literal",
					value = v.ArrayOfItemFooterProp_ArrayOfItemFooter.decode(buf2),
				}
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				arrayOfItemFooterProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				arrayOfItemFooterProp.kind = {
					type = "conditional",
					value = v.ArrayOfItemFooterProp_ConditionalOptions.decode(buf2),
				}
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				arrayOfItemFooterProp.kind = {
					type = "array_map",
					value = v.ArrayOfItemFooterProp_ArrayMap.decode(buf2),
				}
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

	return arrayOfItemFooterProp
end

function ArrayOfItemFooterProp:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value:jsonEncode()
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		elseif self.kind.type == "array_map" then
			v2.arrayMap = self.kind.value:jsonEncode()
		end
	end

	return v2
end

function ArrayOfItemFooterProp.jsonDecode(data)
	local arrayOfItemFooterProp = ArrayOfItemFooterProp.new()

	if data.literal ~= nil then
		arrayOfItemFooterProp.kind = {
			type = "literal",
			value = v.ArrayOfItemFooterProp_ArrayOfItemFooter.jsonDecode(data.literal),
		}
	end

	if data.binding_path ~= nil then
		arrayOfItemFooterProp.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		arrayOfItemFooterProp.kind = { type = "binding_path", value = data.bindingPath }
	end

	if data.conditional ~= nil then
		arrayOfItemFooterProp.kind = {
			type = "conditional",
			value = v.ArrayOfItemFooterProp_ConditionalOptions.jsonDecode(data.conditional),
		}
	end

	if data.array_map ~= nil then
		arrayOfItemFooterProp.kind = {
			type = "array_map",
			value = v.ArrayOfItemFooterProp_ArrayMap.jsonDecode(data.array_map),
		}
	end

	if data.arrayMap ~= nil then
		arrayOfItemFooterProp.kind = {
			type = "array_map",
			value = v.ArrayOfItemFooterProp_ArrayMap.jsonDecode(data.arrayMap),
		}
	end

	return arrayOfItemFooterProp
end

ArrayOfItemFooterProp.descriptor = {
	name = "ArrayOfItemFooterProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.ArrayOfItemFooterProp",
}

v.ArrayOfItemFooterProp = ArrayOfItemFooterProp

typeRegistry.default:register(v.ArrayOfItemFooterProp)

local ArrayOfItemFooterProp_ConditionalOption = {}
ArrayOfItemFooterProp_ConditionalOption.__index = ArrayOfItemFooterProp_ConditionalOption

function ArrayOfItemFooterProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, ArrayOfItemFooterProp_ConditionalOption)
end

function ArrayOfItemFooterProp_ConditionalOption:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.condition ~= nil then
		local buf = self.condition:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ArrayOfItemFooterProp_ConditionalOption.decode(buf: buffer)
	local arrayOfItemFooterProp_ConditionalOption = ArrayOfItemFooterProp_ConditionalOption.new()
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
				arrayOfItemFooterProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				arrayOfItemFooterProp_ConditionalOption.kind = {
					type = "literal",
					value = v.ArrayOfItemFooterProp_ArrayOfItemFooter.decode(buf2),
				}
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				arrayOfItemFooterProp_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return arrayOfItemFooterProp_ConditionalOption
end

function ArrayOfItemFooterProp_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value:jsonEncode()
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function ArrayOfItemFooterProp_ConditionalOption:jsonDecode()
	local arrayOfItemFooterProp_ConditionalOption = ArrayOfItemFooterProp_ConditionalOption.new()

	if self.condition ~= nil then
		arrayOfItemFooterProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		arrayOfItemFooterProp_ConditionalOption.kind = {
			type = "literal",
			value = v.ArrayOfItemFooterProp_ArrayOfItemFooter.jsonDecode(self.literal),
		}
	end

	if self.binding_path ~= nil then
		arrayOfItemFooterProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		arrayOfItemFooterProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	return arrayOfItemFooterProp_ConditionalOption
end

ArrayOfItemFooterProp_ConditionalOption.descriptor = {
	name = "ArrayOfItemFooterProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.ArrayOfItemFooterProp_ConditionalOption = ArrayOfItemFooterProp_ConditionalOption

typeRegistry.default:register(v.ArrayOfItemFooterProp_ConditionalOption)

local ArrayOfItemFooterProp_ConditionalOptions = {}
ArrayOfItemFooterProp_ConditionalOptions.__index = ArrayOfItemFooterProp_ConditionalOptions

function ArrayOfItemFooterProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, ArrayOfItemFooterProp_ConditionalOptions)
end

function ArrayOfItemFooterProp_ConditionalOptions:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.options ~= nil and #self.options > 0 then
		for _, option in self.options do
			local buf = option:encode()
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ArrayOfItemFooterProp_ConditionalOptions.decode(buf: buffer)
	local arrayOfItemFooterProp_ConditionalOptions = ArrayOfItemFooterProp_ConditionalOptions.new()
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
				table.insert(
					arrayOfItemFooterProp_ConditionalOptions.options,
					v.ArrayOfItemFooterProp_ConditionalOption.decode(buf2)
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

	return arrayOfItemFooterProp_ConditionalOptions
end

function ArrayOfItemFooterProp_ConditionalOptions:jsonEncode()
	local v2 = {}

	if self.options ~= nil and #self.options > 0 then
		local options = {}
		for _, option in self.options do
			table.insert(options, option:jsonEncode())
		end
		v2.options = options
	end

	return v2
end

function ArrayOfItemFooterProp_ConditionalOptions:jsonDecode()
	local arrayOfItemFooterProp_ConditionalOptions = ArrayOfItemFooterProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.ArrayOfItemFooterProp_ConditionalOption.jsonDecode(option))
		end

		arrayOfItemFooterProp_ConditionalOptions.options = options
	end

	return arrayOfItemFooterProp_ConditionalOptions
end

ArrayOfItemFooterProp_ConditionalOptions.descriptor = {
	name = "ArrayOfItemFooterProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.ArrayOfItemFooterProp_ConditionalOptions = ArrayOfItemFooterProp_ConditionalOptions

typeRegistry.default:register(v.ArrayOfItemFooterProp_ConditionalOptions)

local ArrayOfItemFooterProp_ArrayOfItemFooter = {}
ArrayOfItemFooterProp_ArrayOfItemFooter.__index = ArrayOfItemFooterProp_ArrayOfItemFooter

function ArrayOfItemFooterProp_ArrayOfItemFooter.new(p)
	return setmetatable({
		array = if p == nil or p.array == nil then {} else p.array,
	}, ArrayOfItemFooterProp_ArrayOfItemFooter)
end

function ArrayOfItemFooterProp_ArrayOfItemFooter:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.array ~= nil and #self.array > 0 then
		for _, item in self.array do
			local buf = item:encode()
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ArrayOfItemFooterProp_ArrayOfItemFooter.decode(buf: buffer)
	local arrayOfItemFooterProp_ArrayOfItemFooter = ArrayOfItemFooterProp_ArrayOfItemFooter.new()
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
				table.insert(arrayOfItemFooterProp_ArrayOfItemFooter.array, v.ItemFooter.decode(buf2))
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

	return arrayOfItemFooterProp_ArrayOfItemFooter
end

function ArrayOfItemFooterProp_ArrayOfItemFooter:jsonEncode()
	local v2 = {}

	if self.array ~= nil and #self.array > 0 then
		local array = {}
		for _, item in self.array do
			table.insert(array, item:jsonEncode())
		end
		v2.array = array
	end

	return v2
end

function ArrayOfItemFooterProp_ArrayOfItemFooter:jsonDecode()
	local arrayOfItemFooterProp_ArrayOfItemFooter = ArrayOfItemFooterProp_ArrayOfItemFooter.new()

	if self.array ~= nil then
		local array = {}
		for _, item in self.array do
			table.insert(array, v.ItemFooter.jsonDecode(item))
		end

		arrayOfItemFooterProp_ArrayOfItemFooter.array = array
	end

	return arrayOfItemFooterProp_ArrayOfItemFooter
end

ArrayOfItemFooterProp_ArrayOfItemFooter.descriptor = {
	name = "ArrayOfItemFooterProp_ArrayOfItemFooter",
	fullName = "roblox.apppageplatform.shared.v1beta1.ArrayOfItemFooter",
}

v.ArrayOfItemFooterProp_ArrayOfItemFooter = ArrayOfItemFooterProp_ArrayOfItemFooter

typeRegistry.default:register(v.ArrayOfItemFooterProp_ArrayOfItemFooter)

local ArrayOfItemFooterProp_ArrayMap = {}
ArrayOfItemFooterProp_ArrayMap.__index = ArrayOfItemFooterProp_ArrayMap

function ArrayOfItemFooterProp_ArrayMap.new(data)
	return setmetatable({
		kind = if data == nil or data.kind == nil then nil else data.kind,
		item_hydration_specs = if data == nil or data.item_hydration_specs == nil then {} else data.item_hydration_specs,
		field_map = if data == nil or data.field_map == nil then nil else data.field_map,
	}, ArrayOfItemFooterProp_ArrayMap)
end

function ArrayOfItemFooterProp_ArrayMap:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "literal" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	if self.item_hydration_specs ~= nil and #self.item_hydration_specs > 0 then
		for _, item_hydration_spec in self.item_hydration_specs do
			local buf = item_hydration_spec:encode()
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	if self.field_map ~= nil then
		local buf = self.field_map:encode()
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ArrayOfItemFooterProp_ArrayMap.decode(buf: buffer)
	local arrayOfItemFooterProp_ArrayMap = ArrayOfItemFooterProp_ArrayMap.new()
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
				arrayOfItemFooterProp_ArrayMap.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				arrayOfItemFooterProp_ArrayMap.kind = {
					type = "literal",
					value = v.ArrayOfItemFooterProp_ArrayMap_LiteralItems.decode(buf2),
				}
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				table.insert(
					arrayOfItemFooterProp_ArrayMap.item_hydration_specs,
					hydration_data_spec.HydrationDataSpec.decode(buf2)
				)
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				arrayOfItemFooterProp_ArrayMap.field_map = v.ItemFooter.decode(buf2)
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

	return arrayOfItemFooterProp_ArrayMap
end

function ArrayOfItemFooterProp_ArrayMap:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		elseif self.kind.type == "literal" then
			v2.literal = self.kind.value:jsonEncode()
		end
	end

	if self.item_hydration_specs ~= nil and #self.item_hydration_specs > 0 then
		local itemHydrationSpecs = {}
		for _, item_hydration_spec in self.item_hydration_specs do
			table.insert(itemHydrationSpecs, item_hydration_spec:jsonEncode())
		end
		v2.itemHydrationSpecs = itemHydrationSpecs
	end

	if self.field_map ~= nil then
		v2.fieldMap = self.field_map:jsonEncode()
	end

	return v2
end

function ArrayOfItemFooterProp_ArrayMap:jsonDecode()
	local arrayOfItemFooterProp_ArrayMap = ArrayOfItemFooterProp_ArrayMap.new()

	if self.binding_path ~= nil then
		arrayOfItemFooterProp_ArrayMap.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		arrayOfItemFooterProp_ArrayMap.kind = { type = "binding_path", value = self.bindingPath }
	end

	if self.literal ~= nil then
		arrayOfItemFooterProp_ArrayMap.kind = {
			type = "literal",
			value = v.ArrayOfItemFooterProp_ArrayMap_LiteralItems.jsonDecode(self.literal),
		}
	end

	if self.item_hydration_specs ~= nil then
		local item_hydration_specs = {}
		for _, item_hydration_spec in self.item_hydration_specs do
			table.insert(
				item_hydration_specs,
				hydration_data_spec.HydrationDataSpec.jsonDecode(item_hydration_spec)
			)
		end

		arrayOfItemFooterProp_ArrayMap.item_hydration_specs = item_hydration_specs
	end

	if self.itemHydrationSpecs ~= nil then
		local item_hydration_specs = {}
		for _, itemHydrationSpec in self.itemHydrationSpecs do
			table.insert(
				item_hydration_specs,
				hydration_data_spec.HydrationDataSpec.jsonDecode(itemHydrationSpec)
			)
		end

		arrayOfItemFooterProp_ArrayMap.item_hydration_specs = item_hydration_specs
	end

	if self.field_map ~= nil then
		arrayOfItemFooterProp_ArrayMap.field_map = v.ItemFooter.jsonDecode(self.field_map)
	end

	if self.fieldMap ~= nil then
		arrayOfItemFooterProp_ArrayMap.field_map = v.ItemFooter.jsonDecode(self.fieldMap)
	end

	return arrayOfItemFooterProp_ArrayMap
end

ArrayOfItemFooterProp_ArrayMap.descriptor = {
	name = "ArrayOfItemFooterProp_ArrayMap",
	fullName = "roblox.apppageplatform.shared.v1beta1.ArrayMap",
}

v.ArrayOfItemFooterProp_ArrayMap = ArrayOfItemFooterProp_ArrayMap

typeRegistry.default:register(v.ArrayOfItemFooterProp_ArrayMap)

local ArrayOfItemFooterProp_ArrayMap_LiteralItems = {}
ArrayOfItemFooterProp_ArrayMap_LiteralItems.__index = ArrayOfItemFooterProp_ArrayMap_LiteralItems

function ArrayOfItemFooterProp_ArrayMap_LiteralItems.new(p)
	return setmetatable({
		items = if p == nil or p.items == nil then {} else p.items,
	}, ArrayOfItemFooterProp_ArrayMap_LiteralItems)
end

function ArrayOfItemFooterProp_ArrayMap_LiteralItems:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.items ~= nil and #self.items > 0 then
		for _, item in self.items do
			local buf = item:encode()
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ArrayOfItemFooterProp_ArrayMap_LiteralItems.decode(buf: buffer)
	local arrayOfItemFooterProp_ArrayMap_LiteralItems = ArrayOfItemFooterProp_ArrayMap_LiteralItems.new()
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
				table.insert(
					arrayOfItemFooterProp_ArrayMap_LiteralItems.items,
					catalog_sort_data.CatalogSortCardItemFooter.decode(buf2)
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

	return arrayOfItemFooterProp_ArrayMap_LiteralItems
end

function ArrayOfItemFooterProp_ArrayMap_LiteralItems:jsonEncode()
	local v2 = {}

	if self.items ~= nil and #self.items > 0 then
		local items = {}
		for _, item in self.items do
			table.insert(items, item:jsonEncode())
		end
		v2.items = items
	end

	return v2
end

function ArrayOfItemFooterProp_ArrayMap_LiteralItems:jsonDecode()
	local arrayOfItemFooterProp_ArrayMap_LiteralItems = ArrayOfItemFooterProp_ArrayMap_LiteralItems.new()

	if self.items ~= nil then
		local items = {}
		for _, item in self.items do
			table.insert(
				items,
				catalog_sort_data.CatalogSortCardItemFooter.jsonDecode(item)
			)
		end

		arrayOfItemFooterProp_ArrayMap_LiteralItems.items = items
	end

	return arrayOfItemFooterProp_ArrayMap_LiteralItems
end

ArrayOfItemFooterProp_ArrayMap_LiteralItems.descriptor = {
	name = "ArrayOfItemFooterProp_ArrayMap_LiteralItems",
	fullName = "roblox.apppageplatform.shared.v1beta1.LiteralItems",
}

v.ArrayOfItemFooterProp_ArrayMap_LiteralItems = ArrayOfItemFooterProp_ArrayMap_LiteralItems

typeRegistry.default:register(v.ArrayOfItemFooterProp_ArrayMap_LiteralItems)

local CardStyle = {}
CardStyle.__index = CardStyle

function CardStyle.new(p)
	return setmetatable({
		thumbnail_aspect_ratio = if p == nil or p.thumbnail_aspect_ratio == nil then nil else p.thumbnail_aspect_ratio,
		background_layers = if p == nil or p.background_layers == nil then nil else p.background_layers,
	}, CardStyle)
end

function CardStyle:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.thumbnail_aspect_ratio ~= nil then
		local buf = self.thumbnail_aspect_ratio:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.background_layers ~= nil then
		local buf = self.background_layers:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function CardStyle.decode(buf: buffer)
	local cardStyle = CardStyle.new()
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
				cardStyle.thumbnail_aspect_ratio = prop_types.StringProp.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				cardStyle.background_layers = background_layer.ArrayOfBackgroundLayerProp.decode(buf2)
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

	return cardStyle
end

function CardStyle:jsonEncode()
	local v2 = {}

	if self.thumbnail_aspect_ratio ~= nil then
		v2.thumbnailAspectRatio = self.thumbnail_aspect_ratio:jsonEncode()
	end

	if self.background_layers ~= nil then
		v2.backgroundLayers = self.background_layers:jsonEncode()
	end

	return v2
end

function CardStyle:jsonDecode()
	local cardStyle = CardStyle.new()

	if self.thumbnail_aspect_ratio ~= nil then
		cardStyle.thumbnail_aspect_ratio = prop_types.StringProp.jsonDecode(self.thumbnail_aspect_ratio)
	end

	if self.thumbnailAspectRatio ~= nil then
		cardStyle.thumbnail_aspect_ratio = prop_types.StringProp.jsonDecode(self.thumbnailAspectRatio)
	end

	if self.background_layers ~= nil then
		cardStyle.background_layers = background_layer.ArrayOfBackgroundLayerProp.jsonDecode(
			self.background_layers
		)
	end

	if self.backgroundLayers ~= nil then
		cardStyle.background_layers = background_layer.ArrayOfBackgroundLayerProp.jsonDecode(
			self.backgroundLayers
		)
	end

	return cardStyle
end

CardStyle.descriptor = {
	name = "CardStyle",
	fullName = "roblox.apppageplatform.shared.v1beta1.CardStyle",
}

v.CardStyle = CardStyle

typeRegistry.default:register(v.CardStyle)

local CardStyleProp = {}
CardStyleProp.__index = CardStyleProp

function CardStyleProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, CardStyleProp)
end

function CardStyleProp:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "conditional" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function CardStyleProp.decode(buf: buffer)
	local cardStyleProp = CardStyleProp.new()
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
				cardStyleProp.kind = { type = "literal", value = v.CardStyle.decode(buf2) }
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				cardStyleProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				cardStyleProp.kind = { type = "conditional", value = v.CardStyleProp_ConditionalOptions.decode(buf2) }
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

	return cardStyleProp
end

function CardStyleProp:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value:jsonEncode()
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		end
	end

	return v2
end

function CardStyleProp.jsonDecode(data)
	local cardStyleProp = CardStyleProp.new()

	if data.literal ~= nil then
		cardStyleProp.kind = { type = "literal", value = v.CardStyle.jsonDecode(data.literal) }
	end

	if data.binding_path ~= nil then
		cardStyleProp.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		cardStyleProp.kind = { type = "binding_path", value = data.bindingPath }
	end

	if data.conditional ~= nil then
		cardStyleProp.kind = {
			type = "conditional",
			value = v.CardStyleProp_ConditionalOptions.jsonDecode(data.conditional),
		}
	end

	return cardStyleProp
end

CardStyleProp.descriptor = {
	name = "CardStyleProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.CardStyleProp",
}

v.CardStyleProp = CardStyleProp

typeRegistry.default:register(v.CardStyleProp)

local CardStyleProp_ConditionalOption = {}
CardStyleProp_ConditionalOption.__index = CardStyleProp_ConditionalOption

function CardStyleProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, CardStyleProp_ConditionalOption)
end

function CardStyleProp_ConditionalOption:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.condition ~= nil then
		local buf = self.condition:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function CardStyleProp_ConditionalOption.decode(buf: buffer)
	local cardStyleProp_ConditionalOption = CardStyleProp_ConditionalOption.new()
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
				cardStyleProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				cardStyleProp_ConditionalOption.kind = { type = "literal", value = v.CardStyle.decode(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				cardStyleProp_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return cardStyleProp_ConditionalOption
end

function CardStyleProp_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value:jsonEncode()
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function CardStyleProp_ConditionalOption:jsonDecode()
	local cardStyleProp_ConditionalOption = CardStyleProp_ConditionalOption.new()

	if self.condition ~= nil then
		cardStyleProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		cardStyleProp_ConditionalOption.kind = { type = "literal", value = v.CardStyle.jsonDecode(self.literal) }
	end

	if self.binding_path ~= nil then
		cardStyleProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		cardStyleProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	return cardStyleProp_ConditionalOption
end

CardStyleProp_ConditionalOption.descriptor = {
	name = "CardStyleProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.CardStyleProp_ConditionalOption = CardStyleProp_ConditionalOption

typeRegistry.default:register(v.CardStyleProp_ConditionalOption)

local CardStyleProp_ConditionalOptions = {}
CardStyleProp_ConditionalOptions.__index = CardStyleProp_ConditionalOptions

function CardStyleProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, CardStyleProp_ConditionalOptions)
end

function CardStyleProp_ConditionalOptions:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.options ~= nil and #self.options > 0 then
		for _, option in self.options do
			local buf = option:encode()
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function CardStyleProp_ConditionalOptions.decode(buf: buffer)
	local cardStyleProp_ConditionalOptions = CardStyleProp_ConditionalOptions.new()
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
				table.insert(cardStyleProp_ConditionalOptions.options, v.CardStyleProp_ConditionalOption.decode(buf2))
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

	return cardStyleProp_ConditionalOptions
end

function CardStyleProp_ConditionalOptions:jsonEncode()
	local v2 = {}

	if self.options ~= nil and #self.options > 0 then
		local options = {}
		for _, option in self.options do
			table.insert(options, option:jsonEncode())
		end
		v2.options = options
	end

	return v2
end

function CardStyleProp_ConditionalOptions:jsonDecode()
	local cardStyleProp_ConditionalOptions = CardStyleProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.CardStyleProp_ConditionalOption.jsonDecode(option))
		end

		cardStyleProp_ConditionalOptions.options = options
	end

	return cardStyleProp_ConditionalOptions
end

CardStyleProp_ConditionalOptions.descriptor = {
	name = "CardStyleProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.CardStyleProp_ConditionalOptions = CardStyleProp_ConditionalOptions

typeRegistry.default:register(v.CardStyleProp_ConditionalOptions)

local CatalogSortContent = {}
CatalogSortContent.__index = CatalogSortContent

function CatalogSortContent.new(p)
	return setmetatable({
		id = if p == nil or p.id == nil then nil else p.id,
		type = if p == nil or p.type == nil then nil else p.type,
	}, CatalogSortContent)
end

function CatalogSortContent:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.id ~= nil then
		local buf = self.id:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.type ~= nil then
		local buf = self.type:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function CatalogSortContent.decode(buf: buffer)
	local catalogSortContent = CatalogSortContent.new()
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
				catalogSortContent.id = prop_types.StringProp.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				catalogSortContent.type = prop_types.StringProp.decode(buf2)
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

	return catalogSortContent
end

function CatalogSortContent:jsonEncode()
	local v2 = {}

	if self.id ~= nil then
		v2.id = self.id:jsonEncode()
	end

	if self.type ~= nil then
		v2.type = self.type:jsonEncode()
	end

	return v2
end

function CatalogSortContent:jsonDecode()
	local catalogSortContent = CatalogSortContent.new()

	if self.id ~= nil then
		catalogSortContent.id = prop_types.StringProp.jsonDecode(self.id)
	end

	if self.type ~= nil then
		catalogSortContent.type = prop_types.StringProp.jsonDecode(self.type)
	end

	return catalogSortContent
end

CatalogSortContent.descriptor = {
	name = "CatalogSortContent",
	fullName = "roblox.apppageplatform.shared.v1beta1.CatalogSortContent",
}

v.CatalogSortContent = CatalogSortContent

typeRegistry.default:register(v.CatalogSortContent)

local ArrayOfCatalogSortContentProp = {}
ArrayOfCatalogSortContentProp.__index = ArrayOfCatalogSortContentProp

function ArrayOfCatalogSortContentProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, ArrayOfCatalogSortContentProp)
end

function ArrayOfCatalogSortContentProp:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "conditional" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.kind.type == "array_map" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ArrayOfCatalogSortContentProp.decode(buf: buffer)
	local arrayOfCatalogSortContentProp = ArrayOfCatalogSortContentProp.new()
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
				arrayOfCatalogSortContentProp.kind = {
					type = "literal",
					value = v.ArrayOfCatalogSortContentProp_ArrayOfCatalogSortContent.decode(buf2),
				}
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				arrayOfCatalogSortContentProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				arrayOfCatalogSortContentProp.kind = {
					type = "conditional",
					value = v.ArrayOfCatalogSortContentProp_ConditionalOptions.decode(buf2),
				}
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				arrayOfCatalogSortContentProp.kind = {
					type = "array_map",
					value = v.ArrayOfCatalogSortContentProp_ArrayMap.decode(buf2),
				}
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

	return arrayOfCatalogSortContentProp
end

function ArrayOfCatalogSortContentProp:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value:jsonEncode()
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		elseif self.kind.type == "array_map" then
			v2.arrayMap = self.kind.value:jsonEncode()
		end
	end

	return v2
end

function ArrayOfCatalogSortContentProp.jsonDecode(data)
	local arrayOfCatalogSortContentProp = ArrayOfCatalogSortContentProp.new()

	if data.literal ~= nil then
		arrayOfCatalogSortContentProp.kind = {
			type = "literal",
			value = v.ArrayOfCatalogSortContentProp_ArrayOfCatalogSortContent.jsonDecode(data.literal),
		}
	end

	if data.binding_path ~= nil then
		arrayOfCatalogSortContentProp.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		arrayOfCatalogSortContentProp.kind = { type = "binding_path", value = data.bindingPath }
	end

	if data.conditional ~= nil then
		arrayOfCatalogSortContentProp.kind = {
			type = "conditional",
			value = v.ArrayOfCatalogSortContentProp_ConditionalOptions.jsonDecode(data.conditional),
		}
	end

	if data.array_map ~= nil then
		arrayOfCatalogSortContentProp.kind = {
			type = "array_map",
			value = v.ArrayOfCatalogSortContentProp_ArrayMap.jsonDecode(data.array_map),
		}
	end

	if data.arrayMap ~= nil then
		arrayOfCatalogSortContentProp.kind = {
			type = "array_map",
			value = v.ArrayOfCatalogSortContentProp_ArrayMap.jsonDecode(data.arrayMap),
		}
	end

	return arrayOfCatalogSortContentProp
end

ArrayOfCatalogSortContentProp.descriptor = {
	name = "ArrayOfCatalogSortContentProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.ArrayOfCatalogSortContentProp",
}

v.ArrayOfCatalogSortContentProp = ArrayOfCatalogSortContentProp

typeRegistry.default:register(v.ArrayOfCatalogSortContentProp)

local ArrayOfCatalogSortContentProp_ConditionalOption = {}
ArrayOfCatalogSortContentProp_ConditionalOption.__index = ArrayOfCatalogSortContentProp_ConditionalOption

function ArrayOfCatalogSortContentProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, ArrayOfCatalogSortContentProp_ConditionalOption)
end

function ArrayOfCatalogSortContentProp_ConditionalOption:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.condition ~= nil then
		local buf = self.condition:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ArrayOfCatalogSortContentProp_ConditionalOption.decode(buf: buffer)
	local arrayOfCatalogSortContentProp_ConditionalOption = ArrayOfCatalogSortContentProp_ConditionalOption.new()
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
				arrayOfCatalogSortContentProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				arrayOfCatalogSortContentProp_ConditionalOption.kind = {
					type = "literal",
					value = v.ArrayOfCatalogSortContentProp_ArrayOfCatalogSortContent.decode(buf2),
				}
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				arrayOfCatalogSortContentProp_ConditionalOption.kind = {
					type = "binding_path",
					value = buffer.tostring(buf2),
				}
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

	return arrayOfCatalogSortContentProp_ConditionalOption
end

function ArrayOfCatalogSortContentProp_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value:jsonEncode()
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function ArrayOfCatalogSortContentProp_ConditionalOption:jsonDecode()
	local arrayOfCatalogSortContentProp_ConditionalOption = ArrayOfCatalogSortContentProp_ConditionalOption.new()

	if self.condition ~= nil then
		arrayOfCatalogSortContentProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		arrayOfCatalogSortContentProp_ConditionalOption.kind = {
			type = "literal",
			value = v.ArrayOfCatalogSortContentProp_ArrayOfCatalogSortContent.jsonDecode(self.literal),
		}
	end

	if self.binding_path ~= nil then
		arrayOfCatalogSortContentProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		arrayOfCatalogSortContentProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	return arrayOfCatalogSortContentProp_ConditionalOption
end

ArrayOfCatalogSortContentProp_ConditionalOption.descriptor = {
	name = "ArrayOfCatalogSortContentProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.ArrayOfCatalogSortContentProp_ConditionalOption = ArrayOfCatalogSortContentProp_ConditionalOption

typeRegistry.default:register(v.ArrayOfCatalogSortContentProp_ConditionalOption)

local ArrayOfCatalogSortContentProp_ConditionalOptions = {}
ArrayOfCatalogSortContentProp_ConditionalOptions.__index = ArrayOfCatalogSortContentProp_ConditionalOptions

function ArrayOfCatalogSortContentProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, ArrayOfCatalogSortContentProp_ConditionalOptions)
end

function ArrayOfCatalogSortContentProp_ConditionalOptions:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.options ~= nil and #self.options > 0 then
		for _, option in self.options do
			local buf = option:encode()
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ArrayOfCatalogSortContentProp_ConditionalOptions.decode(buf: buffer)
	local arrayOfCatalogSortContentProp_ConditionalOptions = ArrayOfCatalogSortContentProp_ConditionalOptions.new()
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
				table.insert(
					arrayOfCatalogSortContentProp_ConditionalOptions.options,
					v.ArrayOfCatalogSortContentProp_ConditionalOption.decode(buf2)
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

	return arrayOfCatalogSortContentProp_ConditionalOptions
end

function ArrayOfCatalogSortContentProp_ConditionalOptions:jsonEncode()
	local v2 = {}

	if self.options ~= nil and #self.options > 0 then
		local options = {}
		for _, option in self.options do
			table.insert(options, option:jsonEncode())
		end
		v2.options = options
	end

	return v2
end

function ArrayOfCatalogSortContentProp_ConditionalOptions:jsonDecode()
	local arrayOfCatalogSortContentProp_ConditionalOptions = ArrayOfCatalogSortContentProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.ArrayOfCatalogSortContentProp_ConditionalOption.jsonDecode(option))
		end

		arrayOfCatalogSortContentProp_ConditionalOptions.options = options
	end

	return arrayOfCatalogSortContentProp_ConditionalOptions
end

ArrayOfCatalogSortContentProp_ConditionalOptions.descriptor = {
	name = "ArrayOfCatalogSortContentProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.ArrayOfCatalogSortContentProp_ConditionalOptions = ArrayOfCatalogSortContentProp_ConditionalOptions

typeRegistry.default:register(v.ArrayOfCatalogSortContentProp_ConditionalOptions)

local ArrayOfCatalogSortContentProp_ArrayOfCatalogSortContent = {}
ArrayOfCatalogSortContentProp_ArrayOfCatalogSortContent.__index = ArrayOfCatalogSortContentProp_ArrayOfCatalogSortContent

function ArrayOfCatalogSortContentProp_ArrayOfCatalogSortContent.new(p)
	return setmetatable({
		array = if p == nil or p.array == nil then {} else p.array,
	}, ArrayOfCatalogSortContentProp_ArrayOfCatalogSortContent)
end

function ArrayOfCatalogSortContentProp_ArrayOfCatalogSortContent:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.array ~= nil and #self.array > 0 then
		for _, item in self.array do
			local buf = item:encode()
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ArrayOfCatalogSortContentProp_ArrayOfCatalogSortContent.decode(buf: buffer)
	local arrayOfCatalogSortContentProp_ArrayOfCatalogSortContent = ArrayOfCatalogSortContentProp_ArrayOfCatalogSortContent.new()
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
				table.insert(
					arrayOfCatalogSortContentProp_ArrayOfCatalogSortContent.array,
					v.CatalogSortContent.decode(buf2)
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

	return arrayOfCatalogSortContentProp_ArrayOfCatalogSortContent
end

function ArrayOfCatalogSortContentProp_ArrayOfCatalogSortContent:jsonEncode()
	local v2 = {}

	if self.array ~= nil and #self.array > 0 then
		local array = {}
		for _, item in self.array do
			table.insert(array, item:jsonEncode())
		end
		v2.array = array
	end

	return v2
end

function ArrayOfCatalogSortContentProp_ArrayOfCatalogSortContent:jsonDecode()
	local arrayOfCatalogSortContentProp_ArrayOfCatalogSortContent = ArrayOfCatalogSortContentProp_ArrayOfCatalogSortContent.new()

	if self.array ~= nil then
		local array = {}
		for _, item in self.array do
			table.insert(array, v.CatalogSortContent.jsonDecode(item))
		end

		arrayOfCatalogSortContentProp_ArrayOfCatalogSortContent.array = array
	end

	return arrayOfCatalogSortContentProp_ArrayOfCatalogSortContent
end

ArrayOfCatalogSortContentProp_ArrayOfCatalogSortContent.descriptor = {
	name = "ArrayOfCatalogSortContentProp_ArrayOfCatalogSortContent",
	fullName = "roblox.apppageplatform.shared.v1beta1.ArrayOfCatalogSortContent",
}

v.ArrayOfCatalogSortContentProp_ArrayOfCatalogSortContent = ArrayOfCatalogSortContentProp_ArrayOfCatalogSortContent

typeRegistry.default:register(v.ArrayOfCatalogSortContentProp_ArrayOfCatalogSortContent)

local ArrayOfCatalogSortContentProp_ArrayMap = {}
ArrayOfCatalogSortContentProp_ArrayMap.__index = ArrayOfCatalogSortContentProp_ArrayMap

function ArrayOfCatalogSortContentProp_ArrayMap.new(data)
	return setmetatable({
		kind = if data == nil or data.kind == nil then nil else data.kind,
		item_hydration_specs = if data == nil or data.item_hydration_specs == nil then {} else data.item_hydration_specs,
		field_map = if data == nil or data.field_map == nil then nil else data.field_map,
	}, ArrayOfCatalogSortContentProp_ArrayMap)
end

function ArrayOfCatalogSortContentProp_ArrayMap:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "literal" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	if self.item_hydration_specs ~= nil and #self.item_hydration_specs > 0 then
		for _, item_hydration_spec in self.item_hydration_specs do
			local buf = item_hydration_spec:encode()
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	if self.field_map ~= nil then
		local buf = self.field_map:encode()
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ArrayOfCatalogSortContentProp_ArrayMap.decode(buf: buffer)
	local arrayOfCatalogSortContentProp_ArrayMap = ArrayOfCatalogSortContentProp_ArrayMap.new()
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
				arrayOfCatalogSortContentProp_ArrayMap.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				arrayOfCatalogSortContentProp_ArrayMap.kind = {
					type = "literal",
					value = v.ArrayOfCatalogSortContentProp_ArrayMap_LiteralItems.decode(buf2),
				}
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				table.insert(
					arrayOfCatalogSortContentProp_ArrayMap.item_hydration_specs,
					hydration_data_spec.HydrationDataSpec.decode(buf2)
				)
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				arrayOfCatalogSortContentProp_ArrayMap.field_map = v.CatalogSortContent.decode(buf2)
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

	return arrayOfCatalogSortContentProp_ArrayMap
end

function ArrayOfCatalogSortContentProp_ArrayMap:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		elseif self.kind.type == "literal" then
			v2.literal = self.kind.value:jsonEncode()
		end
	end

	if self.item_hydration_specs ~= nil and #self.item_hydration_specs > 0 then
		local itemHydrationSpecs = {}
		for _, item_hydration_spec in self.item_hydration_specs do
			table.insert(itemHydrationSpecs, item_hydration_spec:jsonEncode())
		end
		v2.itemHydrationSpecs = itemHydrationSpecs
	end

	if self.field_map ~= nil then
		v2.fieldMap = self.field_map:jsonEncode()
	end

	return v2
end

function ArrayOfCatalogSortContentProp_ArrayMap:jsonDecode()
	local arrayOfCatalogSortContentProp_ArrayMap = ArrayOfCatalogSortContentProp_ArrayMap.new()

	if self.binding_path ~= nil then
		arrayOfCatalogSortContentProp_ArrayMap.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		arrayOfCatalogSortContentProp_ArrayMap.kind = { type = "binding_path", value = self.bindingPath }
	end

	if self.literal ~= nil then
		arrayOfCatalogSortContentProp_ArrayMap.kind = {
			type = "literal",
			value = v.ArrayOfCatalogSortContentProp_ArrayMap_LiteralItems.jsonDecode(self.literal),
		}
	end

	if self.item_hydration_specs ~= nil then
		local item_hydration_specs = {}
		for _, item_hydration_spec in self.item_hydration_specs do
			table.insert(
				item_hydration_specs,
				hydration_data_spec.HydrationDataSpec.jsonDecode(item_hydration_spec)
			)
		end

		arrayOfCatalogSortContentProp_ArrayMap.item_hydration_specs = item_hydration_specs
	end

	if self.itemHydrationSpecs ~= nil then
		local item_hydration_specs = {}
		for _, itemHydrationSpec in self.itemHydrationSpecs do
			table.insert(
				item_hydration_specs,
				hydration_data_spec.HydrationDataSpec.jsonDecode(itemHydrationSpec)
			)
		end

		arrayOfCatalogSortContentProp_ArrayMap.item_hydration_specs = item_hydration_specs
	end

	if self.field_map ~= nil then
		arrayOfCatalogSortContentProp_ArrayMap.field_map = v.CatalogSortContent.jsonDecode(self.field_map)
	end

	if self.fieldMap ~= nil then
		arrayOfCatalogSortContentProp_ArrayMap.field_map = v.CatalogSortContent.jsonDecode(self.fieldMap)
	end

	return arrayOfCatalogSortContentProp_ArrayMap
end

ArrayOfCatalogSortContentProp_ArrayMap.descriptor = {
	name = "ArrayOfCatalogSortContentProp_ArrayMap",
	fullName = "roblox.apppageplatform.shared.v1beta1.ArrayMap",
}

v.ArrayOfCatalogSortContentProp_ArrayMap = ArrayOfCatalogSortContentProp_ArrayMap

typeRegistry.default:register(v.ArrayOfCatalogSortContentProp_ArrayMap)

local ArrayOfCatalogSortContentProp_ArrayMap_LiteralItems = {}
ArrayOfCatalogSortContentProp_ArrayMap_LiteralItems.__index = ArrayOfCatalogSortContentProp_ArrayMap_LiteralItems

function ArrayOfCatalogSortContentProp_ArrayMap_LiteralItems.new(p)
	return setmetatable({
		items = if p == nil or p.items == nil then {} else p.items,
	}, ArrayOfCatalogSortContentProp_ArrayMap_LiteralItems)
end

function ArrayOfCatalogSortContentProp_ArrayMap_LiteralItems:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.items ~= nil and #self.items > 0 then
		for _, item in self.items do
			local buf = item:encode()
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ArrayOfCatalogSortContentProp_ArrayMap_LiteralItems.decode(buf: buffer)
	local arrayOfCatalogSortContentProp_ArrayMap_LiteralItems = ArrayOfCatalogSortContentProp_ArrayMap_LiteralItems.new()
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
				table.insert(
					arrayOfCatalogSortContentProp_ArrayMap_LiteralItems.items,
					catalog_sort_data.CatalogSortContentData.decode(buf2)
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

	return arrayOfCatalogSortContentProp_ArrayMap_LiteralItems
end

function ArrayOfCatalogSortContentProp_ArrayMap_LiteralItems:jsonEncode()
	local v2 = {}

	if self.items ~= nil and #self.items > 0 then
		local items = {}
		for _, item in self.items do
			table.insert(items, item:jsonEncode())
		end
		v2.items = items
	end

	return v2
end

function ArrayOfCatalogSortContentProp_ArrayMap_LiteralItems:jsonDecode()
	local arrayOfCatalogSortContentProp_ArrayMap_LiteralItems = ArrayOfCatalogSortContentProp_ArrayMap_LiteralItems.new()

	if self.items ~= nil then
		local items = {}
		for _, item in self.items do
			table.insert(
				items,
				catalog_sort_data.CatalogSortContentData.jsonDecode(item)
			)
		end

		arrayOfCatalogSortContentProp_ArrayMap_LiteralItems.items = items
	end

	return arrayOfCatalogSortContentProp_ArrayMap_LiteralItems
end

ArrayOfCatalogSortContentProp_ArrayMap_LiteralItems.descriptor = {
	name = "ArrayOfCatalogSortContentProp_ArrayMap_LiteralItems",
	fullName = "roblox.apppageplatform.shared.v1beta1.LiteralItems",
}

v.ArrayOfCatalogSortContentProp_ArrayMap_LiteralItems = ArrayOfCatalogSortContentProp_ArrayMap_LiteralItems

typeRegistry.default:register(v.ArrayOfCatalogSortContentProp_ArrayMap_LiteralItems)

local WidgetStyle = {}
WidgetStyle.__index = WidgetStyle

function WidgetStyle.new(p)
	return setmetatable({
		background_layers = if p == nil or p.background_layers == nil then nil else p.background_layers,
	}, WidgetStyle)
end

function WidgetStyle:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.background_layers ~= nil then
		local buf = self.background_layers:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function WidgetStyle.decode(buf: buffer)
	local widgetStyle = WidgetStyle.new()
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
				widgetStyle.background_layers = background_layer.ArrayOfBackgroundLayerProp.decode(buf2)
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

	return widgetStyle
end

function WidgetStyle:jsonEncode()
	local v2 = {}

	if self.background_layers ~= nil then
		v2.backgroundLayers = self.background_layers:jsonEncode()
	end

	return v2
end

function WidgetStyle:jsonDecode()
	local widgetStyle = WidgetStyle.new()

	if self.background_layers ~= nil then
		widgetStyle.background_layers = background_layer.ArrayOfBackgroundLayerProp.jsonDecode(
			self.background_layers
		)
	end

	if self.backgroundLayers ~= nil then
		widgetStyle.background_layers = background_layer.ArrayOfBackgroundLayerProp.jsonDecode(
			self.backgroundLayers
		)
	end

	return widgetStyle
end

WidgetStyle.descriptor = {
	name = "WidgetStyle",
	fullName = "roblox.apppageplatform.shared.v1beta1.WidgetStyle",
}

v.WidgetStyle = WidgetStyle

typeRegistry.default:register(v.WidgetStyle)

local WidgetStyleProp = {}
WidgetStyleProp.__index = WidgetStyleProp

function WidgetStyleProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, WidgetStyleProp)
end

function WidgetStyleProp:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "conditional" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function WidgetStyleProp.decode(buf: buffer)
	local widgetStyleProp = WidgetStyleProp.new()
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
				widgetStyleProp.kind = { type = "literal", value = v.WidgetStyle.decode(buf2) }
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				widgetStyleProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				widgetStyleProp.kind = {
					type = "conditional",
					value = v.WidgetStyleProp_ConditionalOptions.decode(buf2),
				}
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

	return widgetStyleProp
end

function WidgetStyleProp:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value:jsonEncode()
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		end
	end

	return v2
end

function WidgetStyleProp.jsonDecode(data)
	local widgetStyleProp = WidgetStyleProp.new()

	if data.literal ~= nil then
		widgetStyleProp.kind = { type = "literal", value = v.WidgetStyle.jsonDecode(data.literal) }
	end

	if data.binding_path ~= nil then
		widgetStyleProp.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		widgetStyleProp.kind = { type = "binding_path", value = data.bindingPath }
	end

	if data.conditional ~= nil then
		widgetStyleProp.kind = {
			type = "conditional",
			value = v.WidgetStyleProp_ConditionalOptions.jsonDecode(data.conditional),
		}
	end

	return widgetStyleProp
end

WidgetStyleProp.descriptor = {
	name = "WidgetStyleProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.WidgetStyleProp",
}

v.WidgetStyleProp = WidgetStyleProp

typeRegistry.default:register(v.WidgetStyleProp)

local WidgetStyleProp_ConditionalOption = {}
WidgetStyleProp_ConditionalOption.__index = WidgetStyleProp_ConditionalOption

function WidgetStyleProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, WidgetStyleProp_ConditionalOption)
end

function WidgetStyleProp_ConditionalOption:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.condition ~= nil then
		local buf = self.condition:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function WidgetStyleProp_ConditionalOption.decode(buf: buffer)
	local widgetStyleProp_ConditionalOption = WidgetStyleProp_ConditionalOption.new()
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
				widgetStyleProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				widgetStyleProp_ConditionalOption.kind = { type = "literal", value = v.WidgetStyle.decode(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				widgetStyleProp_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return widgetStyleProp_ConditionalOption
end

function WidgetStyleProp_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value:jsonEncode()
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function WidgetStyleProp_ConditionalOption:jsonDecode()
	local widgetStyleProp_ConditionalOption = WidgetStyleProp_ConditionalOption.new()

	if self.condition ~= nil then
		widgetStyleProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		widgetStyleProp_ConditionalOption.kind = { type = "literal", value = v.WidgetStyle.jsonDecode(self.literal) }
	end

	if self.binding_path ~= nil then
		widgetStyleProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		widgetStyleProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	return widgetStyleProp_ConditionalOption
end

WidgetStyleProp_ConditionalOption.descriptor = {
	name = "WidgetStyleProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.WidgetStyleProp_ConditionalOption = WidgetStyleProp_ConditionalOption

typeRegistry.default:register(v.WidgetStyleProp_ConditionalOption)

local WidgetStyleProp_ConditionalOptions = {}
WidgetStyleProp_ConditionalOptions.__index = WidgetStyleProp_ConditionalOptions

function WidgetStyleProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, WidgetStyleProp_ConditionalOptions)
end

function WidgetStyleProp_ConditionalOptions:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.options ~= nil and #self.options > 0 then
		for _, option in self.options do
			local buf = option:encode()
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function WidgetStyleProp_ConditionalOptions.decode(buf: buffer)
	local widgetStyleProp_ConditionalOptions = WidgetStyleProp_ConditionalOptions.new()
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
				table.insert(
					widgetStyleProp_ConditionalOptions.options,
					v.WidgetStyleProp_ConditionalOption.decode(buf2)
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

	return widgetStyleProp_ConditionalOptions
end

function WidgetStyleProp_ConditionalOptions:jsonEncode()
	local v2 = {}

	if self.options ~= nil and #self.options > 0 then
		local options = {}
		for _, option in self.options do
			table.insert(options, option:jsonEncode())
		end
		v2.options = options
	end

	return v2
end

function WidgetStyleProp_ConditionalOptions:jsonDecode()
	local widgetStyleProp_ConditionalOptions = WidgetStyleProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.WidgetStyleProp_ConditionalOption.jsonDecode(option))
		end

		widgetStyleProp_ConditionalOptions.options = options
	end

	return widgetStyleProp_ConditionalOptions
end

WidgetStyleProp_ConditionalOptions.descriptor = {
	name = "WidgetStyleProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.WidgetStyleProp_ConditionalOptions = WidgetStyleProp_ConditionalOptions

typeRegistry.default:register(v.WidgetStyleProp_ConditionalOptions)

return {
	ItemFooter = v.ItemFooter,
	ArrayOfItemFooterProp = v.ArrayOfItemFooterProp,
	ArrayOfItemFooterProp_ConditionalOption = v.ArrayOfItemFooterProp_ConditionalOption,
	ArrayOfItemFooterProp_ConditionalOptions = v.ArrayOfItemFooterProp_ConditionalOptions,
	ArrayOfItemFooterProp_ArrayOfItemFooter = v.ArrayOfItemFooterProp_ArrayOfItemFooter,
	ArrayOfItemFooterProp_ArrayMap = v.ArrayOfItemFooterProp_ArrayMap,
	ArrayOfItemFooterProp_ArrayMap_LiteralItems = v.ArrayOfItemFooterProp_ArrayMap_LiteralItems,
	CardStyle = v.CardStyle,
	CardStyleProp = v.CardStyleProp,
	CardStyleProp_ConditionalOption = v.CardStyleProp_ConditionalOption,
	CardStyleProp_ConditionalOptions = v.CardStyleProp_ConditionalOptions,
	CatalogSortContent = v.CatalogSortContent,
	ArrayOfCatalogSortContentProp = v.ArrayOfCatalogSortContentProp,
	ArrayOfCatalogSortContentProp_ConditionalOption = v.ArrayOfCatalogSortContentProp_ConditionalOption,
	ArrayOfCatalogSortContentProp_ConditionalOptions = v.ArrayOfCatalogSortContentProp_ConditionalOptions,
	ArrayOfCatalogSortContentProp_ArrayOfCatalogSortContent = v.ArrayOfCatalogSortContentProp_ArrayOfCatalogSortContent,
	ArrayOfCatalogSortContentProp_ArrayMap = v.ArrayOfCatalogSortContentProp_ArrayMap,
	ArrayOfCatalogSortContentProp_ArrayMap_LiteralItems = v.ArrayOfCatalogSortContentProp_ArrayMap_LiteralItems,
	WidgetStyle = v.WidgetStyle,
	WidgetStyleProp = v.WidgetStyleProp,
	WidgetStyleProp_ConditionalOption = v.WidgetStyleProp_ConditionalOption,
	WidgetStyleProp_ConditionalOptions = v.WidgetStyleProp_ConditionalOptions,
}