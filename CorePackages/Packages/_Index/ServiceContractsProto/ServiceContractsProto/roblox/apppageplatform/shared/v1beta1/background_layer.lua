local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local prop_condition = require(script.Parent.prop_condition)

local ImageBackground = {}
ImageBackground.__index = ImageBackground

function ImageBackground.new(p)
	return setmetatable({
		resource_identifier = (p == nil or p.resource_identifier == nil) and "" or p.resource_identifier,
	}, ImageBackground)
end

function ImageBackground:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.resource_identifier ~= nil and self.resource_identifier ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.resource_identifier)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ImageBackground.decode(buf: buffer)
	local imageBackground = ImageBackground.new()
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
				imageBackground.resource_identifier = buffer.tostring(buf2)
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

	return imageBackground
end

function ImageBackground:jsonEncode()
	local v2 = {}

	if self.resource_identifier ~= nil and self.resource_identifier ~= "" then
		v2.resourceIdentifier = self.resource_identifier
	end

	return v2
end

function ImageBackground:jsonDecode()
	local imageBackground = ImageBackground.new()

	if self.resource_identifier ~= nil then
		imageBackground.resource_identifier = self.resource_identifier
	end

	if self.resourceIdentifier ~= nil then
		imageBackground.resource_identifier = self.resourceIdentifier
	end

	return imageBackground
end

ImageBackground.descriptor = {
	name = "ImageBackground",
	fullName = "roblox.apppageplatform.shared.v1beta1.ImageBackground",
}

v.ImageBackground = ImageBackground

typeRegistry.default:register(v.ImageBackground)

local BackgroundLayer = {}
BackgroundLayer.__index = BackgroundLayer

function BackgroundLayer.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, BackgroundLayer)
end

function BackgroundLayer:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil and self.kind.type == "image_background" then
		local buf = self.kind.value:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function BackgroundLayer.decode(buf: buffer)
	local backgroundLayer = BackgroundLayer.new()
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
				backgroundLayer.kind = { type = "image_background", value = v.ImageBackground.decode(buf2) }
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

	return backgroundLayer
end

function BackgroundLayer:jsonEncode()
	local v2 = {}

	if self.kind ~= nil and self.kind.type == "image_background" then
		v2.imageBackground = self.kind.value:jsonEncode()
	end

	return v2
end

function BackgroundLayer.jsonDecode(value)
	local backgroundLayer = BackgroundLayer.new()

	if value.image_background ~= nil then
		backgroundLayer.kind = {
			type = "image_background",
			value = v.ImageBackground.jsonDecode(value.image_background),
		}
	end

	if value.imageBackground ~= nil then
		backgroundLayer.kind = {
			type = "image_background",
			value = v.ImageBackground.jsonDecode(value.imageBackground),
		}
	end

	return backgroundLayer
end

BackgroundLayer.descriptor = {
	name = "BackgroundLayer",
	fullName = "roblox.apppageplatform.shared.v1beta1.BackgroundLayer",
}

v.BackgroundLayer = BackgroundLayer

typeRegistry.default:register(v.BackgroundLayer)

local ArrayOfBackgroundLayerProp = {}
ArrayOfBackgroundLayerProp.__index = ArrayOfBackgroundLayerProp

function ArrayOfBackgroundLayerProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, ArrayOfBackgroundLayerProp)
end

function ArrayOfBackgroundLayerProp:encode(): buffer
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

function ArrayOfBackgroundLayerProp.decode(buf: buffer)
	local arrayOfBackgroundLayerProp = ArrayOfBackgroundLayerProp.new()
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
				arrayOfBackgroundLayerProp.kind = {
					type = "literal",
					value = v.ArrayOfBackgroundLayerProp_ArrayOfBackgroundLayer.decode(buf2),
				}
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				arrayOfBackgroundLayerProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				arrayOfBackgroundLayerProp.kind = {
					type = "conditional",
					value = v.ArrayOfBackgroundLayerProp_ConditionalOptions.decode(buf2),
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

	return arrayOfBackgroundLayerProp
end

function ArrayOfBackgroundLayerProp:jsonEncode()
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

function ArrayOfBackgroundLayerProp.jsonDecode(data)
	local arrayOfBackgroundLayerProp = ArrayOfBackgroundLayerProp.new()

	if data.literal ~= nil then
		arrayOfBackgroundLayerProp.kind = {
			type = "literal",
			value = v.ArrayOfBackgroundLayerProp_ArrayOfBackgroundLayer.jsonDecode(data.literal),
		}
	end

	if data.binding_path ~= nil then
		arrayOfBackgroundLayerProp.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		arrayOfBackgroundLayerProp.kind = { type = "binding_path", value = data.bindingPath }
	end

	if data.conditional ~= nil then
		arrayOfBackgroundLayerProp.kind = {
			type = "conditional",
			value = v.ArrayOfBackgroundLayerProp_ConditionalOptions.jsonDecode(data.conditional),
		}
	end

	return arrayOfBackgroundLayerProp
end

ArrayOfBackgroundLayerProp.descriptor = {
	name = "ArrayOfBackgroundLayerProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.ArrayOfBackgroundLayerProp",
}

v.ArrayOfBackgroundLayerProp = ArrayOfBackgroundLayerProp

typeRegistry.default:register(v.ArrayOfBackgroundLayerProp)

local ArrayOfBackgroundLayerProp_ConditionalOption = {}
ArrayOfBackgroundLayerProp_ConditionalOption.__index = ArrayOfBackgroundLayerProp_ConditionalOption

function ArrayOfBackgroundLayerProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, ArrayOfBackgroundLayerProp_ConditionalOption)
end

function ArrayOfBackgroundLayerProp_ConditionalOption:encode(): buffer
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

function ArrayOfBackgroundLayerProp_ConditionalOption.decode(buf: buffer)
	local arrayOfBackgroundLayerProp_ConditionalOption = ArrayOfBackgroundLayerProp_ConditionalOption.new()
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
				arrayOfBackgroundLayerProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				arrayOfBackgroundLayerProp_ConditionalOption.kind = {
					type = "literal",
					value = v.ArrayOfBackgroundLayerProp_ArrayOfBackgroundLayer.decode(buf2),
				}
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				arrayOfBackgroundLayerProp_ConditionalOption.kind = {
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

	return arrayOfBackgroundLayerProp_ConditionalOption
end

function ArrayOfBackgroundLayerProp_ConditionalOption:jsonEncode()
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

function ArrayOfBackgroundLayerProp_ConditionalOption:jsonDecode()
	local arrayOfBackgroundLayerProp_ConditionalOption = ArrayOfBackgroundLayerProp_ConditionalOption.new()

	if self.condition ~= nil then
		arrayOfBackgroundLayerProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		arrayOfBackgroundLayerProp_ConditionalOption.kind = {
			type = "literal",
			value = v.ArrayOfBackgroundLayerProp_ArrayOfBackgroundLayer.jsonDecode(self.literal),
		}
	end

	if self.binding_path ~= nil then
		arrayOfBackgroundLayerProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		arrayOfBackgroundLayerProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	return arrayOfBackgroundLayerProp_ConditionalOption
end

ArrayOfBackgroundLayerProp_ConditionalOption.descriptor = {
	name = "ArrayOfBackgroundLayerProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.ArrayOfBackgroundLayerProp_ConditionalOption = ArrayOfBackgroundLayerProp_ConditionalOption

typeRegistry.default:register(v.ArrayOfBackgroundLayerProp_ConditionalOption)

local ArrayOfBackgroundLayerProp_ConditionalOptions = {}
ArrayOfBackgroundLayerProp_ConditionalOptions.__index = ArrayOfBackgroundLayerProp_ConditionalOptions

function ArrayOfBackgroundLayerProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, ArrayOfBackgroundLayerProp_ConditionalOptions)
end

function ArrayOfBackgroundLayerProp_ConditionalOptions:encode(): buffer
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

function ArrayOfBackgroundLayerProp_ConditionalOptions.decode(buf: buffer)
	local arrayOfBackgroundLayerProp_ConditionalOptions = ArrayOfBackgroundLayerProp_ConditionalOptions.new()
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
					arrayOfBackgroundLayerProp_ConditionalOptions.options,
					v.ArrayOfBackgroundLayerProp_ConditionalOption.decode(buf2)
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

	return arrayOfBackgroundLayerProp_ConditionalOptions
end

function ArrayOfBackgroundLayerProp_ConditionalOptions:jsonEncode()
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

function ArrayOfBackgroundLayerProp_ConditionalOptions:jsonDecode()
	local arrayOfBackgroundLayerProp_ConditionalOptions = ArrayOfBackgroundLayerProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.ArrayOfBackgroundLayerProp_ConditionalOption.jsonDecode(option))
		end

		arrayOfBackgroundLayerProp_ConditionalOptions.options = options
	end

	return arrayOfBackgroundLayerProp_ConditionalOptions
end

ArrayOfBackgroundLayerProp_ConditionalOptions.descriptor = {
	name = "ArrayOfBackgroundLayerProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.ArrayOfBackgroundLayerProp_ConditionalOptions = ArrayOfBackgroundLayerProp_ConditionalOptions

typeRegistry.default:register(v.ArrayOfBackgroundLayerProp_ConditionalOptions)

local ArrayOfBackgroundLayerProp_ArrayOfBackgroundLayer = {}
ArrayOfBackgroundLayerProp_ArrayOfBackgroundLayer.__index = ArrayOfBackgroundLayerProp_ArrayOfBackgroundLayer

function ArrayOfBackgroundLayerProp_ArrayOfBackgroundLayer.new(p)
	return setmetatable({
		array = if p == nil or p.array == nil then {} else p.array,
	}, ArrayOfBackgroundLayerProp_ArrayOfBackgroundLayer)
end

function ArrayOfBackgroundLayerProp_ArrayOfBackgroundLayer:encode(): buffer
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

function ArrayOfBackgroundLayerProp_ArrayOfBackgroundLayer.decode(buf: buffer)
	local arrayOfBackgroundLayerProp_ArrayOfBackgroundLayer = ArrayOfBackgroundLayerProp_ArrayOfBackgroundLayer.new()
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
				table.insert(arrayOfBackgroundLayerProp_ArrayOfBackgroundLayer.array, v.BackgroundLayer.decode(buf2))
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

	return arrayOfBackgroundLayerProp_ArrayOfBackgroundLayer
end

function ArrayOfBackgroundLayerProp_ArrayOfBackgroundLayer:jsonEncode()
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

function ArrayOfBackgroundLayerProp_ArrayOfBackgroundLayer:jsonDecode()
	local arrayOfBackgroundLayerProp_ArrayOfBackgroundLayer = ArrayOfBackgroundLayerProp_ArrayOfBackgroundLayer.new()

	if self.array ~= nil then
		local array = {}
		for _, item in self.array do
			table.insert(array, v.BackgroundLayer.jsonDecode(item))
		end

		arrayOfBackgroundLayerProp_ArrayOfBackgroundLayer.array = array
	end

	return arrayOfBackgroundLayerProp_ArrayOfBackgroundLayer
end

ArrayOfBackgroundLayerProp_ArrayOfBackgroundLayer.descriptor = {
	name = "ArrayOfBackgroundLayerProp_ArrayOfBackgroundLayer",
	fullName = "roblox.apppageplatform.shared.v1beta1.ArrayOfBackgroundLayer",
}

v.ArrayOfBackgroundLayerProp_ArrayOfBackgroundLayer = ArrayOfBackgroundLayerProp_ArrayOfBackgroundLayer

typeRegistry.default:register(v.ArrayOfBackgroundLayerProp_ArrayOfBackgroundLayer)

return {
	ImageBackground = v.ImageBackground,
	BackgroundLayer = v.BackgroundLayer,
	ArrayOfBackgroundLayerProp = v.ArrayOfBackgroundLayerProp,
	ArrayOfBackgroundLayerProp_ConditionalOption = v.ArrayOfBackgroundLayerProp_ConditionalOption,
	ArrayOfBackgroundLayerProp_ConditionalOptions = v.ArrayOfBackgroundLayerProp_ConditionalOptions,
	ArrayOfBackgroundLayerProp_ArrayOfBackgroundLayer = v.ArrayOfBackgroundLayerProp_ArrayOfBackgroundLayer,
}