local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local prop_condition = require(script.Parent.prop_condition)

local AutomaticSizeProp = {}
AutomaticSizeProp.__index = AutomaticSizeProp

function AutomaticSizeProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, AutomaticSizeProp)
end

function AutomaticSizeProp:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)

			source, v2 = proto.writeVarInt(source, v2, v.AutomaticSize.toNumber(self.kind.value))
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

function AutomaticSizeProp.decode(buf: buffer)
	local automaticSizeProp = AutomaticSizeProp.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				automaticSizeProp.kind = {
					type = "literal",
					value = v.AutomaticSize.fromNumber(varIntI32) or varIntI32,
				}
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				automaticSizeProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				automaticSizeProp.kind = {
					type = "conditional",
					value = v.AutomaticSizeProp_ConditionalOptions.decode(buf2),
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

	return automaticSizeProp
end

function AutomaticSizeProp:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			if typeof(self.kind.value) == "number" then
				v2.literal = self.kind.value
			else
				v2.literal = v.AutomaticSize.toNumber(self.kind.value)
			end
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		end
	end

	return v2
end

function AutomaticSizeProp.jsonDecode(data)
	local automaticSizeProp = AutomaticSizeProp.new()

	if data.literal ~= nil then
		automaticSizeProp.kind = {
			type = "literal",
			value = if typeof(data.literal) == "number"
				then v.AutomaticSize.fromNumber(data.literal) or data.literal
				else v.AutomaticSize.fromName(data.literal) or data.literal,
		}
	end

	if data.binding_path ~= nil then
		automaticSizeProp.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		automaticSizeProp.kind = { type = "binding_path", value = data.bindingPath }
	end

	if data.conditional ~= nil then
		automaticSizeProp.kind = {
			type = "conditional",
			value = v.AutomaticSizeProp_ConditionalOptions.jsonDecode(data.conditional),
		}
	end

	return automaticSizeProp
end

AutomaticSizeProp.descriptor = {
	name = "AutomaticSizeProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.AutomaticSizeProp",
}

v.AutomaticSizeProp = AutomaticSizeProp

typeRegistry.default:register(v.AutomaticSizeProp)

local AutomaticSizeProp_ConditionalOption = {}
AutomaticSizeProp_ConditionalOption.__index = AutomaticSizeProp_ConditionalOption

function AutomaticSizeProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, AutomaticSizeProp_ConditionalOption)
end

function AutomaticSizeProp_ConditionalOption:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.condition ~= nil then
		local buf = self.condition:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.varint)

			source, v2 = proto.writeVarInt(source, v2, v.AutomaticSize.toNumber(self.kind.value))
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function AutomaticSizeProp_ConditionalOption.decode(buf: buffer)
	local automaticSizeProp_ConditionalOption = AutomaticSizeProp_ConditionalOption.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 2 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				automaticSizeProp_ConditionalOption.kind = {
					type = "literal",
					value = v.AutomaticSize.fromNumber(varIntI32) or varIntI32,
				}
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				automaticSizeProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				automaticSizeProp_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return automaticSizeProp_ConditionalOption
end

function AutomaticSizeProp_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			if typeof(self.kind.value) == "number" then
				v2.literal = self.kind.value
			else
				v2.literal = v.AutomaticSize.toNumber(self.kind.value)
			end
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function AutomaticSizeProp_ConditionalOption:jsonDecode()
	local automaticSizeProp_ConditionalOption = AutomaticSizeProp_ConditionalOption.new()

	if self.condition ~= nil then
		automaticSizeProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		automaticSizeProp_ConditionalOption.kind = {
			type = "literal",
			value = if typeof(self.literal) == "number"
				then v.AutomaticSize.fromNumber(self.literal) or self.literal
				else v.AutomaticSize.fromName(self.literal) or self.literal,
		}
	end

	if self.binding_path ~= nil then
		automaticSizeProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		automaticSizeProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	return automaticSizeProp_ConditionalOption
end

AutomaticSizeProp_ConditionalOption.descriptor = {
	name = "AutomaticSizeProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.AutomaticSizeProp_ConditionalOption = AutomaticSizeProp_ConditionalOption

typeRegistry.default:register(v.AutomaticSizeProp_ConditionalOption)

local AutomaticSizeProp_ConditionalOptions = {}
AutomaticSizeProp_ConditionalOptions.__index = AutomaticSizeProp_ConditionalOptions

function AutomaticSizeProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, AutomaticSizeProp_ConditionalOptions)
end

function AutomaticSizeProp_ConditionalOptions:encode(): buffer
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

function AutomaticSizeProp_ConditionalOptions.decode(buf: buffer)
	local automaticSizeProp_ConditionalOptions = AutomaticSizeProp_ConditionalOptions.new()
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
					automaticSizeProp_ConditionalOptions.options,
					v.AutomaticSizeProp_ConditionalOption.decode(buf2)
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

	return automaticSizeProp_ConditionalOptions
end

function AutomaticSizeProp_ConditionalOptions:jsonEncode()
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

function AutomaticSizeProp_ConditionalOptions:jsonDecode()
	local automaticSizeProp_ConditionalOptions = AutomaticSizeProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.AutomaticSizeProp_ConditionalOption.jsonDecode(option))
		end

		automaticSizeProp_ConditionalOptions.options = options
	end

	return automaticSizeProp_ConditionalOptions
end

AutomaticSizeProp_ConditionalOptions.descriptor = {
	name = "AutomaticSizeProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.AutomaticSizeProp_ConditionalOptions = AutomaticSizeProp_ConditionalOptions

typeRegistry.default:register(v.AutomaticSizeProp_ConditionalOptions)

local TextTruncateProp = {}
TextTruncateProp.__index = TextTruncateProp

function TextTruncateProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, TextTruncateProp)
end

function TextTruncateProp:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)

			source, v2 = proto.writeVarInt(source, v2, v.TextTruncate.toNumber(self.kind.value))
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

function TextTruncateProp.decode(buf: buffer)
	local textTruncateProp = TextTruncateProp.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				textTruncateProp.kind = {
					type = "literal",
					value = v.TextTruncate.fromNumber(varIntI32) or varIntI32,
				}
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				textTruncateProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				textTruncateProp.kind = {
					type = "conditional",
					value = v.TextTruncateProp_ConditionalOptions.decode(buf2),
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

	return textTruncateProp
end

function TextTruncateProp:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			if typeof(self.kind.value) == "number" then
				v2.literal = self.kind.value
			else
				v2.literal = v.TextTruncate.toNumber(self.kind.value)
			end
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		end
	end

	return v2
end

function TextTruncateProp.jsonDecode(data)
	local textTruncateProp = TextTruncateProp.new()

	if data.literal ~= nil then
		textTruncateProp.kind = {
			type = "literal",
			value = if typeof(data.literal) == "number"
				then v.TextTruncate.fromNumber(data.literal) or data.literal
				else v.TextTruncate.fromName(data.literal) or data.literal,
		}
	end

	if data.binding_path ~= nil then
		textTruncateProp.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		textTruncateProp.kind = { type = "binding_path", value = data.bindingPath }
	end

	if data.conditional ~= nil then
		textTruncateProp.kind = {
			type = "conditional",
			value = v.TextTruncateProp_ConditionalOptions.jsonDecode(data.conditional),
		}
	end

	return textTruncateProp
end

TextTruncateProp.descriptor = {
	name = "TextTruncateProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.TextTruncateProp",
}

v.TextTruncateProp = TextTruncateProp

typeRegistry.default:register(v.TextTruncateProp)

local TextTruncateProp_ConditionalOption = {}
TextTruncateProp_ConditionalOption.__index = TextTruncateProp_ConditionalOption

function TextTruncateProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, TextTruncateProp_ConditionalOption)
end

function TextTruncateProp_ConditionalOption:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.condition ~= nil then
		local buf = self.condition:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.varint)

			source, v2 = proto.writeVarInt(source, v2, v.TextTruncate.toNumber(self.kind.value))
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function TextTruncateProp_ConditionalOption.decode(buf: buffer)
	local textTruncateProp_ConditionalOption = TextTruncateProp_ConditionalOption.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 2 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				textTruncateProp_ConditionalOption.kind = {
					type = "literal",
					value = v.TextTruncate.fromNumber(varIntI32) or varIntI32,
				}
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				textTruncateProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				textTruncateProp_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return textTruncateProp_ConditionalOption
end

function TextTruncateProp_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			if typeof(self.kind.value) == "number" then
				v2.literal = self.kind.value
			else
				v2.literal = v.TextTruncate.toNumber(self.kind.value)
			end
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function TextTruncateProp_ConditionalOption:jsonDecode()
	local textTruncateProp_ConditionalOption = TextTruncateProp_ConditionalOption.new()

	if self.condition ~= nil then
		textTruncateProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		textTruncateProp_ConditionalOption.kind = {
			type = "literal",
			value = if typeof(self.literal) == "number"
				then v.TextTruncate.fromNumber(self.literal) or self.literal
				else v.TextTruncate.fromName(self.literal) or self.literal,
		}
	end

	if self.binding_path ~= nil then
		textTruncateProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		textTruncateProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	return textTruncateProp_ConditionalOption
end

TextTruncateProp_ConditionalOption.descriptor = {
	name = "TextTruncateProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.TextTruncateProp_ConditionalOption = TextTruncateProp_ConditionalOption

typeRegistry.default:register(v.TextTruncateProp_ConditionalOption)

local TextTruncateProp_ConditionalOptions = {}
TextTruncateProp_ConditionalOptions.__index = TextTruncateProp_ConditionalOptions

function TextTruncateProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, TextTruncateProp_ConditionalOptions)
end

function TextTruncateProp_ConditionalOptions:encode(): buffer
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

function TextTruncateProp_ConditionalOptions.decode(buf: buffer)
	local textTruncateProp_ConditionalOptions = TextTruncateProp_ConditionalOptions.new()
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
					textTruncateProp_ConditionalOptions.options,
					v.TextTruncateProp_ConditionalOption.decode(buf2)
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

	return textTruncateProp_ConditionalOptions
end

function TextTruncateProp_ConditionalOptions:jsonEncode()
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

function TextTruncateProp_ConditionalOptions:jsonDecode()
	local textTruncateProp_ConditionalOptions = TextTruncateProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.TextTruncateProp_ConditionalOption.jsonDecode(option))
		end

		textTruncateProp_ConditionalOptions.options = options
	end

	return textTruncateProp_ConditionalOptions
end

TextTruncateProp_ConditionalOptions.descriptor = {
	name = "TextTruncateProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.TextTruncateProp_ConditionalOptions = TextTruncateProp_ConditionalOptions

typeRegistry.default:register(v.TextTruncateProp_ConditionalOptions)

local TextXAlignmentProp = {}
TextXAlignmentProp.__index = TextXAlignmentProp

function TextXAlignmentProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, TextXAlignmentProp)
end

function TextXAlignmentProp:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)

			source, v2 = proto.writeVarInt(source, v2, v.TextXAlignment.toNumber(self.kind.value))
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

function TextXAlignmentProp.decode(buf: buffer)
	local textXAlignmentProp = TextXAlignmentProp.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				textXAlignmentProp.kind = {
					type = "literal",
					value = v.TextXAlignment.fromNumber(varIntI32) or varIntI32,
				}
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				textXAlignmentProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				textXAlignmentProp.kind = {
					type = "conditional",
					value = v.TextXAlignmentProp_ConditionalOptions.decode(buf2),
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

	return textXAlignmentProp
end

function TextXAlignmentProp:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			if typeof(self.kind.value) == "number" then
				v2.literal = self.kind.value
			else
				v2.literal = v.TextXAlignment.toNumber(self.kind.value)
			end
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		end
	end

	return v2
end

function TextXAlignmentProp.jsonDecode(data)
	local textXAlignmentProp = TextXAlignmentProp.new()

	if data.literal ~= nil then
		textXAlignmentProp.kind = {
			type = "literal",
			value = if typeof(data.literal) == "number"
				then v.TextXAlignment.fromNumber(data.literal) or data.literal
				else v.TextXAlignment.fromName(data.literal) or data.literal,
		}
	end

	if data.binding_path ~= nil then
		textXAlignmentProp.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		textXAlignmentProp.kind = { type = "binding_path", value = data.bindingPath }
	end

	if data.conditional ~= nil then
		textXAlignmentProp.kind = {
			type = "conditional",
			value = v.TextXAlignmentProp_ConditionalOptions.jsonDecode(data.conditional),
		}
	end

	return textXAlignmentProp
end

TextXAlignmentProp.descriptor = {
	name = "TextXAlignmentProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.TextXAlignmentProp",
}

v.TextXAlignmentProp = TextXAlignmentProp

typeRegistry.default:register(v.TextXAlignmentProp)

local TextXAlignmentProp_ConditionalOption = {}
TextXAlignmentProp_ConditionalOption.__index = TextXAlignmentProp_ConditionalOption

function TextXAlignmentProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, TextXAlignmentProp_ConditionalOption)
end

function TextXAlignmentProp_ConditionalOption:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.condition ~= nil then
		local buf = self.condition:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.varint)

			source, v2 = proto.writeVarInt(source, v2, v.TextXAlignment.toNumber(self.kind.value))
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function TextXAlignmentProp_ConditionalOption.decode(buf: buffer)
	local textXAlignmentProp_ConditionalOption = TextXAlignmentProp_ConditionalOption.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 2 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				textXAlignmentProp_ConditionalOption.kind = {
					type = "literal",
					value = v.TextXAlignment.fromNumber(varIntI32) or varIntI32,
				}
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				textXAlignmentProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				textXAlignmentProp_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return textXAlignmentProp_ConditionalOption
end

function TextXAlignmentProp_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			if typeof(self.kind.value) == "number" then
				v2.literal = self.kind.value
			else
				v2.literal = v.TextXAlignment.toNumber(self.kind.value)
			end
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function TextXAlignmentProp_ConditionalOption:jsonDecode()
	local textXAlignmentProp_ConditionalOption = TextXAlignmentProp_ConditionalOption.new()

	if self.condition ~= nil then
		textXAlignmentProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		textXAlignmentProp_ConditionalOption.kind = {
			type = "literal",
			value = if typeof(self.literal) == "number"
				then v.TextXAlignment.fromNumber(self.literal) or self.literal
				else v.TextXAlignment.fromName(self.literal) or self.literal,
		}
	end

	if self.binding_path ~= nil then
		textXAlignmentProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		textXAlignmentProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	return textXAlignmentProp_ConditionalOption
end

TextXAlignmentProp_ConditionalOption.descriptor = {
	name = "TextXAlignmentProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.TextXAlignmentProp_ConditionalOption = TextXAlignmentProp_ConditionalOption

typeRegistry.default:register(v.TextXAlignmentProp_ConditionalOption)

local TextXAlignmentProp_ConditionalOptions = {}
TextXAlignmentProp_ConditionalOptions.__index = TextXAlignmentProp_ConditionalOptions

function TextXAlignmentProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, TextXAlignmentProp_ConditionalOptions)
end

function TextXAlignmentProp_ConditionalOptions:encode(): buffer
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

function TextXAlignmentProp_ConditionalOptions.decode(buf: buffer)
	local textXAlignmentProp_ConditionalOptions = TextXAlignmentProp_ConditionalOptions.new()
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
					textXAlignmentProp_ConditionalOptions.options,
					v.TextXAlignmentProp_ConditionalOption.decode(buf2)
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

	return textXAlignmentProp_ConditionalOptions
end

function TextXAlignmentProp_ConditionalOptions:jsonEncode()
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

function TextXAlignmentProp_ConditionalOptions:jsonDecode()
	local textXAlignmentProp_ConditionalOptions = TextXAlignmentProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.TextXAlignmentProp_ConditionalOption.jsonDecode(option))
		end

		textXAlignmentProp_ConditionalOptions.options = options
	end

	return textXAlignmentProp_ConditionalOptions
end

TextXAlignmentProp_ConditionalOptions.descriptor = {
	name = "TextXAlignmentProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.TextXAlignmentProp_ConditionalOptions = TextXAlignmentProp_ConditionalOptions

typeRegistry.default:register(v.TextXAlignmentProp_ConditionalOptions)

local TextYAlignmentProp = {}
TextYAlignmentProp.__index = TextYAlignmentProp

function TextYAlignmentProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, TextYAlignmentProp)
end

function TextYAlignmentProp:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)

			source, v2 = proto.writeVarInt(source, v2, v.TextYAlignment.toNumber(self.kind.value))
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

function TextYAlignmentProp.decode(buf: buffer)
	local textYAlignmentProp = TextYAlignmentProp.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				textYAlignmentProp.kind = {
					type = "literal",
					value = v.TextYAlignment.fromNumber(varIntI32) or varIntI32,
				}
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				textYAlignmentProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				textYAlignmentProp.kind = {
					type = "conditional",
					value = v.TextYAlignmentProp_ConditionalOptions.decode(buf2),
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

	return textYAlignmentProp
end

function TextYAlignmentProp:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			if typeof(self.kind.value) == "number" then
				v2.literal = self.kind.value
			else
				v2.literal = v.TextYAlignment.toNumber(self.kind.value)
			end
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		end
	end

	return v2
end

function TextYAlignmentProp.jsonDecode(data)
	local textYAlignmentProp = TextYAlignmentProp.new()

	if data.literal ~= nil then
		textYAlignmentProp.kind = {
			type = "literal",
			value = if typeof(data.literal) == "number"
				then v.TextYAlignment.fromNumber(data.literal) or data.literal
				else v.TextYAlignment.fromName(data.literal) or data.literal,
		}
	end

	if data.binding_path ~= nil then
		textYAlignmentProp.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		textYAlignmentProp.kind = { type = "binding_path", value = data.bindingPath }
	end

	if data.conditional ~= nil then
		textYAlignmentProp.kind = {
			type = "conditional",
			value = v.TextYAlignmentProp_ConditionalOptions.jsonDecode(data.conditional),
		}
	end

	return textYAlignmentProp
end

TextYAlignmentProp.descriptor = {
	name = "TextYAlignmentProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.TextYAlignmentProp",
}

v.TextYAlignmentProp = TextYAlignmentProp

typeRegistry.default:register(v.TextYAlignmentProp)

local TextYAlignmentProp_ConditionalOption = {}
TextYAlignmentProp_ConditionalOption.__index = TextYAlignmentProp_ConditionalOption

function TextYAlignmentProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, TextYAlignmentProp_ConditionalOption)
end

function TextYAlignmentProp_ConditionalOption:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.condition ~= nil then
		local buf = self.condition:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.varint)

			source, v2 = proto.writeVarInt(source, v2, v.TextYAlignment.toNumber(self.kind.value))
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function TextYAlignmentProp_ConditionalOption.decode(buf: buffer)
	local textYAlignmentProp_ConditionalOption = TextYAlignmentProp_ConditionalOption.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 2 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				textYAlignmentProp_ConditionalOption.kind = {
					type = "literal",
					value = v.TextYAlignment.fromNumber(varIntI32) or varIntI32,
				}
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				textYAlignmentProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				textYAlignmentProp_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return textYAlignmentProp_ConditionalOption
end

function TextYAlignmentProp_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			if typeof(self.kind.value) == "number" then
				v2.literal = self.kind.value
			else
				v2.literal = v.TextYAlignment.toNumber(self.kind.value)
			end
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function TextYAlignmentProp_ConditionalOption:jsonDecode()
	local textYAlignmentProp_ConditionalOption = TextYAlignmentProp_ConditionalOption.new()

	if self.condition ~= nil then
		textYAlignmentProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		textYAlignmentProp_ConditionalOption.kind = {
			type = "literal",
			value = if typeof(self.literal) == "number"
				then v.TextYAlignment.fromNumber(self.literal) or self.literal
				else v.TextYAlignment.fromName(self.literal) or self.literal,
		}
	end

	if self.binding_path ~= nil then
		textYAlignmentProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		textYAlignmentProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	return textYAlignmentProp_ConditionalOption
end

TextYAlignmentProp_ConditionalOption.descriptor = {
	name = "TextYAlignmentProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.TextYAlignmentProp_ConditionalOption = TextYAlignmentProp_ConditionalOption

typeRegistry.default:register(v.TextYAlignmentProp_ConditionalOption)

local TextYAlignmentProp_ConditionalOptions = {}
TextYAlignmentProp_ConditionalOptions.__index = TextYAlignmentProp_ConditionalOptions

function TextYAlignmentProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, TextYAlignmentProp_ConditionalOptions)
end

function TextYAlignmentProp_ConditionalOptions:encode(): buffer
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

function TextYAlignmentProp_ConditionalOptions.decode(buf: buffer)
	local textYAlignmentProp_ConditionalOptions = TextYAlignmentProp_ConditionalOptions.new()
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
					textYAlignmentProp_ConditionalOptions.options,
					v.TextYAlignmentProp_ConditionalOption.decode(buf2)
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

	return textYAlignmentProp_ConditionalOptions
end

function TextYAlignmentProp_ConditionalOptions:jsonEncode()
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

function TextYAlignmentProp_ConditionalOptions:jsonDecode()
	local textYAlignmentProp_ConditionalOptions = TextYAlignmentProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.TextYAlignmentProp_ConditionalOption.jsonDecode(option))
		end

		textYAlignmentProp_ConditionalOptions.options = options
	end

	return textYAlignmentProp_ConditionalOptions
end

TextYAlignmentProp_ConditionalOptions.descriptor = {
	name = "TextYAlignmentProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.TextYAlignmentProp_ConditionalOptions = TextYAlignmentProp_ConditionalOptions

typeRegistry.default:register(v.TextYAlignmentProp_ConditionalOptions)

local UIFlexModeProp = {}
UIFlexModeProp.__index = UIFlexModeProp

function UIFlexModeProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, UIFlexModeProp)
end

function UIFlexModeProp:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)
			source, v2 = proto.writeVarInt(source, v2, v.UIFlexMode.toNumber(self.kind.value))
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

function UIFlexModeProp.decode(buf: buffer)
	local uiFlexModeProp = UIFlexModeProp.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				uiFlexModeProp.kind = {
					type = "literal",
					value = v.UIFlexMode.fromNumber(varIntI32) or varIntI32,
				}
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				uiFlexModeProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				uiFlexModeProp.kind = { type = "conditional", value = v.UIFlexModeProp_ConditionalOptions.decode(buf2) }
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

	return uiFlexModeProp
end

function UIFlexModeProp:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			if typeof(self.kind.value) == "number" then
				v2.literal = self.kind.value
			else
				v2.literal = v.UIFlexMode.toNumber(self.kind.value)
			end
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		end
	end

	return v2
end

function UIFlexModeProp.jsonDecode(data)
	local uiFlexModeProp = UIFlexModeProp.new()

	if data.literal ~= nil then
		uiFlexModeProp.kind = {
			type = "literal",
			value = if typeof(data.literal) == "number"
				then v.UIFlexMode.fromNumber(data.literal) or data.literal
				else v.UIFlexMode.fromName(data.literal) or data.literal,
		}
	end

	if data.binding_path ~= nil then
		uiFlexModeProp.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		uiFlexModeProp.kind = { type = "binding_path", value = data.bindingPath }
	end

	if data.conditional ~= nil then
		uiFlexModeProp.kind = {
			type = "conditional",
			value = v.UIFlexModeProp_ConditionalOptions.jsonDecode(data.conditional),
		}
	end

	return uiFlexModeProp
end

UIFlexModeProp.descriptor = {
	name = "UIFlexModeProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.UIFlexModeProp",
}

v.UIFlexModeProp = UIFlexModeProp

typeRegistry.default:register(v.UIFlexModeProp)

local UIFlexModeProp_ConditionalOption = {}
UIFlexModeProp_ConditionalOption.__index = UIFlexModeProp_ConditionalOption

function UIFlexModeProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, UIFlexModeProp_ConditionalOption)
end

function UIFlexModeProp_ConditionalOption:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.condition ~= nil then
		local buf = self.condition:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.varint)
			source, v2 = proto.writeVarInt(source, v2, v.UIFlexMode.toNumber(self.kind.value))
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function UIFlexModeProp_ConditionalOption.decode(buf: buffer)
	local uiFlexModeProp_ConditionalOption = UIFlexModeProp_ConditionalOption.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 2 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				uiFlexModeProp_ConditionalOption.kind = {
					type = "literal",
					value = v.UIFlexMode.fromNumber(varIntI32) or varIntI32,
				}
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				uiFlexModeProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				uiFlexModeProp_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return uiFlexModeProp_ConditionalOption
end

function UIFlexModeProp_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			if typeof(self.kind.value) == "number" then
				v2.literal = self.kind.value
			else
				v2.literal = v.UIFlexMode.toNumber(self.kind.value)
			end
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function UIFlexModeProp_ConditionalOption:jsonDecode()
	local uiFlexModeProp_ConditionalOption = UIFlexModeProp_ConditionalOption.new()

	if self.condition ~= nil then
		uiFlexModeProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		uiFlexModeProp_ConditionalOption.kind = {
			type = "literal",
			value = if typeof(self.literal) == "number"
				then v.UIFlexMode.fromNumber(self.literal) or self.literal
				else v.UIFlexMode.fromName(self.literal) or self.literal,
		}
	end

	if self.binding_path ~= nil then
		uiFlexModeProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		uiFlexModeProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	return uiFlexModeProp_ConditionalOption
end

UIFlexModeProp_ConditionalOption.descriptor = {
	name = "UIFlexModeProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.UIFlexModeProp_ConditionalOption = UIFlexModeProp_ConditionalOption

typeRegistry.default:register(v.UIFlexModeProp_ConditionalOption)

local UIFlexModeProp_ConditionalOptions = {}
UIFlexModeProp_ConditionalOptions.__index = UIFlexModeProp_ConditionalOptions

function UIFlexModeProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, UIFlexModeProp_ConditionalOptions)
end

function UIFlexModeProp_ConditionalOptions:encode(): buffer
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

function UIFlexModeProp_ConditionalOptions.decode(buf: buffer)
	local uiFlexModeProp_ConditionalOptions = UIFlexModeProp_ConditionalOptions.new()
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
				table.insert(uiFlexModeProp_ConditionalOptions.options, v.UIFlexModeProp_ConditionalOption.decode(buf2))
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

	return uiFlexModeProp_ConditionalOptions
end

function UIFlexModeProp_ConditionalOptions:jsonEncode()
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

function UIFlexModeProp_ConditionalOptions:jsonDecode()
	local uiFlexModeProp_ConditionalOptions = UIFlexModeProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.UIFlexModeProp_ConditionalOption.jsonDecode(option))
		end

		uiFlexModeProp_ConditionalOptions.options = options
	end

	return uiFlexModeProp_ConditionalOptions
end

UIFlexModeProp_ConditionalOptions.descriptor = {
	name = "UIFlexModeProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.UIFlexModeProp_ConditionalOptions = UIFlexModeProp_ConditionalOptions

typeRegistry.default:register(v.UIFlexModeProp_ConditionalOptions)

local ScaleTypeProp = {}
ScaleTypeProp.__index = ScaleTypeProp

function ScaleTypeProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, ScaleTypeProp)
end

function ScaleTypeProp:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)
			source, v2 = proto.writeVarInt(source, v2, v.ScaleType.toNumber(self.kind.value))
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

function ScaleTypeProp.decode(buf: buffer)
	local scaleTypeProp = ScaleTypeProp.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				scaleTypeProp.kind = {
					type = "literal",
					value = v.ScaleType.fromNumber(varIntI32) or varIntI32,
				}
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				scaleTypeProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				scaleTypeProp.kind = { type = "conditional", value = v.ScaleTypeProp_ConditionalOptions.decode(buf2) }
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

	return scaleTypeProp
end

function ScaleTypeProp:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			if typeof(self.kind.value) == "number" then
				v2.literal = self.kind.value
			else
				v2.literal = v.ScaleType.toNumber(self.kind.value)
			end
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		end
	end

	return v2
end

function ScaleTypeProp.jsonDecode(data)
	local scaleTypeProp = ScaleTypeProp.new()

	if data.literal ~= nil then
		scaleTypeProp.kind = {
			type = "literal",
			value = if typeof(data.literal) == "number"
				then v.ScaleType.fromNumber(data.literal) or data.literal
				else v.ScaleType.fromName(data.literal) or data.literal,
		}
	end

	if data.binding_path ~= nil then
		scaleTypeProp.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		scaleTypeProp.kind = { type = "binding_path", value = data.bindingPath }
	end

	if data.conditional ~= nil then
		scaleTypeProp.kind = {
			type = "conditional",
			value = v.ScaleTypeProp_ConditionalOptions.jsonDecode(data.conditional),
		}
	end

	return scaleTypeProp
end

ScaleTypeProp.descriptor = {
	name = "ScaleTypeProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.ScaleTypeProp",
}

v.ScaleTypeProp = ScaleTypeProp

typeRegistry.default:register(v.ScaleTypeProp)

local ScaleTypeProp_ConditionalOption = {}
ScaleTypeProp_ConditionalOption.__index = ScaleTypeProp_ConditionalOption

function ScaleTypeProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, ScaleTypeProp_ConditionalOption)
end

function ScaleTypeProp_ConditionalOption:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.condition ~= nil then
		local buf = self.condition:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.varint)
			source, v2 = proto.writeVarInt(source, v2, v.ScaleType.toNumber(self.kind.value))
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ScaleTypeProp_ConditionalOption.decode(buf: buffer)
	local scaleTypeProp_ConditionalOption = ScaleTypeProp_ConditionalOption.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 2 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				scaleTypeProp_ConditionalOption.kind = {
					type = "literal",
					value = v.ScaleType.fromNumber(varIntI32) or varIntI32,
				}
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				scaleTypeProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				scaleTypeProp_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return scaleTypeProp_ConditionalOption
end

function ScaleTypeProp_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			if typeof(self.kind.value) == "number" then
				v2.literal = self.kind.value
			else
				v2.literal = v.ScaleType.toNumber(self.kind.value)
			end
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function ScaleTypeProp_ConditionalOption:jsonDecode()
	local scaleTypeProp_ConditionalOption = ScaleTypeProp_ConditionalOption.new()

	if self.condition ~= nil then
		scaleTypeProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		scaleTypeProp_ConditionalOption.kind = {
			type = "literal",
			value = if typeof(self.literal) == "number"
				then v.ScaleType.fromNumber(self.literal) or self.literal
				else v.ScaleType.fromName(self.literal) or self.literal,
		}
	end

	if self.binding_path ~= nil then
		scaleTypeProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		scaleTypeProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	return scaleTypeProp_ConditionalOption
end

ScaleTypeProp_ConditionalOption.descriptor = {
	name = "ScaleTypeProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.ScaleTypeProp_ConditionalOption = ScaleTypeProp_ConditionalOption

typeRegistry.default:register(v.ScaleTypeProp_ConditionalOption)

local ScaleTypeProp_ConditionalOptions = {}
ScaleTypeProp_ConditionalOptions.__index = ScaleTypeProp_ConditionalOptions

function ScaleTypeProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, ScaleTypeProp_ConditionalOptions)
end

function ScaleTypeProp_ConditionalOptions:encode(): buffer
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

function ScaleTypeProp_ConditionalOptions.decode(buf: buffer)
	local scaleTypeProp_ConditionalOptions = ScaleTypeProp_ConditionalOptions.new()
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
				table.insert(scaleTypeProp_ConditionalOptions.options, v.ScaleTypeProp_ConditionalOption.decode(buf2))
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

	return scaleTypeProp_ConditionalOptions
end

function ScaleTypeProp_ConditionalOptions:jsonEncode()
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

function ScaleTypeProp_ConditionalOptions:jsonDecode()
	local scaleTypeProp_ConditionalOptions = ScaleTypeProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.ScaleTypeProp_ConditionalOption.jsonDecode(option))
		end

		scaleTypeProp_ConditionalOptions.options = options
	end

	return scaleTypeProp_ConditionalOptions
end

ScaleTypeProp_ConditionalOptions.descriptor = {
	name = "ScaleTypeProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.ScaleTypeProp_ConditionalOptions = ScaleTypeProp_ConditionalOptions

typeRegistry.default:register(v.ScaleTypeProp_ConditionalOptions)

local ResamplerModeProp = {}
ResamplerModeProp.__index = ResamplerModeProp

function ResamplerModeProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, ResamplerModeProp)
end

function ResamplerModeProp:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)

			source, v2 = proto.writeVarInt(source, v2, v.ResamplerMode.toNumber(self.kind.value))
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

function ResamplerModeProp.decode(buf: buffer)
	local resamplerModeProp = ResamplerModeProp.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				resamplerModeProp.kind = {
					type = "literal",
					value = v.ResamplerMode.fromNumber(varIntI32) or varIntI32,
				}
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				resamplerModeProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				resamplerModeProp.kind = {
					type = "conditional",
					value = v.ResamplerModeProp_ConditionalOptions.decode(buf2),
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

	return resamplerModeProp
end

function ResamplerModeProp:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			if typeof(self.kind.value) == "number" then
				v2.literal = self.kind.value
			else
				v2.literal = v.ResamplerMode.toNumber(self.kind.value)
			end
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		end
	end

	return v2
end

function ResamplerModeProp.jsonDecode(data)
	local resamplerModeProp = ResamplerModeProp.new()

	if data.literal ~= nil then
		resamplerModeProp.kind = {
			type = "literal",
			value = if typeof(data.literal) == "number"
				then v.ResamplerMode.fromNumber(data.literal) or data.literal
				else v.ResamplerMode.fromName(data.literal) or data.literal,
		}
	end

	if data.binding_path ~= nil then
		resamplerModeProp.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		resamplerModeProp.kind = { type = "binding_path", value = data.bindingPath }
	end

	if data.conditional ~= nil then
		resamplerModeProp.kind = {
			type = "conditional",
			value = v.ResamplerModeProp_ConditionalOptions.jsonDecode(data.conditional),
		}
	end

	return resamplerModeProp
end

ResamplerModeProp.descriptor = {
	name = "ResamplerModeProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.ResamplerModeProp",
}

v.ResamplerModeProp = ResamplerModeProp

typeRegistry.default:register(v.ResamplerModeProp)

local ResamplerModeProp_ConditionalOption = {}
ResamplerModeProp_ConditionalOption.__index = ResamplerModeProp_ConditionalOption

function ResamplerModeProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, ResamplerModeProp_ConditionalOption)
end

function ResamplerModeProp_ConditionalOption:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.condition ~= nil then
		local buf = self.condition:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.varint)

			source, v2 = proto.writeVarInt(source, v2, v.ResamplerMode.toNumber(self.kind.value))
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ResamplerModeProp_ConditionalOption.decode(buf: buffer)
	local resamplerModeProp_ConditionalOption = ResamplerModeProp_ConditionalOption.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 2 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				resamplerModeProp_ConditionalOption.kind = {
					type = "literal",
					value = v.ResamplerMode.fromNumber(varIntI32) or varIntI32,
				}
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				resamplerModeProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				resamplerModeProp_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return resamplerModeProp_ConditionalOption
end

function ResamplerModeProp_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			if typeof(self.kind.value) == "number" then
				v2.literal = self.kind.value
			else
				v2.literal = v.ResamplerMode.toNumber(self.kind.value)
			end
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function ResamplerModeProp_ConditionalOption:jsonDecode()
	local resamplerModeProp_ConditionalOption = ResamplerModeProp_ConditionalOption.new()

	if self.condition ~= nil then
		resamplerModeProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		resamplerModeProp_ConditionalOption.kind = {
			type = "literal",
			value = if typeof(self.literal) == "number"
				then v.ResamplerMode.fromNumber(self.literal) or self.literal
				else v.ResamplerMode.fromName(self.literal) or self.literal,
		}
	end

	if self.binding_path ~= nil then
		resamplerModeProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		resamplerModeProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	return resamplerModeProp_ConditionalOption
end

ResamplerModeProp_ConditionalOption.descriptor = {
	name = "ResamplerModeProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.ResamplerModeProp_ConditionalOption = ResamplerModeProp_ConditionalOption

typeRegistry.default:register(v.ResamplerModeProp_ConditionalOption)

local ResamplerModeProp_ConditionalOptions = {}
ResamplerModeProp_ConditionalOptions.__index = ResamplerModeProp_ConditionalOptions

function ResamplerModeProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, ResamplerModeProp_ConditionalOptions)
end

function ResamplerModeProp_ConditionalOptions:encode(): buffer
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

function ResamplerModeProp_ConditionalOptions.decode(buf: buffer)
	local resamplerModeProp_ConditionalOptions = ResamplerModeProp_ConditionalOptions.new()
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
					resamplerModeProp_ConditionalOptions.options,
					v.ResamplerModeProp_ConditionalOption.decode(buf2)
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

	return resamplerModeProp_ConditionalOptions
end

function ResamplerModeProp_ConditionalOptions:jsonEncode()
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

function ResamplerModeProp_ConditionalOptions:jsonDecode()
	local resamplerModeProp_ConditionalOptions = ResamplerModeProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.ResamplerModeProp_ConditionalOption.jsonDecode(option))
		end

		resamplerModeProp_ConditionalOptions.options = options
	end

	return resamplerModeProp_ConditionalOptions
end

ResamplerModeProp_ConditionalOptions.descriptor = {
	name = "ResamplerModeProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.ResamplerModeProp_ConditionalOptions = ResamplerModeProp_ConditionalOptions

typeRegistry.default:register(v.ResamplerModeProp_ConditionalOptions)

local SizeConstraintProp = {}
SizeConstraintProp.__index = SizeConstraintProp

function SizeConstraintProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, SizeConstraintProp)
end

function SizeConstraintProp:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)

			source, v2 = proto.writeVarInt(source, v2, v.SizeConstraint.toNumber(self.kind.value))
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

function SizeConstraintProp.decode(buf: buffer)
	local sizeConstraintProp = SizeConstraintProp.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				sizeConstraintProp.kind = {
					type = "literal",
					value = v.SizeConstraint.fromNumber(varIntI32) or varIntI32,
				}
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				sizeConstraintProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				sizeConstraintProp.kind = {
					type = "conditional",
					value = v.SizeConstraintProp_ConditionalOptions.decode(buf2),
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

	return sizeConstraintProp
end

function SizeConstraintProp:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			if typeof(self.kind.value) == "number" then
				v2.literal = self.kind.value
			else
				v2.literal = v.SizeConstraint.toNumber(self.kind.value)
			end
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		end
	end

	return v2
end

function SizeConstraintProp.jsonDecode(data)
	local sizeConstraintProp = SizeConstraintProp.new()

	if data.literal ~= nil then
		sizeConstraintProp.kind = {
			type = "literal",
			value = if typeof(data.literal) == "number"
				then v.SizeConstraint.fromNumber(data.literal) or data.literal
				else v.SizeConstraint.fromName(data.literal) or data.literal,
		}
	end

	if data.binding_path ~= nil then
		sizeConstraintProp.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		sizeConstraintProp.kind = { type = "binding_path", value = data.bindingPath }
	end

	if data.conditional ~= nil then
		sizeConstraintProp.kind = {
			type = "conditional",
			value = v.SizeConstraintProp_ConditionalOptions.jsonDecode(data.conditional),
		}
	end

	return sizeConstraintProp
end

SizeConstraintProp.descriptor = {
	name = "SizeConstraintProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.SizeConstraintProp",
}

v.SizeConstraintProp = SizeConstraintProp

typeRegistry.default:register(v.SizeConstraintProp)

local SizeConstraintProp_ConditionalOption = {}
SizeConstraintProp_ConditionalOption.__index = SizeConstraintProp_ConditionalOption

function SizeConstraintProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, SizeConstraintProp_ConditionalOption)
end

function SizeConstraintProp_ConditionalOption:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.condition ~= nil then
		local buf = self.condition:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.varint)

			source, v2 = proto.writeVarInt(source, v2, v.SizeConstraint.toNumber(self.kind.value))
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function SizeConstraintProp_ConditionalOption.decode(buf: buffer)
	local sizeConstraintProp_ConditionalOption = SizeConstraintProp_ConditionalOption.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 2 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				sizeConstraintProp_ConditionalOption.kind = {
					type = "literal",
					value = v.SizeConstraint.fromNumber(varIntI32) or varIntI32,
				}
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				sizeConstraintProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				sizeConstraintProp_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return sizeConstraintProp_ConditionalOption
end

function SizeConstraintProp_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			if typeof(self.kind.value) == "number" then
				v2.literal = self.kind.value
			else
				v2.literal = v.SizeConstraint.toNumber(self.kind.value)
			end
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function SizeConstraintProp_ConditionalOption:jsonDecode()
	local sizeConstraintProp_ConditionalOption = SizeConstraintProp_ConditionalOption.new()

	if self.condition ~= nil then
		sizeConstraintProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		sizeConstraintProp_ConditionalOption.kind = {
			type = "literal",
			value = if typeof(self.literal) == "number"
				then v.SizeConstraint.fromNumber(self.literal) or self.literal
				else v.SizeConstraint.fromName(self.literal) or self.literal,
		}
	end

	if self.binding_path ~= nil then
		sizeConstraintProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		sizeConstraintProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	return sizeConstraintProp_ConditionalOption
end

SizeConstraintProp_ConditionalOption.descriptor = {
	name = "SizeConstraintProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.SizeConstraintProp_ConditionalOption = SizeConstraintProp_ConditionalOption

typeRegistry.default:register(v.SizeConstraintProp_ConditionalOption)

local SizeConstraintProp_ConditionalOptions = {}
SizeConstraintProp_ConditionalOptions.__index = SizeConstraintProp_ConditionalOptions

function SizeConstraintProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, SizeConstraintProp_ConditionalOptions)
end

function SizeConstraintProp_ConditionalOptions:encode(): buffer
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

function SizeConstraintProp_ConditionalOptions.decode(buf: buffer)
	local sizeConstraintProp_ConditionalOptions = SizeConstraintProp_ConditionalOptions.new()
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
					sizeConstraintProp_ConditionalOptions.options,
					v.SizeConstraintProp_ConditionalOption.decode(buf2)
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

	return sizeConstraintProp_ConditionalOptions
end

function SizeConstraintProp_ConditionalOptions:jsonEncode()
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

function SizeConstraintProp_ConditionalOptions:jsonDecode()
	local sizeConstraintProp_ConditionalOptions = SizeConstraintProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.SizeConstraintProp_ConditionalOption.jsonDecode(option))
		end

		sizeConstraintProp_ConditionalOptions.options = options
	end

	return sizeConstraintProp_ConditionalOptions
end

SizeConstraintProp_ConditionalOptions.descriptor = {
	name = "SizeConstraintProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.SizeConstraintProp_ConditionalOptions = SizeConstraintProp_ConditionalOptions

typeRegistry.default:register(v.SizeConstraintProp_ConditionalOptions)

local HorizontalAlignmentProp = {}
HorizontalAlignmentProp.__index = HorizontalAlignmentProp

function HorizontalAlignmentProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, HorizontalAlignmentProp)
end

function HorizontalAlignmentProp:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)

			source, v2 = proto.writeVarInt(source, v2, v.HorizontalAlignment.toNumber(self.kind.value))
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

function HorizontalAlignmentProp.decode(buf: buffer)
	local horizontalAlignmentProp = HorizontalAlignmentProp.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				horizontalAlignmentProp.kind = {
					type = "literal",
					value = v.HorizontalAlignment.fromNumber(varIntI32) or varIntI32,
				}
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				horizontalAlignmentProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				horizontalAlignmentProp.kind = {
					type = "conditional",
					value = v.HorizontalAlignmentProp_ConditionalOptions.decode(buf2),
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

	return horizontalAlignmentProp
end

function HorizontalAlignmentProp:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			if typeof(self.kind.value) == "number" then
				v2.literal = self.kind.value
			else
				v2.literal = v.HorizontalAlignment.toNumber(self.kind.value)
			end
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		end
	end

	return v2
end

function HorizontalAlignmentProp.jsonDecode(data)
	local horizontalAlignmentProp = HorizontalAlignmentProp.new()

	if data.literal ~= nil then
		horizontalAlignmentProp.kind = {
			type = "literal",
			value = if typeof(data.literal) == "number"
				then v.HorizontalAlignment.fromNumber(data.literal) or data.literal
				else v.HorizontalAlignment.fromName(data.literal) or data.literal,
		}
	end

	if data.binding_path ~= nil then
		horizontalAlignmentProp.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		horizontalAlignmentProp.kind = { type = "binding_path", value = data.bindingPath }
	end

	if data.conditional ~= nil then
		horizontalAlignmentProp.kind = {
			type = "conditional",
			value = v.HorizontalAlignmentProp_ConditionalOptions.jsonDecode(data.conditional),
		}
	end

	return horizontalAlignmentProp
end

HorizontalAlignmentProp.descriptor = {
	name = "HorizontalAlignmentProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.HorizontalAlignmentProp",
}

v.HorizontalAlignmentProp = HorizontalAlignmentProp

typeRegistry.default:register(v.HorizontalAlignmentProp)

local HorizontalAlignmentProp_ConditionalOption = {}
HorizontalAlignmentProp_ConditionalOption.__index = HorizontalAlignmentProp_ConditionalOption

function HorizontalAlignmentProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, HorizontalAlignmentProp_ConditionalOption)
end

function HorizontalAlignmentProp_ConditionalOption:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.condition ~= nil then
		local buf = self.condition:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.varint)

			source, v2 = proto.writeVarInt(source, v2, v.HorizontalAlignment.toNumber(self.kind.value))
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HorizontalAlignmentProp_ConditionalOption.decode(buf: buffer)
	local horizontalAlignmentProp_ConditionalOption = HorizontalAlignmentProp_ConditionalOption.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 2 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				horizontalAlignmentProp_ConditionalOption.kind = {
					type = "literal",
					value = v.HorizontalAlignment.fromNumber(varIntI32) or varIntI32,
				}
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				horizontalAlignmentProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				horizontalAlignmentProp_ConditionalOption.kind = {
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

	return horizontalAlignmentProp_ConditionalOption
end

function HorizontalAlignmentProp_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			if typeof(self.kind.value) == "number" then
				v2.literal = self.kind.value
			else
				v2.literal = v.HorizontalAlignment.toNumber(self.kind.value)
			end
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function HorizontalAlignmentProp_ConditionalOption:jsonDecode()
	local horizontalAlignmentProp_ConditionalOption = HorizontalAlignmentProp_ConditionalOption.new()

	if self.condition ~= nil then
		horizontalAlignmentProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		horizontalAlignmentProp_ConditionalOption.kind = {
			type = "literal",
			value = if typeof(self.literal) == "number"
				then v.HorizontalAlignment.fromNumber(self.literal) or self.literal
				else v.HorizontalAlignment.fromName(self.literal) or self.literal,
		}
	end

	if self.binding_path ~= nil then
		horizontalAlignmentProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		horizontalAlignmentProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	return horizontalAlignmentProp_ConditionalOption
end

HorizontalAlignmentProp_ConditionalOption.descriptor = {
	name = "HorizontalAlignmentProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.HorizontalAlignmentProp_ConditionalOption = HorizontalAlignmentProp_ConditionalOption

typeRegistry.default:register(v.HorizontalAlignmentProp_ConditionalOption)

local HorizontalAlignmentProp_ConditionalOptions = {}
HorizontalAlignmentProp_ConditionalOptions.__index = HorizontalAlignmentProp_ConditionalOptions

function HorizontalAlignmentProp_ConditionalOptions.new(p)
	return setmetatable({
		option = if p == nil or p.option == nil then {} else p.option,
	}, HorizontalAlignmentProp_ConditionalOptions)
end

function HorizontalAlignmentProp_ConditionalOptions:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.option ~= nil and #self.option > 0 then
		for _, v3 in self.option do
			local buf = v3:encode()
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HorizontalAlignmentProp_ConditionalOptions.decode(buf: buffer)
	local horizontalAlignmentProp_ConditionalOptions = HorizontalAlignmentProp_ConditionalOptions.new()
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
					horizontalAlignmentProp_ConditionalOptions.option,
					v.HorizontalAlignmentProp_ConditionalOption.decode(buf2)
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

	return horizontalAlignmentProp_ConditionalOptions
end

function HorizontalAlignmentProp_ConditionalOptions:jsonEncode()
	local v2 = {}

	if self.option ~= nil and #self.option > 0 then
		local option = {}
		for _, v3 in self.option do
			table.insert(option, v3:jsonEncode())
		end
		v2.option = option
	end

	return v2
end

function HorizontalAlignmentProp_ConditionalOptions:jsonDecode()
	local horizontalAlignmentProp_ConditionalOptions = HorizontalAlignmentProp_ConditionalOptions.new()

	if self.option ~= nil then
		local option = {}
		for _, v2 in self.option do
			table.insert(option, v.HorizontalAlignmentProp_ConditionalOption.jsonDecode(v2))
		end

		horizontalAlignmentProp_ConditionalOptions.option = option
	end

	return horizontalAlignmentProp_ConditionalOptions
end

HorizontalAlignmentProp_ConditionalOptions.descriptor = {
	name = "HorizontalAlignmentProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.HorizontalAlignmentProp_ConditionalOptions = HorizontalAlignmentProp_ConditionalOptions

typeRegistry.default:register(v.HorizontalAlignmentProp_ConditionalOptions)

local SelectionBehaviorProp = {}
SelectionBehaviorProp.__index = SelectionBehaviorProp

function SelectionBehaviorProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, SelectionBehaviorProp)
end

function SelectionBehaviorProp:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)

			source, v2 = proto.writeVarInt(source, v2, v.SelectionBehavior.toNumber(self.kind.value))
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

function SelectionBehaviorProp.decode(buf: buffer)
	local selectionBehaviorProp = SelectionBehaviorProp.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				selectionBehaviorProp.kind = {
					type = "literal",
					value = v.SelectionBehavior.fromNumber(varIntI32) or varIntI32,
				}
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				selectionBehaviorProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				selectionBehaviorProp.kind = {
					type = "conditional",
					value = v.SelectionBehaviorProp_ConditionalOptions.decode(buf2),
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

	return selectionBehaviorProp
end

function SelectionBehaviorProp:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			if typeof(self.kind.value) == "number" then
				v2.literal = self.kind.value
			else
				v2.literal = v.SelectionBehavior.toNumber(self.kind.value)
			end
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		end
	end

	return v2
end

function SelectionBehaviorProp.jsonDecode(data)
	local selectionBehaviorProp = SelectionBehaviorProp.new()

	if data.literal ~= nil then
		selectionBehaviorProp.kind = {
			type = "literal",
			value = if typeof(data.literal) == "number"
				then v.SelectionBehavior.fromNumber(data.literal) or data.literal
				else v.SelectionBehavior.fromName(data.literal) or data.literal,
		}
	end

	if data.binding_path ~= nil then
		selectionBehaviorProp.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		selectionBehaviorProp.kind = { type = "binding_path", value = data.bindingPath }
	end

	if data.conditional ~= nil then
		selectionBehaviorProp.kind = {
			type = "conditional",
			value = v.SelectionBehaviorProp_ConditionalOptions.jsonDecode(data.conditional),
		}
	end

	return selectionBehaviorProp
end

SelectionBehaviorProp.descriptor = {
	name = "SelectionBehaviorProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.SelectionBehaviorProp",
}

v.SelectionBehaviorProp = SelectionBehaviorProp

typeRegistry.default:register(v.SelectionBehaviorProp)

local SelectionBehaviorProp_ConditionalOption = {}
SelectionBehaviorProp_ConditionalOption.__index = SelectionBehaviorProp_ConditionalOption

function SelectionBehaviorProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, SelectionBehaviorProp_ConditionalOption)
end

function SelectionBehaviorProp_ConditionalOption:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.condition ~= nil then
		local buf = self.condition:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.varint)

			source, v2 = proto.writeVarInt(source, v2, v.SelectionBehavior.toNumber(self.kind.value))
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function SelectionBehaviorProp_ConditionalOption.decode(buf: buffer)
	local selectionBehaviorProp_ConditionalOption = SelectionBehaviorProp_ConditionalOption.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 2 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				selectionBehaviorProp_ConditionalOption.kind = {
					type = "literal",
					value = v.SelectionBehavior.fromNumber(varIntI32) or varIntI32,
				}
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				selectionBehaviorProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				selectionBehaviorProp_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return selectionBehaviorProp_ConditionalOption
end

function SelectionBehaviorProp_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			if typeof(self.kind.value) == "number" then
				v2.literal = self.kind.value
			else
				v2.literal = v.SelectionBehavior.toNumber(self.kind.value)
			end
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function SelectionBehaviorProp_ConditionalOption:jsonDecode()
	local selectionBehaviorProp_ConditionalOption = SelectionBehaviorProp_ConditionalOption.new()

	if self.condition ~= nil then
		selectionBehaviorProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		selectionBehaviorProp_ConditionalOption.kind = {
			type = "literal",
			value = if typeof(self.literal) == "number"
				then v.SelectionBehavior.fromNumber(self.literal) or self.literal
				else v.SelectionBehavior.fromName(self.literal) or self.literal,
		}
	end

	if self.binding_path ~= nil then
		selectionBehaviorProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		selectionBehaviorProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	return selectionBehaviorProp_ConditionalOption
end

SelectionBehaviorProp_ConditionalOption.descriptor = {
	name = "SelectionBehaviorProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.SelectionBehaviorProp_ConditionalOption = SelectionBehaviorProp_ConditionalOption

typeRegistry.default:register(v.SelectionBehaviorProp_ConditionalOption)

local SelectionBehaviorProp_ConditionalOptions = {}
SelectionBehaviorProp_ConditionalOptions.__index = SelectionBehaviorProp_ConditionalOptions

function SelectionBehaviorProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, SelectionBehaviorProp_ConditionalOptions)
end

function SelectionBehaviorProp_ConditionalOptions:encode(): buffer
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

function SelectionBehaviorProp_ConditionalOptions.decode(buf: buffer)
	local selectionBehaviorProp_ConditionalOptions = SelectionBehaviorProp_ConditionalOptions.new()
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
					selectionBehaviorProp_ConditionalOptions.options,
					v.SelectionBehaviorProp_ConditionalOption.decode(buf2)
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

	return selectionBehaviorProp_ConditionalOptions
end

function SelectionBehaviorProp_ConditionalOptions:jsonEncode()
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

function SelectionBehaviorProp_ConditionalOptions:jsonDecode()
	local selectionBehaviorProp_ConditionalOptions = SelectionBehaviorProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.SelectionBehaviorProp_ConditionalOption.jsonDecode(option))
		end

		selectionBehaviorProp_ConditionalOptions.options = options
	end

	return selectionBehaviorProp_ConditionalOptions
end

SelectionBehaviorProp_ConditionalOptions.descriptor = {
	name = "SelectionBehaviorProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.SelectionBehaviorProp_ConditionalOptions = SelectionBehaviorProp_ConditionalOptions

typeRegistry.default:register(v.SelectionBehaviorProp_ConditionalOptions)

local KeyCodeProp = {}
KeyCodeProp.__index = KeyCodeProp

function KeyCodeProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, KeyCodeProp)
end

function KeyCodeProp:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)
			source, v2 = proto.writeVarInt(source, v2, v.KeyCode.toNumber(self.kind.value))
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

function KeyCodeProp.decode(buf: buffer)
	local keyCodeProp = KeyCodeProp.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				keyCodeProp.kind = {
					type = "literal",
					value = v.KeyCode.fromNumber(varIntI32) or varIntI32,
				}
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				keyCodeProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				keyCodeProp.kind = { type = "conditional", value = v.KeyCodeProp_ConditionalOptions.decode(buf2) }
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

	return keyCodeProp
end

function KeyCodeProp:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			if typeof(self.kind.value) == "number" then
				v2.literal = self.kind.value
			else
				v2.literal = v.KeyCode.toNumber(self.kind.value)
			end
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		end
	end

	return v2
end

function KeyCodeProp.jsonDecode(data)
	local keyCodeProp = KeyCodeProp.new()

	if data.literal ~= nil then
		keyCodeProp.kind = {
			type = "literal",
			value = if typeof(data.literal) == "number"
				then v.KeyCode.fromNumber(data.literal) or data.literal
				else v.KeyCode.fromName(data.literal) or data.literal,
		}
	end

	if data.binding_path ~= nil then
		keyCodeProp.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		keyCodeProp.kind = { type = "binding_path", value = data.bindingPath }
	end

	if data.conditional ~= nil then
		keyCodeProp.kind = {
			type = "conditional",
			value = v.KeyCodeProp_ConditionalOptions.jsonDecode(data.conditional),
		}
	end

	return keyCodeProp
end

KeyCodeProp.descriptor = {
	name = "KeyCodeProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.KeyCodeProp",
}

v.KeyCodeProp = KeyCodeProp

typeRegistry.default:register(v.KeyCodeProp)

local KeyCodeProp_ConditionalOption = {}
KeyCodeProp_ConditionalOption.__index = KeyCodeProp_ConditionalOption

function KeyCodeProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, KeyCodeProp_ConditionalOption)
end

function KeyCodeProp_ConditionalOption:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.condition ~= nil then
		local buf = self.condition:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.varint)
			source, v2 = proto.writeVarInt(source, v2, v.KeyCode.toNumber(self.kind.value))
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function KeyCodeProp_ConditionalOption.decode(buf: buffer)
	local keyCodeProp_ConditionalOption = KeyCodeProp_ConditionalOption.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 2 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				keyCodeProp_ConditionalOption.kind = {
					type = "literal",
					value = v.KeyCode.fromNumber(varIntI32) or varIntI32,
				}
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				keyCodeProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				keyCodeProp_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return keyCodeProp_ConditionalOption
end

function KeyCodeProp_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			if typeof(self.kind.value) == "number" then
				v2.literal = self.kind.value
			else
				v2.literal = v.KeyCode.toNumber(self.kind.value)
			end
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function KeyCodeProp_ConditionalOption:jsonDecode()
	local keyCodeProp_ConditionalOption = KeyCodeProp_ConditionalOption.new()

	if self.condition ~= nil then
		keyCodeProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		keyCodeProp_ConditionalOption.kind = {
			type = "literal",
			value = if typeof(self.literal) == "number"
				then v.KeyCode.fromNumber(self.literal) or self.literal
				else v.KeyCode.fromName(self.literal) or self.literal,
		}
	end

	if self.binding_path ~= nil then
		keyCodeProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		keyCodeProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	return keyCodeProp_ConditionalOption
end

KeyCodeProp_ConditionalOption.descriptor = {
	name = "KeyCodeProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.KeyCodeProp_ConditionalOption = KeyCodeProp_ConditionalOption

typeRegistry.default:register(v.KeyCodeProp_ConditionalOption)

local KeyCodeProp_ConditionalOptions = {}
KeyCodeProp_ConditionalOptions.__index = KeyCodeProp_ConditionalOptions

function KeyCodeProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, KeyCodeProp_ConditionalOptions)
end

function KeyCodeProp_ConditionalOptions:encode(): buffer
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

function KeyCodeProp_ConditionalOptions.decode(buf: buffer)
	local keyCodeProp_ConditionalOptions = KeyCodeProp_ConditionalOptions.new()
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
				table.insert(keyCodeProp_ConditionalOptions.options, v.KeyCodeProp_ConditionalOption.decode(buf2))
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

	return keyCodeProp_ConditionalOptions
end

function KeyCodeProp_ConditionalOptions:jsonEncode()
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

function KeyCodeProp_ConditionalOptions:jsonDecode()
	local keyCodeProp_ConditionalOptions = KeyCodeProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.KeyCodeProp_ConditionalOption.jsonDecode(option))
		end

		keyCodeProp_ConditionalOptions.options = options
	end

	return keyCodeProp_ConditionalOptions
end

KeyCodeProp_ConditionalOptions.descriptor = {
	name = "KeyCodeProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.KeyCodeProp_ConditionalOptions = KeyCodeProp_ConditionalOptions

typeRegistry.default:register(v.KeyCodeProp_ConditionalOptions)

local VerticalAlignmentProp = {}
VerticalAlignmentProp.__index = VerticalAlignmentProp

function VerticalAlignmentProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, VerticalAlignmentProp)
end

function VerticalAlignmentProp:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)

			source, v2 = proto.writeVarInt(source, v2, v.VerticalAlignment.toNumber(self.kind.value))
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

function VerticalAlignmentProp.decode(buf: buffer)
	local verticalAlignmentProp = VerticalAlignmentProp.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				verticalAlignmentProp.kind = {
					type = "literal",
					value = v.VerticalAlignment.fromNumber(varIntI32) or varIntI32,
				}
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				verticalAlignmentProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				verticalAlignmentProp.kind = {
					type = "conditional",
					value = v.VerticalAlignmentProp_ConditionalOptions.decode(buf2),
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

	return verticalAlignmentProp
end

function VerticalAlignmentProp:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			if typeof(self.kind.value) == "number" then
				v2.literal = self.kind.value
			else
				v2.literal = v.VerticalAlignment.toNumber(self.kind.value)
			end
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		end
	end

	return v2
end

function VerticalAlignmentProp.jsonDecode(data)
	local verticalAlignmentProp = VerticalAlignmentProp.new()

	if data.literal ~= nil then
		verticalAlignmentProp.kind = {
			type = "literal",
			value = if typeof(data.literal) == "number"
				then v.VerticalAlignment.fromNumber(data.literal) or data.literal
				else v.VerticalAlignment.fromName(data.literal) or data.literal,
		}
	end

	if data.binding_path ~= nil then
		verticalAlignmentProp.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		verticalAlignmentProp.kind = { type = "binding_path", value = data.bindingPath }
	end

	if data.conditional ~= nil then
		verticalAlignmentProp.kind = {
			type = "conditional",
			value = v.VerticalAlignmentProp_ConditionalOptions.jsonDecode(data.conditional),
		}
	end

	return verticalAlignmentProp
end

VerticalAlignmentProp.descriptor = {
	name = "VerticalAlignmentProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.VerticalAlignmentProp",
}

v.VerticalAlignmentProp = VerticalAlignmentProp

typeRegistry.default:register(v.VerticalAlignmentProp)

local VerticalAlignmentProp_ConditionalOption = {}
VerticalAlignmentProp_ConditionalOption.__index = VerticalAlignmentProp_ConditionalOption

function VerticalAlignmentProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, VerticalAlignmentProp_ConditionalOption)
end

function VerticalAlignmentProp_ConditionalOption:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.condition ~= nil then
		local buf = self.condition:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.varint)

			source, v2 = proto.writeVarInt(source, v2, v.VerticalAlignment.toNumber(self.kind.value))
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function VerticalAlignmentProp_ConditionalOption.decode(buf: buffer)
	local verticalAlignmentProp_ConditionalOption = VerticalAlignmentProp_ConditionalOption.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 2 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				verticalAlignmentProp_ConditionalOption.kind = {
					type = "literal",
					value = v.VerticalAlignment.fromNumber(varIntI32) or varIntI32,
				}
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				verticalAlignmentProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				verticalAlignmentProp_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return verticalAlignmentProp_ConditionalOption
end

function VerticalAlignmentProp_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			if typeof(self.kind.value) == "number" then
				v2.literal = self.kind.value
			else
				v2.literal = v.VerticalAlignment.toNumber(self.kind.value)
			end
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function VerticalAlignmentProp_ConditionalOption:jsonDecode()
	local verticalAlignmentProp_ConditionalOption = VerticalAlignmentProp_ConditionalOption.new()

	if self.condition ~= nil then
		verticalAlignmentProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		verticalAlignmentProp_ConditionalOption.kind = {
			type = "literal",
			value = if typeof(self.literal) == "number"
				then v.VerticalAlignment.fromNumber(self.literal) or self.literal
				else v.VerticalAlignment.fromName(self.literal) or self.literal,
		}
	end

	if self.binding_path ~= nil then
		verticalAlignmentProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		verticalAlignmentProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	return verticalAlignmentProp_ConditionalOption
end

VerticalAlignmentProp_ConditionalOption.descriptor = {
	name = "VerticalAlignmentProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.VerticalAlignmentProp_ConditionalOption = VerticalAlignmentProp_ConditionalOption

typeRegistry.default:register(v.VerticalAlignmentProp_ConditionalOption)

local VerticalAlignmentProp_ConditionalOptions = {}
VerticalAlignmentProp_ConditionalOptions.__index = VerticalAlignmentProp_ConditionalOptions

function VerticalAlignmentProp_ConditionalOptions.new(p)
	return setmetatable({
		option = if p == nil or p.option == nil then {} else p.option,
	}, VerticalAlignmentProp_ConditionalOptions)
end

function VerticalAlignmentProp_ConditionalOptions:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.option ~= nil and #self.option > 0 then
		for _, v3 in self.option do
			local buf = v3:encode()
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function VerticalAlignmentProp_ConditionalOptions.decode(buf: buffer)
	local verticalAlignmentProp_ConditionalOptions = VerticalAlignmentProp_ConditionalOptions.new()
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
					verticalAlignmentProp_ConditionalOptions.option,
					v.VerticalAlignmentProp_ConditionalOption.decode(buf2)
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

	return verticalAlignmentProp_ConditionalOptions
end

function VerticalAlignmentProp_ConditionalOptions:jsonEncode()
	local v2 = {}

	if self.option ~= nil and #self.option > 0 then
		local option = {}
		for _, v3 in self.option do
			table.insert(option, v3:jsonEncode())
		end
		v2.option = option
	end

	return v2
end

function VerticalAlignmentProp_ConditionalOptions:jsonDecode()
	local verticalAlignmentProp_ConditionalOptions = VerticalAlignmentProp_ConditionalOptions.new()

	if self.option ~= nil then
		local option = {}
		for _, v2 in self.option do
			table.insert(option, v.VerticalAlignmentProp_ConditionalOption.jsonDecode(v2))
		end

		verticalAlignmentProp_ConditionalOptions.option = option
	end

	return verticalAlignmentProp_ConditionalOptions
end

VerticalAlignmentProp_ConditionalOptions.descriptor = {
	name = "VerticalAlignmentProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.VerticalAlignmentProp_ConditionalOptions = VerticalAlignmentProp_ConditionalOptions

typeRegistry.default:register(v.VerticalAlignmentProp_ConditionalOptions)

v.AutomaticSize = {
	fromNumber = function(value: number): string?
		if value == 0 then
			return "AUTOMATIC_SIZE_INVALID"
		elseif value == 1 then
			return "AUTOMATIC_SIZE_NONE"
		elseif value == 2 then
			return "AUTOMATIC_SIZE_X"
		elseif value == 3 then
			return "AUTOMATIC_SIZE_Y"
		elseif value == 4 then
			return "AUTOMATIC_SIZE_XY"
		end
		return nil
	end,

	toNumber = function(kind: string)
		if kind == "AUTOMATIC_SIZE_INVALID" then
			return 0
		elseif kind == "AUTOMATIC_SIZE_NONE" then
			return 1
		elseif kind == "AUTOMATIC_SIZE_X" then
			return 2
		elseif kind == "AUTOMATIC_SIZE_Y" then
			return 3
		elseif kind == "AUTOMATIC_SIZE_XY" then
			return 4
		end
		return kind
	end,

	fromName = function(literal: string): string?
		if literal == "AUTOMATIC_SIZE_INVALID" then
			return "AUTOMATIC_SIZE_INVALID"
		elseif literal == "AUTOMATIC_SIZE_NONE" then
			return "AUTOMATIC_SIZE_NONE"
		elseif literal == "AUTOMATIC_SIZE_X" then
			return "AUTOMATIC_SIZE_X"
		elseif literal == "AUTOMATIC_SIZE_Y" then
			return "AUTOMATIC_SIZE_Y"
		elseif literal == "AUTOMATIC_SIZE_XY" then
			return "AUTOMATIC_SIZE_XY"
		end
		return nil
	end,
}

v.TextTruncate = {
	fromNumber = function(value: number): string?
		if value == 0 then
			return "TEXT_TRUNCATE_INVALID"
		elseif value == 1 then
			return "TEXT_TRUNCATE_NONE"
		elseif value == 2 then
			return "TEXT_TRUNCATE_AT_END"
		elseif value == 3 then
			return "TEXT_TRUNCATE_SPLIT_WORD"
		end
		return nil
	end,

	toNumber = function(kind: string)
		if kind == "TEXT_TRUNCATE_INVALID" then
			return 0
		elseif kind == "TEXT_TRUNCATE_NONE" then
			return 1
		elseif kind == "TEXT_TRUNCATE_AT_END" then
			return 2
		elseif kind == "TEXT_TRUNCATE_SPLIT_WORD" then
			return 3
		end
		return kind
	end,

	fromName = function(literal: string): string?
		if literal == "TEXT_TRUNCATE_INVALID" then
			return "TEXT_TRUNCATE_INVALID"
		elseif literal == "TEXT_TRUNCATE_NONE" then
			return "TEXT_TRUNCATE_NONE"
		elseif literal == "TEXT_TRUNCATE_AT_END" then
			return "TEXT_TRUNCATE_AT_END"
		elseif literal == "TEXT_TRUNCATE_SPLIT_WORD" then
			return "TEXT_TRUNCATE_SPLIT_WORD"
		end
		return nil
	end,
}

v.TextXAlignment = {
	fromNumber = function(value: number): string?
		if value == 0 then
			return "TEXT_X_ALIGNMENT_INVALID"
		elseif value == 1 then
			return "TEXT_X_ALIGNMENT_LEFT"
		elseif value == 2 then
			return "TEXT_X_ALIGNMENT_CENTER"
		elseif value == 3 then
			return "TEXT_X_ALIGNMENT_RIGHT"
		end
		return nil
	end,

	toNumber = function(kind: string)
		if kind == "TEXT_X_ALIGNMENT_INVALID" then
			return 0
		elseif kind == "TEXT_X_ALIGNMENT_LEFT" then
			return 1
		elseif kind == "TEXT_X_ALIGNMENT_CENTER" then
			return 2
		elseif kind == "TEXT_X_ALIGNMENT_RIGHT" then
			return 3
		end
		return kind
	end,

	fromName = function(literal: string): string?
		if literal == "TEXT_X_ALIGNMENT_INVALID" then
			return "TEXT_X_ALIGNMENT_INVALID"
		elseif literal == "TEXT_X_ALIGNMENT_LEFT" then
			return "TEXT_X_ALIGNMENT_LEFT"
		elseif literal == "TEXT_X_ALIGNMENT_CENTER" then
			return "TEXT_X_ALIGNMENT_CENTER"
		elseif literal == "TEXT_X_ALIGNMENT_RIGHT" then
			return "TEXT_X_ALIGNMENT_RIGHT"
		end
		return nil
	end,
}

v.TextYAlignment = {
	fromNumber = function(value: number): string?
		if value == 0 then
			return "TEXT_Y_ALIGNMENT_INVALID"
		elseif value == 1 then
			return "TEXT_Y_ALIGNMENT_TOP"
		elseif value == 2 then
			return "TEXT_Y_ALIGNMENT_CENTER"
		elseif value == 3 then
			return "TEXT_Y_ALIGNMENT_BOTTOM"
		end
		return nil
	end,

	toNumber = function(kind: string)
		if kind == "TEXT_Y_ALIGNMENT_INVALID" then
			return 0
		elseif kind == "TEXT_Y_ALIGNMENT_TOP" then
			return 1
		elseif kind == "TEXT_Y_ALIGNMENT_CENTER" then
			return 2
		elseif kind == "TEXT_Y_ALIGNMENT_BOTTOM" then
			return 3
		end
		return kind
	end,

	fromName = function(literal: string): string?
		if literal == "TEXT_Y_ALIGNMENT_INVALID" then
			return "TEXT_Y_ALIGNMENT_INVALID"
		elseif literal == "TEXT_Y_ALIGNMENT_TOP" then
			return "TEXT_Y_ALIGNMENT_TOP"
		elseif literal == "TEXT_Y_ALIGNMENT_CENTER" then
			return "TEXT_Y_ALIGNMENT_CENTER"
		elseif literal == "TEXT_Y_ALIGNMENT_BOTTOM" then
			return "TEXT_Y_ALIGNMENT_BOTTOM"
		end
		return nil
	end,
}

v.UIFlexMode = {
	fromNumber = function(value: number): string?
		if value == 0 then
			return "UI_FLEX_MODE_INVALID"
		elseif value == 1 then
			return "UI_FLEX_MODE_NONE"
		elseif value == 2 then
			return "UI_FLEX_MODE_GROW"
		elseif value == 3 then
			return "UI_FLEX_MODE_SHRINK"
		elseif value == 4 then
			return "UI_FLEX_MODE_FILL"
		elseif value == 5 then
			return "UI_FLEX_MODE_CUSTOM"
		end
		return nil
	end,

	toNumber = function(kind: string)
		if kind == "UI_FLEX_MODE_INVALID" then
			return 0
		elseif kind == "UI_FLEX_MODE_NONE" then
			return 1
		elseif kind == "UI_FLEX_MODE_GROW" then
			return 2
		elseif kind == "UI_FLEX_MODE_SHRINK" then
			return 3
		elseif kind == "UI_FLEX_MODE_FILL" then
			return 4
		elseif kind == "UI_FLEX_MODE_CUSTOM" then
			return 5
		end
		return kind
	end,

	fromName = function(literal: string): string?
		if literal == "UI_FLEX_MODE_INVALID" then
			return "UI_FLEX_MODE_INVALID"
		elseif literal == "UI_FLEX_MODE_NONE" then
			return "UI_FLEX_MODE_NONE"
		elseif literal == "UI_FLEX_MODE_GROW" then
			return "UI_FLEX_MODE_GROW"
		elseif literal == "UI_FLEX_MODE_SHRINK" then
			return "UI_FLEX_MODE_SHRINK"
		elseif literal == "UI_FLEX_MODE_FILL" then
			return "UI_FLEX_MODE_FILL"
		elseif literal == "UI_FLEX_MODE_CUSTOM" then
			return "UI_FLEX_MODE_CUSTOM"
		end
		return nil
	end,
}

v.ScaleType = {
	fromNumber = function(value: number): string?
		if value == 0 then
			return "SCALE_TYPE_INVALID"
		elseif value == 1 then
			return "SCALE_TYPE_STRETCH"
		elseif value == 2 then
			return "SCALE_TYPE_SLICE"
		elseif value == 3 then
			return "SCALE_TYPE_TILE"
		elseif value == 4 then
			return "SCALE_TYPE_FIT"
		elseif value == 5 then
			return "SCALE_TYPE_CROP"
		end
		return nil
	end,

	toNumber = function(kind: string)
		if kind == "SCALE_TYPE_INVALID" then
			return 0
		elseif kind == "SCALE_TYPE_STRETCH" then
			return 1
		elseif kind == "SCALE_TYPE_SLICE" then
			return 2
		elseif kind == "SCALE_TYPE_TILE" then
			return 3
		elseif kind == "SCALE_TYPE_FIT" then
			return 4
		elseif kind == "SCALE_TYPE_CROP" then
			return 5
		end
		return kind
	end,

	fromName = function(literal: string): string?
		if literal == "SCALE_TYPE_INVALID" then
			return "SCALE_TYPE_INVALID"
		elseif literal == "SCALE_TYPE_STRETCH" then
			return "SCALE_TYPE_STRETCH"
		elseif literal == "SCALE_TYPE_SLICE" then
			return "SCALE_TYPE_SLICE"
		elseif literal == "SCALE_TYPE_TILE" then
			return "SCALE_TYPE_TILE"
		elseif literal == "SCALE_TYPE_FIT" then
			return "SCALE_TYPE_FIT"
		elseif literal == "SCALE_TYPE_CROP" then
			return "SCALE_TYPE_CROP"
		end
		return nil
	end,
}

v.ResamplerMode = {
	fromNumber = function(value: number): string?
		if value == 0 then
			return "RESAMPLER_MODE_INVALID"
		elseif value == 1 then
			return "RESAMPLER_MODE_DEFAULT"
		elseif value == 2 then
			return "RESAMPLER_MODE_PIXELATED"
		end
		return nil
	end,

	toNumber = function(kind: string)
		if kind == "RESAMPLER_MODE_INVALID" then
			return 0
		elseif kind == "RESAMPLER_MODE_DEFAULT" then
			return 1
		elseif kind == "RESAMPLER_MODE_PIXELATED" then
			return 2
		end
		return kind
	end,

	fromName = function(literal: string): string?
		if literal == "RESAMPLER_MODE_INVALID" then
			return "RESAMPLER_MODE_INVALID"
		elseif literal == "RESAMPLER_MODE_DEFAULT" then
			return "RESAMPLER_MODE_DEFAULT"
		elseif literal == "RESAMPLER_MODE_PIXELATED" then
			return "RESAMPLER_MODE_PIXELATED"
		end
		return nil
	end,
}

v.SizeConstraint = {
	fromNumber = function(value: number): string?
		if value == 0 then
			return "SIZE_CONSTRAINT_INVALID"
		elseif value == 1 then
			return "SIZE_CONSTRAINT_RELATIVE_XY"
		elseif value == 2 then
			return "SIZE_CONSTRAINT_RELATIVE_XX"
		elseif value == 3 then
			return "SIZE_CONSTRAINT_RELATIVE_YY"
		end
		return nil
	end,

	toNumber = function(kind: string)
		if kind == "SIZE_CONSTRAINT_INVALID" then
			return 0
		elseif kind == "SIZE_CONSTRAINT_RELATIVE_XY" then
			return 1
		elseif kind == "SIZE_CONSTRAINT_RELATIVE_XX" then
			return 2
		elseif kind == "SIZE_CONSTRAINT_RELATIVE_YY" then
			return 3
		end
		return kind
	end,

	fromName = function(literal: string): string?
		if literal == "SIZE_CONSTRAINT_INVALID" then
			return "SIZE_CONSTRAINT_INVALID"
		elseif literal == "SIZE_CONSTRAINT_RELATIVE_XY" then
			return "SIZE_CONSTRAINT_RELATIVE_XY"
		elseif literal == "SIZE_CONSTRAINT_RELATIVE_XX" then
			return "SIZE_CONSTRAINT_RELATIVE_XX"
		elseif literal == "SIZE_CONSTRAINT_RELATIVE_YY" then
			return "SIZE_CONSTRAINT_RELATIVE_YY"
		end
		return nil
	end,
}

v.HorizontalAlignment = {
	fromNumber = function(value: number): string?
		if value == 0 then
			return "HORIZONTAL_ALIGNMENT_INVALID"
		elseif value == 1 then
			return "HORIZONTAL_ALIGNMENT_LEFT"
		elseif value == 2 then
			return "HORIZONTAL_ALIGNMENT_CENTER"
		elseif value == 3 then
			return "HORIZONTAL_ALIGNMENT_RIGHT"
		end
		return nil
	end,

	toNumber = function(kind: string)
		if kind == "HORIZONTAL_ALIGNMENT_INVALID" then
			return 0
		elseif kind == "HORIZONTAL_ALIGNMENT_LEFT" then
			return 1
		elseif kind == "HORIZONTAL_ALIGNMENT_CENTER" then
			return 2
		elseif kind == "HORIZONTAL_ALIGNMENT_RIGHT" then
			return 3
		end
		return kind
	end,

	fromName = function(literal: string): string?
		if literal == "HORIZONTAL_ALIGNMENT_INVALID" then
			return "HORIZONTAL_ALIGNMENT_INVALID"
		elseif literal == "HORIZONTAL_ALIGNMENT_LEFT" then
			return "HORIZONTAL_ALIGNMENT_LEFT"
		elseif literal == "HORIZONTAL_ALIGNMENT_CENTER" then
			return "HORIZONTAL_ALIGNMENT_CENTER"
		elseif literal == "HORIZONTAL_ALIGNMENT_RIGHT" then
			return "HORIZONTAL_ALIGNMENT_RIGHT"
		end
		return nil
	end,
}

v.VerticalAlignment = {
	fromNumber = function(value: number): string?
		if value == 0 then
			return "VERTICAL_ALIGNMENT_INVALID"
		elseif value == 1 then
			return "VERTICAL_ALIGNMENT_TOP"
		elseif value == 2 then
			return "VERTICAL_ALIGNMENT_CENTER"
		elseif value == 3 then
			return "VERTICAL_ALIGNMENT_BOTTOM"
		end
		return nil
	end,

	toNumber = function(kind: string)
		if kind == "VERTICAL_ALIGNMENT_INVALID" then
			return 0
		elseif kind == "VERTICAL_ALIGNMENT_TOP" then
			return 1
		elseif kind == "VERTICAL_ALIGNMENT_CENTER" then
			return 2
		elseif kind == "VERTICAL_ALIGNMENT_BOTTOM" then
			return 3
		end
		return kind
	end,

	fromName = function(literal: string): string?
		if literal == "VERTICAL_ALIGNMENT_INVALID" then
			return "VERTICAL_ALIGNMENT_INVALID"
		elseif literal == "VERTICAL_ALIGNMENT_TOP" then
			return "VERTICAL_ALIGNMENT_TOP"
		elseif literal == "VERTICAL_ALIGNMENT_CENTER" then
			return "VERTICAL_ALIGNMENT_CENTER"
		elseif literal == "VERTICAL_ALIGNMENT_BOTTOM" then
			return "VERTICAL_ALIGNMENT_BOTTOM"
		end
		return nil
	end,
}

v.SelectionBehavior = {
	fromNumber = function(value: number): string?
		if value == 0 then
			return "SELECTION_BEHAVIOR_INVALID"
		elseif value == 1 then
			return "SELECTION_BEHAVIOR_ESCAPE"
		elseif value == 2 then
			return "SELECTION_BEHAVIOR_STOP"
		end
		return nil
	end,

	toNumber = function(kind: string)
		if kind == "SELECTION_BEHAVIOR_INVALID" then
			return 0
		elseif kind == "SELECTION_BEHAVIOR_ESCAPE" then
			return 1
		elseif kind == "SELECTION_BEHAVIOR_STOP" then
			return 2
		end
		return kind
	end,

	fromName = function(literal: string): string?
		if literal == "SELECTION_BEHAVIOR_INVALID" then
			return "SELECTION_BEHAVIOR_INVALID"
		elseif literal == "SELECTION_BEHAVIOR_ESCAPE" then
			return "SELECTION_BEHAVIOR_ESCAPE"
		elseif literal == "SELECTION_BEHAVIOR_STOP" then
			return "SELECTION_BEHAVIOR_STOP"
		end
		return nil
	end,
}

v.KeyCode = {
	fromNumber = function(value: number): string?
		if value == 0 then
			return "KEY_CODE_INVALID"
		elseif value == 1 then
			return "KEY_CODE_BUTTON_A"
		elseif value == 2 then
			return "KEY_CODE_BUTTON_B"
		elseif value == 3 then
			return "KEY_CODE_BUTTON_X"
		elseif value == 4 then
			return "KEY_CODE_BUTTON_Y"
		elseif value == 5 then
			return "KEY_CODE_BUTTON_L1"
		elseif value == 6 then
			return "KEY_CODE_BUTTON_R1"
		elseif value == 7 then
			return "KEY_CODE_BUTTON_L2"
		elseif value == 8 then
			return "KEY_CODE_BUTTON_R2"
		elseif value == 9 then
			return "KEY_CODE_BUTTON_L3"
		elseif value == 10 then
			return "KEY_CODE_BUTTON_R3"
		end
		return nil
	end,

	toNumber = function(kind: string)
		if kind == "KEY_CODE_INVALID" then
			return 0
		elseif kind == "KEY_CODE_BUTTON_A" then
			return 1
		elseif kind == "KEY_CODE_BUTTON_B" then
			return 2
		elseif kind == "KEY_CODE_BUTTON_X" then
			return 3
		elseif kind == "KEY_CODE_BUTTON_Y" then
			return 4
		elseif kind == "KEY_CODE_BUTTON_L1" then
			return 5
		elseif kind == "KEY_CODE_BUTTON_R1" then
			return 6
		elseif kind == "KEY_CODE_BUTTON_L2" then
			return 7
		elseif kind == "KEY_CODE_BUTTON_R2" then
			return 8
		elseif kind == "KEY_CODE_BUTTON_L3" then
			return 9
		elseif kind == "KEY_CODE_BUTTON_R3" then
			return 10
		end
		return kind
	end,

	fromName = function(literal: string): string?
		if literal == "KEY_CODE_INVALID" then
			return "KEY_CODE_INVALID"
		elseif literal == "KEY_CODE_BUTTON_A" then
			return "KEY_CODE_BUTTON_A"
		elseif literal == "KEY_CODE_BUTTON_B" then
			return "KEY_CODE_BUTTON_B"
		elseif literal == "KEY_CODE_BUTTON_X" then
			return "KEY_CODE_BUTTON_X"
		elseif literal == "KEY_CODE_BUTTON_Y" then
			return "KEY_CODE_BUTTON_Y"
		elseif literal == "KEY_CODE_BUTTON_L1" then
			return "KEY_CODE_BUTTON_L1"
		elseif literal == "KEY_CODE_BUTTON_R1" then
			return "KEY_CODE_BUTTON_R1"
		elseif literal == "KEY_CODE_BUTTON_L2" then
			return "KEY_CODE_BUTTON_L2"
		elseif literal == "KEY_CODE_BUTTON_R2" then
			return "KEY_CODE_BUTTON_R2"
		elseif literal == "KEY_CODE_BUTTON_L3" then
			return "KEY_CODE_BUTTON_L3"
		elseif literal == "KEY_CODE_BUTTON_R3" then
			return "KEY_CODE_BUTTON_R3"
		end
		return nil
	end,
}

return {
	AutomaticSizeProp = v.AutomaticSizeProp,
	AutomaticSizeProp_ConditionalOption = v.AutomaticSizeProp_ConditionalOption,
	AutomaticSizeProp_ConditionalOptions = v.AutomaticSizeProp_ConditionalOptions,
	TextTruncateProp = v.TextTruncateProp,
	TextTruncateProp_ConditionalOption = v.TextTruncateProp_ConditionalOption,
	TextTruncateProp_ConditionalOptions = v.TextTruncateProp_ConditionalOptions,
	TextXAlignmentProp = v.TextXAlignmentProp,
	TextXAlignmentProp_ConditionalOption = v.TextXAlignmentProp_ConditionalOption,
	TextXAlignmentProp_ConditionalOptions = v.TextXAlignmentProp_ConditionalOptions,
	TextYAlignmentProp = v.TextYAlignmentProp,
	TextYAlignmentProp_ConditionalOption = v.TextYAlignmentProp_ConditionalOption,
	TextYAlignmentProp_ConditionalOptions = v.TextYAlignmentProp_ConditionalOptions,
	UIFlexModeProp = v.UIFlexModeProp,
	UIFlexModeProp_ConditionalOption = v.UIFlexModeProp_ConditionalOption,
	UIFlexModeProp_ConditionalOptions = v.UIFlexModeProp_ConditionalOptions,
	ScaleTypeProp = v.ScaleTypeProp,
	ScaleTypeProp_ConditionalOption = v.ScaleTypeProp_ConditionalOption,
	ScaleTypeProp_ConditionalOptions = v.ScaleTypeProp_ConditionalOptions,
	ResamplerModeProp = v.ResamplerModeProp,
	ResamplerModeProp_ConditionalOption = v.ResamplerModeProp_ConditionalOption,
	ResamplerModeProp_ConditionalOptions = v.ResamplerModeProp_ConditionalOptions,
	SizeConstraintProp = v.SizeConstraintProp,
	SizeConstraintProp_ConditionalOption = v.SizeConstraintProp_ConditionalOption,
	SizeConstraintProp_ConditionalOptions = v.SizeConstraintProp_ConditionalOptions,
	HorizontalAlignmentProp = v.HorizontalAlignmentProp,
	HorizontalAlignmentProp_ConditionalOption = v.HorizontalAlignmentProp_ConditionalOption,
	HorizontalAlignmentProp_ConditionalOptions = v.HorizontalAlignmentProp_ConditionalOptions,
	SelectionBehaviorProp = v.SelectionBehaviorProp,
	SelectionBehaviorProp_ConditionalOption = v.SelectionBehaviorProp_ConditionalOption,
	SelectionBehaviorProp_ConditionalOptions = v.SelectionBehaviorProp_ConditionalOptions,
	KeyCodeProp = v.KeyCodeProp,
	KeyCodeProp_ConditionalOption = v.KeyCodeProp_ConditionalOption,
	KeyCodeProp_ConditionalOptions = v.KeyCodeProp_ConditionalOptions,
	VerticalAlignmentProp = v.VerticalAlignmentProp,
	VerticalAlignmentProp_ConditionalOption = v.VerticalAlignmentProp_ConditionalOption,
	VerticalAlignmentProp_ConditionalOptions = v.VerticalAlignmentProp_ConditionalOptions,
	AutomaticSize = v.AutomaticSize,
	TextTruncate = v.TextTruncate,
	TextXAlignment = v.TextXAlignment,
	TextYAlignment = v.TextYAlignment,
	UIFlexMode = v.UIFlexMode,
	ScaleType = v.ScaleType,
	ResamplerMode = v.ResamplerMode,
	SizeConstraint = v.SizeConstraint,
	HorizontalAlignment = v.HorizontalAlignment,
	VerticalAlignment = v.VerticalAlignment,
	SelectionBehavior = v.SelectionBehavior,
	KeyCode = v.KeyCode,
}