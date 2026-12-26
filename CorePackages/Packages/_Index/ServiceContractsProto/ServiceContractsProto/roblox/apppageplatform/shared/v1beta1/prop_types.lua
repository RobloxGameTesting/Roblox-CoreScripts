local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local struct = require(script.Parent.Parent.Parent.Parent.Parent.google.protobuf.struct)
local hydration_data_spec = require(script.Parent.hydration_data_spec)
local prop_condition = require(script.Parent.prop_condition)

local TranslationRef = {}
TranslationRef.__index = TranslationRef

function TranslationRef.new(data)
	return setmetatable({
		namespace = (data == nil or data.namespace == nil) and "" or data.namespace,
		key = (data == nil or data.key == nil) and "" or data.key,
		map_key = (data == nil or data.map_key == nil) and "" or data.map_key,
	}, TranslationRef)
end

function TranslationRef:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.namespace ~= nil and self.namespace ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.namespace)
	end

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.map_key ~= nil and self.map_key ~= "" then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.map_key)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function TranslationRef.decode(buf: buffer)
	local translationRef = TranslationRef.new()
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
				translationRef.namespace = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				translationRef.key = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				translationRef.map_key = buffer.tostring(buf2)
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

	return translationRef
end

function TranslationRef:jsonEncode()
	local v2 = {}

	if self.namespace ~= nil and self.namespace ~= "" then
		v2.namespace = self.namespace
	end

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.map_key ~= nil and self.map_key ~= "" then
		v2.mapKey = self.map_key
	end

	return v2
end

function TranslationRef:jsonDecode()
	local translationRef = TranslationRef.new()

	if self.namespace ~= nil then
		translationRef.namespace = self.namespace
	end

	if self.key ~= nil then
		translationRef.key = self.key
	end

	if self.map_key ~= nil then
		translationRef.map_key = self.map_key
	end

	if self.mapKey ~= nil then
		translationRef.map_key = self.mapKey
	end

	return translationRef
end

TranslationRef.descriptor = {
	name = "TranslationRef",
	fullName = "roblox.apppageplatform.shared.v1beta1.TranslationRef",
}

v.TranslationRef = TranslationRef

typeRegistry.default:register(v.TranslationRef)

local StringFormat = {}
StringFormat.__index = StringFormat

function StringFormat.new(data)
	return setmetatable({
		str = (data == nil or data.str == nil) and "" or data.str,
		args = if data == nil or data.args == nil then {} else data.args,
		translation = if data == nil or data.translation == nil then nil else data.translation,
	}, StringFormat)
end

function StringFormat:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.str ~= nil and self.str ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.str)
	end

	if self.args ~= nil and next(self.args) ~= nil then
		for k, arg in self.args do
			local buf = buffer.create(0)

			local v3, v4 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeString(v3, v4, k)
			local argBuf = arg:encode()
			v3, v4 = proto.writeTag(v3, v4, 2, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeBuffer(v3, v4, argBuf, buffer.len(argBuf))
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v3, v4)
		end
	end

	if self.translation ~= nil then
		local buf = self.translation:encode()
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function StringFormat.decode(buf: buffer)
	local stringFormat = StringFormat.new()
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
				stringFormat.str = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.StringFormat_ArgsEntry.decode(buf2)

				local stringFormat_FormatArg = v.StringFormat_FormatArg.new()

				stringFormat.args[decoded.key or ""] = decoded.value or stringFormat_FormatArg
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				stringFormat.translation = v.TranslationRef.decode(buf2)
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

	return stringFormat
end

function StringFormat:jsonEncode()
	local v2 = {}

	if self.str ~= nil and self.str ~= "" then
		v2.str = self.str
	end

	if self.args ~= nil and next(self.args) ~= nil then
		local args = {}
		for k, arg in self.args do
			args[k] = arg:jsonEncode()
		end
		v2.args = args
	end

	if self.translation ~= nil then
		v2.translation = self.translation:jsonEncode()
	end

	return v2
end

function StringFormat:jsonDecode()
	local stringFormat = StringFormat.new()

	if self.str ~= nil then
		stringFormat.str = self.str
	end

	if self.args ~= nil then
		local args = {}
		for k, arg in self.args do
			args[k] = v.StringFormat_FormatArg.jsonDecode(arg)
		end

		stringFormat.args = args
	end

	if self.translation ~= nil then
		stringFormat.translation = v.TranslationRef.jsonDecode(self.translation)
	end

	return stringFormat
end

StringFormat.descriptor = {
	name = "StringFormat",
	fullName = "roblox.apppageplatform.shared.v1beta1.StringFormat",
}

v.StringFormat = StringFormat

typeRegistry.default:register(v.StringFormat)

local StringFormat_FormatArg = {}
StringFormat_FormatArg.__index = StringFormat_FormatArg

function StringFormat_FormatArg.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
		formatter = if p == nil or p.formatter == nil then nil else p.formatter,
	}, StringFormat_FormatArg)
end

function StringFormat_FormatArg:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	if self.formatter ~= nil then
		local buf = self.formatter:encode()
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function StringFormat_FormatArg.decode(buf: buffer)
	local stringFormat_FormatArg = StringFormat_FormatArg.new()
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
				stringFormat_FormatArg.kind = { type = "literal", value = buffer.tostring(buf2) }
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				stringFormat_FormatArg.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				stringFormat_FormatArg.formatter = v.StringFormat_FormatArg_Formatter.decode(buf2)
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

	return stringFormat_FormatArg
end

function StringFormat_FormatArg:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	if self.formatter ~= nil then
		v2.formatter = self.formatter:jsonEncode()
	end

	return v2
end

function StringFormat_FormatArg:jsonDecode()
	local stringFormat_FormatArg = StringFormat_FormatArg.new()

	if self.literal ~= nil then
		stringFormat_FormatArg.kind = { type = "literal", value = self.literal }
	end

	if self.binding_path ~= nil then
		stringFormat_FormatArg.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		stringFormat_FormatArg.kind = { type = "binding_path", value = self.bindingPath }
	end

	if self.formatter ~= nil then
		stringFormat_FormatArg.formatter = v.StringFormat_FormatArg_Formatter.jsonDecode(self.formatter)
	end

	return stringFormat_FormatArg
end

StringFormat_FormatArg.descriptor = {
	name = "StringFormat_FormatArg",
	fullName = "roblox.apppageplatform.shared.v1beta1.FormatArg",
}

v.StringFormat_FormatArg = StringFormat_FormatArg

typeRegistry.default:register(v.StringFormat_FormatArg)

local StringFormat_FormatArg_Formatter = {}
StringFormat_FormatArg_Formatter.__index = StringFormat_FormatArg_Formatter

function StringFormat_FormatArg_Formatter.new(p)
	return setmetatable({
		type = if p == nil or p.type == nil
			then assert(v.StringFormat_FormatArg_Formatter_Type.fromNumber(0), "Enum has no 0 default")
			else p.type,
		config = if p == nil or p.config == nil then nil else p.config,
	}, StringFormat_FormatArg_Formatter)
end

function StringFormat_FormatArg_Formatter:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if
		self.type ~= nil
		and (
			self.type ~= nil and self.type ~= 0
			or self.type ~= v.StringFormat_FormatArg_Formatter_Type.fromNumber(0)
		)
	then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(
			source,
			v2,
			v.StringFormat_FormatArg_Formatter_Type.toNumber(self.type)
		)
	end

	if self.config ~= nil and self.config.type == "date_config" then
		local buf = self.config.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function StringFormat_FormatArg_Formatter.decode(buf: buffer)
	local stringFormat_FormatArg_Formatter = StringFormat_FormatArg_Formatter.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				stringFormat_FormatArg_Formatter.type = v.StringFormat_FormatArg_Formatter_Type.fromNumber(varIntI32)
					or varIntI32
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				stringFormat_FormatArg_Formatter.config = {
					type = "date_config",
					value = v.StringFormat_FormatArg_Formatter_DateConfig.decode(buf2),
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

	return stringFormat_FormatArg_Formatter
end

function StringFormat_FormatArg_Formatter:jsonEncode()
	local v2 = {}

	if
		self.type ~= nil
		and (
			self.type ~= nil and self.type ~= 0
			or self.type ~= v.StringFormat_FormatArg_Formatter_Type.fromNumber(0)
		)
	then
		if typeof(self.type) == "number" then
			v2.type = self.type
		else
			v2.type = v.StringFormat_FormatArg_Formatter_Type.toNumber(self.type)
		end
	end

	if self.config ~= nil and self.config.type == "date_config" then
		v2.dateConfig = self.config.value:jsonEncode()
	end

	return v2
end

function StringFormat_FormatArg_Formatter:jsonDecode()
	local stringFormat_FormatArg_Formatter = StringFormat_FormatArg_Formatter.new()

	if self.type ~= nil then
		if typeof(self.type) == "number" then
			stringFormat_FormatArg_Formatter.type = v.StringFormat_FormatArg_Formatter_Type.fromNumber(self.type)
				or self.type
		else
			stringFormat_FormatArg_Formatter.type = v.StringFormat_FormatArg_Formatter_Type.fromName(self.type)
				or self.type
		end
	end

	if self.date_config ~= nil then
		stringFormat_FormatArg_Formatter.config = {
			type = "date_config",
			value = v.StringFormat_FormatArg_Formatter_DateConfig.jsonDecode(self.date_config),
		}
	end

	if self.dateConfig ~= nil then
		stringFormat_FormatArg_Formatter.config = {
			type = "date_config",
			value = v.StringFormat_FormatArg_Formatter_DateConfig.jsonDecode(self.dateConfig),
		}
	end

	return stringFormat_FormatArg_Formatter
end

StringFormat_FormatArg_Formatter.descriptor = {
	name = "StringFormat_FormatArg_Formatter",
	fullName = "roblox.apppageplatform.shared.v1beta1.Formatter",
}

v.StringFormat_FormatArg_Formatter = StringFormat_FormatArg_Formatter

typeRegistry.default:register(v.StringFormat_FormatArg_Formatter)

local StringFormat_FormatArg_Formatter_DateConfig = {}
StringFormat_FormatArg_Formatter_DateConfig.__index = StringFormat_FormatArg_Formatter_DateConfig

function StringFormat_FormatArg_Formatter_DateConfig.new(p)
	return setmetatable({
		pattern = (p == nil or p.pattern == nil) and "" or p.pattern,
	}, StringFormat_FormatArg_Formatter_DateConfig)
end

function StringFormat_FormatArg_Formatter_DateConfig:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.pattern ~= nil and self.pattern ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.pattern)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function StringFormat_FormatArg_Formatter_DateConfig.decode(buf: buffer)
	local stringFormat_FormatArg_Formatter_DateConfig = StringFormat_FormatArg_Formatter_DateConfig.new()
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
				stringFormat_FormatArg_Formatter_DateConfig.pattern = buffer.tostring(buf2)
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

	return stringFormat_FormatArg_Formatter_DateConfig
end

function StringFormat_FormatArg_Formatter_DateConfig:jsonEncode()
	local v2 = {}

	if self.pattern ~= nil and self.pattern ~= "" then
		v2.pattern = self.pattern
	end

	return v2
end

function StringFormat_FormatArg_Formatter_DateConfig:jsonDecode()
	local stringFormat_FormatArg_Formatter_DateConfig = StringFormat_FormatArg_Formatter_DateConfig.new()

	if self.pattern ~= nil then
		stringFormat_FormatArg_Formatter_DateConfig.pattern = self.pattern
	end

	return stringFormat_FormatArg_Formatter_DateConfig
end

StringFormat_FormatArg_Formatter_DateConfig.descriptor = {
	name = "StringFormat_FormatArg_Formatter_DateConfig",
	fullName = "roblox.apppageplatform.shared.v1beta1.DateConfig",
}

v.StringFormat_FormatArg_Formatter_DateConfig = StringFormat_FormatArg_Formatter_DateConfig

typeRegistry.default:register(v.StringFormat_FormatArg_Formatter_DateConfig)

v.StringFormat_FormatArg_Formatter_Type = {
	fromNumber = function(value: number): string?
		if value == 0 then
			return "TYPE_INVALID"
		elseif value == 1 then
			return "TYPE_NUMBER_ABBREVIATE"
		elseif value == 2 then
			return "TYPE_NUMBER_LOCALIZE"
		elseif value == 3 then
			return "TYPE_DATE_FORMAT"
		end
		return nil
	end,

	toNumber = function(kind: string)
		if kind == "TYPE_INVALID" then
			return 0
		elseif kind == "TYPE_NUMBER_ABBREVIATE" then
			return 1
		elseif kind == "TYPE_NUMBER_LOCALIZE" then
			return 2
		elseif kind == "TYPE_DATE_FORMAT" then
			return 3
		end
		return kind
	end,

	fromName = function(kind: string): string?
		if kind == "TYPE_INVALID" then
			return "TYPE_INVALID"
		elseif kind == "TYPE_NUMBER_ABBREVIATE" then
			return "TYPE_NUMBER_ABBREVIATE"
		elseif kind == "TYPE_NUMBER_LOCALIZE" then
			return "TYPE_NUMBER_LOCALIZE"
		elseif kind == "TYPE_DATE_FORMAT" then
			return "TYPE_DATE_FORMAT"
		end
		return nil
	end,
}

local StringFormat_ArgsEntry = {}
StringFormat_ArgsEntry.__index = StringFormat_ArgsEntry

function StringFormat_ArgsEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, StringFormat_ArgsEntry)
end

function StringFormat_ArgsEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function StringFormat_ArgsEntry.decode(buf: buffer)
	local stringFormat_ArgsEntry = StringFormat_ArgsEntry.new()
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
				stringFormat_ArgsEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				stringFormat_ArgsEntry.value = v.StringFormat_FormatArg.decode(buf2)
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

	return stringFormat_ArgsEntry
end

function StringFormat_ArgsEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function StringFormat_ArgsEntry:jsonDecode()
	local stringFormat_ArgsEntry = StringFormat_ArgsEntry.new()

	if self.key ~= nil then
		stringFormat_ArgsEntry.key = self.key
	end

	if self.value ~= nil then
		stringFormat_ArgsEntry.value = v.StringFormat_FormatArg.jsonDecode(self.value)
	end

	return stringFormat_ArgsEntry
end

StringFormat_ArgsEntry.descriptor = {
	name = "StringFormat_ArgsEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.ArgsEntry",
}

v.StringFormat_ArgsEntry = StringFormat_ArgsEntry

typeRegistry.default:register(v.StringFormat_ArgsEntry)

local StringProp = {}
StringProp.__index = StringProp

function StringProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, StringProp)
end

function StringProp:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "token" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "format" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.kind.type == "conditional" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.kind.type == "translation" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 6, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function StringProp.decode(buf: buffer)
	local stringProp = StringProp.new()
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
				stringProp.kind = { type = "literal", value = buffer.tostring(buf2) }
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				stringProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				stringProp.kind = { type = "token", value = buffer.tostring(buf2) }
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				stringProp.kind = { type = "format", value = v.StringFormat.decode(buf2) }
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				stringProp.kind = { type = "conditional", value = v.StringProp_ConditionalOptions.decode(buf2) }
			elseif tag == 6 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				stringProp.kind = { type = "translation", value = v.TranslationRef.decode(buf2) }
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

	return stringProp
end

function StringProp:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		elseif self.kind.type == "token" then
			v2.token = self.kind.value
		elseif self.kind.type == "format" then
			v2.format = self.kind.value:jsonEncode()
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		elseif self.kind.type == "translation" then
			v2.translation = self.kind.value:jsonEncode()
		end
	end

	return v2
end

function StringProp.jsonDecode(data)
	local stringProp = StringProp.new()

	if data.literal ~= nil then
		stringProp.kind = { type = "literal", value = data.literal }
	end

	if data.binding_path ~= nil then
		stringProp.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		stringProp.kind = { type = "binding_path", value = data.bindingPath }
	end

	if data.token ~= nil then
		stringProp.kind = { type = "token", value = data.token }
	end

	if data.format ~= nil then
		stringProp.kind = { type = "format", value = v.StringFormat.jsonDecode(data.format) }
	end

	if data.conditional ~= nil then
		stringProp.kind = { type = "conditional", value = v.StringProp_ConditionalOptions.jsonDecode(data.conditional) }
	end

	if data.translation ~= nil then
		stringProp.kind = { type = "translation", value = v.TranslationRef.jsonDecode(data.translation) }
	end

	return stringProp
end

StringProp.descriptor = {
	name = "StringProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.StringProp",
}

v.StringProp = StringProp

typeRegistry.default:register(v.StringProp)

local StringProp_ConditionalOption = {}
StringProp_ConditionalOption.__index = StringProp_ConditionalOption

function StringProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, StringProp_ConditionalOption)
end

function StringProp_ConditionalOption:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.condition ~= nil then
		local buf = self.condition:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "token" then
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "format" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.kind.type == "translation" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 6, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function StringProp_ConditionalOption.decode(buf: buffer)
	local stringProp_ConditionalOption = StringProp_ConditionalOption.new()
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
				stringProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				stringProp_ConditionalOption.kind = { type = "literal", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				stringProp_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				stringProp_ConditionalOption.kind = { type = "token", value = buffer.tostring(buf2) }
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				stringProp_ConditionalOption.kind = { type = "format", value = v.StringFormat.decode(buf2) }
			elseif tag == 6 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				stringProp_ConditionalOption.kind = { type = "translation", value = v.TranslationRef.decode(buf2) }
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

	return stringProp_ConditionalOption
end

function StringProp_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		elseif self.kind.type == "token" then
			v2.token = self.kind.value
		elseif self.kind.type == "format" then
			v2.format = self.kind.value:jsonEncode()
		elseif self.kind.type == "translation" then
			v2.translation = self.kind.value:jsonEncode()
		end
	end

	return v2
end

function StringProp_ConditionalOption:jsonDecode()
	local stringProp_ConditionalOption = StringProp_ConditionalOption.new()

	if self.condition ~= nil then
		stringProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		stringProp_ConditionalOption.kind = { type = "literal", value = self.literal }
	end

	if self.binding_path ~= nil then
		stringProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		stringProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	if self.token ~= nil then
		stringProp_ConditionalOption.kind = { type = "token", value = self.token }
	end

	if self.format ~= nil then
		stringProp_ConditionalOption.kind = { type = "format", value = v.StringFormat.jsonDecode(self.format) }
	end

	if self.translation ~= nil then
		stringProp_ConditionalOption.kind = {
			type = "translation",
			value = v.TranslationRef.jsonDecode(self.translation),
		}
	end

	return stringProp_ConditionalOption
end

StringProp_ConditionalOption.descriptor = {
	name = "StringProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.StringProp_ConditionalOption = StringProp_ConditionalOption

typeRegistry.default:register(v.StringProp_ConditionalOption)

local StringProp_ConditionalOptions = {}
StringProp_ConditionalOptions.__index = StringProp_ConditionalOptions

function StringProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, StringProp_ConditionalOptions)
end

function StringProp_ConditionalOptions:encode(): buffer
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

function StringProp_ConditionalOptions.decode(buf: buffer)
	local stringProp_ConditionalOptions = StringProp_ConditionalOptions.new()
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
				table.insert(stringProp_ConditionalOptions.options, v.StringProp_ConditionalOption.decode(buf2))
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

	return stringProp_ConditionalOptions
end

function StringProp_ConditionalOptions:jsonEncode()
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

function StringProp_ConditionalOptions:jsonDecode()
	local stringProp_ConditionalOptions = StringProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.StringProp_ConditionalOption.jsonDecode(option))
		end

		stringProp_ConditionalOptions.options = options
	end

	return stringProp_ConditionalOptions
end

StringProp_ConditionalOptions.descriptor = {
	name = "StringProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.StringProp_ConditionalOptions = StringProp_ConditionalOptions

typeRegistry.default:register(v.StringProp_ConditionalOptions)

local FloatProp = {}
FloatProp.__index = FloatProp

function FloatProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, FloatProp)
end

function FloatProp:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.i32)
			source, v2 = proto.writeFloat(source, v2, self.kind.value)
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "token" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "conditional" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function FloatProp.decode(buf: buffer)
	local floatProp = FloatProp.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				floatProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				floatProp.kind = { type = "token", value = buffer.tostring(buf2) }
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				floatProp.kind = { type = "conditional", value = v.FloatProp_ConditionalOptions.decode(buf2) }
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			if tag == 1 then
				local float
				float, v2 = proto.readFloat(buf, v2)
				floatProp.kind = { type = "literal", value = float }
			else
				local _, v4 = proto.readFixed32(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return floatProp
end

function FloatProp:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = proto.json.serializeNumber(self.kind.value)
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		elseif self.kind.type == "token" then
			v2.token = self.kind.value
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		end
	end

	return v2
end

function FloatProp.jsonDecode(data)
	local floatProp = FloatProp.new()

	if data.literal ~= nil then
		floatProp.kind = { type = "literal", value = proto.json.deserializeNumber(data.literal) }
	end

	if data.binding_path ~= nil then
		floatProp.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		floatProp.kind = { type = "binding_path", value = data.bindingPath }
	end

	if data.token ~= nil then
		floatProp.kind = { type = "token", value = data.token }
	end

	if data.conditional ~= nil then
		floatProp.kind = { type = "conditional", value = v.FloatProp_ConditionalOptions.jsonDecode(data.conditional) }
	end

	return floatProp
end

FloatProp.descriptor = {
	name = "FloatProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.FloatProp",
}

v.FloatProp = FloatProp

typeRegistry.default:register(v.FloatProp)

local FloatProp_ConditionalOption = {}
FloatProp_ConditionalOption.__index = FloatProp_ConditionalOption

function FloatProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, FloatProp_ConditionalOption)
end

function FloatProp_ConditionalOption:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.condition ~= nil then
		local buf = self.condition:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.i32)
			source, v2 = proto.writeFloat(source, v2, self.kind.value)
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "token" then
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function FloatProp_ConditionalOption.decode(buf: buffer)
	local floatProp_ConditionalOption = FloatProp_ConditionalOption.new()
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
				floatProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				floatProp_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				floatProp_ConditionalOption.kind = { type = "token", value = buffer.tostring(buf2) }
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			if tag == 2 then
				local float
				float, v2 = proto.readFloat(buf, v2)
				floatProp_ConditionalOption.kind = { type = "literal", value = float }
			else
				local _, v4 = proto.readFixed32(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return floatProp_ConditionalOption
end

function FloatProp_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = proto.json.serializeNumber(self.kind.value)
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		elseif self.kind.type == "token" then
			v2.token = self.kind.value
		end
	end

	return v2
end

function FloatProp_ConditionalOption:jsonDecode()
	local floatProp_ConditionalOption = FloatProp_ConditionalOption.new()

	if self.condition ~= nil then
		floatProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		floatProp_ConditionalOption.kind = { type = "literal", value = proto.json.deserializeNumber(self.literal) }
	end

	if self.binding_path ~= nil then
		floatProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		floatProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	if self.token ~= nil then
		floatProp_ConditionalOption.kind = { type = "token", value = self.token }
	end

	return floatProp_ConditionalOption
end

FloatProp_ConditionalOption.descriptor = {
	name = "FloatProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.FloatProp_ConditionalOption = FloatProp_ConditionalOption

typeRegistry.default:register(v.FloatProp_ConditionalOption)

local FloatProp_ConditionalOptions = {}
FloatProp_ConditionalOptions.__index = FloatProp_ConditionalOptions

function FloatProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, FloatProp_ConditionalOptions)
end

function FloatProp_ConditionalOptions:encode(): buffer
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

function FloatProp_ConditionalOptions.decode(buf: buffer)
	local floatProp_ConditionalOptions = FloatProp_ConditionalOptions.new()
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
				table.insert(floatProp_ConditionalOptions.options, v.FloatProp_ConditionalOption.decode(buf2))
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

	return floatProp_ConditionalOptions
end

function FloatProp_ConditionalOptions:jsonEncode()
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

function FloatProp_ConditionalOptions:jsonDecode()
	local floatProp_ConditionalOptions = FloatProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.FloatProp_ConditionalOption.jsonDecode(option))
		end

		floatProp_ConditionalOptions.options = options
	end

	return floatProp_ConditionalOptions
end

FloatProp_ConditionalOptions.descriptor = {
	name = "FloatProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.FloatProp_ConditionalOptions = FloatProp_ConditionalOptions

typeRegistry.default:register(v.FloatProp_ConditionalOptions)

local ArrayOfFloatProp = {}
ArrayOfFloatProp.__index = ArrayOfFloatProp

function ArrayOfFloatProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, ArrayOfFloatProp)
end

function ArrayOfFloatProp:encode(): buffer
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

function ArrayOfFloatProp.decode(buf: buffer)
	local arrayOfFloatProp = ArrayOfFloatProp.new()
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
				arrayOfFloatProp.kind = { type = "literal", value = v.ArrayOfFloatProp_ArrayOfFloats.decode(buf2) }
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				arrayOfFloatProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				arrayOfFloatProp.kind = {
					type = "conditional",
					value = v.ArrayOfFloatProp_ConditionalOptions.decode(buf2),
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

	return arrayOfFloatProp
end

function ArrayOfFloatProp:jsonEncode()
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

function ArrayOfFloatProp.jsonDecode(data)
	local arrayOfFloatProp = ArrayOfFloatProp.new()

	if data.literal ~= nil then
		arrayOfFloatProp.kind = { type = "literal", value = v.ArrayOfFloatProp_ArrayOfFloats.jsonDecode(data.literal) }
	end

	if data.binding_path ~= nil then
		arrayOfFloatProp.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		arrayOfFloatProp.kind = { type = "binding_path", value = data.bindingPath }
	end

	if data.conditional ~= nil then
		arrayOfFloatProp.kind = {
			type = "conditional",
			value = v.ArrayOfFloatProp_ConditionalOptions.jsonDecode(data.conditional),
		}
	end

	return arrayOfFloatProp
end

ArrayOfFloatProp.descriptor = {
	name = "ArrayOfFloatProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.ArrayOfFloatProp",
}

v.ArrayOfFloatProp = ArrayOfFloatProp

typeRegistry.default:register(v.ArrayOfFloatProp)

local ArrayOfFloatProp_ConditionalOption = {}
ArrayOfFloatProp_ConditionalOption.__index = ArrayOfFloatProp_ConditionalOption

function ArrayOfFloatProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, ArrayOfFloatProp_ConditionalOption)
end

function ArrayOfFloatProp_ConditionalOption:encode(): buffer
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

function ArrayOfFloatProp_ConditionalOption.decode(buf: buffer)
	local arrayOfFloatProp_ConditionalOption = ArrayOfFloatProp_ConditionalOption.new()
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
				arrayOfFloatProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				arrayOfFloatProp_ConditionalOption.kind = {
					type = "literal",
					value = v.ArrayOfFloatProp_ArrayOfFloats.decode(buf2),
				}
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				arrayOfFloatProp_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return arrayOfFloatProp_ConditionalOption
end

function ArrayOfFloatProp_ConditionalOption:jsonEncode()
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

function ArrayOfFloatProp_ConditionalOption:jsonDecode()
	local arrayOfFloatProp_ConditionalOption = ArrayOfFloatProp_ConditionalOption.new()

	if self.condition ~= nil then
		arrayOfFloatProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		arrayOfFloatProp_ConditionalOption.kind = {
			type = "literal",
			value = v.ArrayOfFloatProp_ArrayOfFloats.jsonDecode(self.literal),
		}
	end

	if self.binding_path ~= nil then
		arrayOfFloatProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		arrayOfFloatProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	return arrayOfFloatProp_ConditionalOption
end

ArrayOfFloatProp_ConditionalOption.descriptor = {
	name = "ArrayOfFloatProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.ArrayOfFloatProp_ConditionalOption = ArrayOfFloatProp_ConditionalOption

typeRegistry.default:register(v.ArrayOfFloatProp_ConditionalOption)

local ArrayOfFloatProp_ConditionalOptions = {}
ArrayOfFloatProp_ConditionalOptions.__index = ArrayOfFloatProp_ConditionalOptions

function ArrayOfFloatProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, ArrayOfFloatProp_ConditionalOptions)
end

function ArrayOfFloatProp_ConditionalOptions:encode(): buffer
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

function ArrayOfFloatProp_ConditionalOptions.decode(buf: buffer)
	local arrayOfFloatProp_ConditionalOptions = ArrayOfFloatProp_ConditionalOptions.new()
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
					arrayOfFloatProp_ConditionalOptions.options,
					v.ArrayOfFloatProp_ConditionalOption.decode(buf2)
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

	return arrayOfFloatProp_ConditionalOptions
end

function ArrayOfFloatProp_ConditionalOptions:jsonEncode()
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

function ArrayOfFloatProp_ConditionalOptions:jsonDecode()
	local arrayOfFloatProp_ConditionalOptions = ArrayOfFloatProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.ArrayOfFloatProp_ConditionalOption.jsonDecode(option))
		end

		arrayOfFloatProp_ConditionalOptions.options = options
	end

	return arrayOfFloatProp_ConditionalOptions
end

ArrayOfFloatProp_ConditionalOptions.descriptor = {
	name = "ArrayOfFloatProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.ArrayOfFloatProp_ConditionalOptions = ArrayOfFloatProp_ConditionalOptions

typeRegistry.default:register(v.ArrayOfFloatProp_ConditionalOptions)

local ArrayOfFloatProp_ArrayOfFloats = {}
ArrayOfFloatProp_ArrayOfFloats.__index = ArrayOfFloatProp_ArrayOfFloats

function ArrayOfFloatProp_ArrayOfFloats.new(p)
	return setmetatable({
		array = if p == nil or p.array == nil then {} else p.array,
	}, ArrayOfFloatProp_ArrayOfFloats)
end

function ArrayOfFloatProp_ArrayOfFloats:encode(): buffer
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

function ArrayOfFloatProp_ArrayOfFloats.decode(buf: buffer)
	local arrayOfFloatProp_ArrayOfFloats = ArrayOfFloatProp_ArrayOfFloats.new()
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
				table.insert(arrayOfFloatProp_ArrayOfFloats.array, v.FloatProp.decode(buf2))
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

	return arrayOfFloatProp_ArrayOfFloats
end

function ArrayOfFloatProp_ArrayOfFloats:jsonEncode()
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

function ArrayOfFloatProp_ArrayOfFloats:jsonDecode()
	local arrayOfFloatProp_ArrayOfFloats = ArrayOfFloatProp_ArrayOfFloats.new()

	if self.array ~= nil then
		local array = {}
		for _, item in self.array do
			table.insert(array, v.FloatProp.jsonDecode(item))
		end

		arrayOfFloatProp_ArrayOfFloats.array = array
	end

	return arrayOfFloatProp_ArrayOfFloats
end

ArrayOfFloatProp_ArrayOfFloats.descriptor = {
	name = "ArrayOfFloatProp_ArrayOfFloats",
	fullName = "roblox.apppageplatform.shared.v1beta1.ArrayOfFloats",
}

v.ArrayOfFloatProp_ArrayOfFloats = ArrayOfFloatProp_ArrayOfFloats

typeRegistry.default:register(v.ArrayOfFloatProp_ArrayOfFloats)

local DoubleProp = {}
DoubleProp.__index = DoubleProp

function DoubleProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, DoubleProp)
end

function DoubleProp:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.i64)
			source, v2 = proto.writeDouble(source, v2, self.kind.value)
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "token" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "conditional" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function DoubleProp.decode(buf: buffer)
	local doubleProp = DoubleProp.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				doubleProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				doubleProp.kind = { type = "token", value = buffer.tostring(buf2) }
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				doubleProp.kind = { type = "conditional", value = v.DoubleProp_ConditionalOptions.decode(buf2) }
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			if tag == 1 then
				local double
				double, v2 = proto.readDouble(buf, v2)
				doubleProp.kind = { type = "literal", value = double }
			else
				local _, v4 = proto.readFixed64(buf, v2)
				v2 = v4
			end
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return doubleProp
end

function DoubleProp:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = proto.json.serializeNumber(self.kind.value)
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		elseif self.kind.type == "token" then
			v2.token = self.kind.value
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		end
	end

	return v2
end

function DoubleProp.jsonDecode(data)
	local doubleProp = DoubleProp.new()

	if data.literal ~= nil then
		doubleProp.kind = { type = "literal", value = proto.json.deserializeNumber(data.literal) }
	end

	if data.binding_path ~= nil then
		doubleProp.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		doubleProp.kind = { type = "binding_path", value = data.bindingPath }
	end

	if data.token ~= nil then
		doubleProp.kind = { type = "token", value = data.token }
	end

	if data.conditional ~= nil then
		doubleProp.kind = { type = "conditional", value = v.DoubleProp_ConditionalOptions.jsonDecode(data.conditional) }
	end

	return doubleProp
end

DoubleProp.descriptor = {
	name = "DoubleProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.DoubleProp",
}

v.DoubleProp = DoubleProp

typeRegistry.default:register(v.DoubleProp)

local DoubleProp_ConditionalOption = {}
DoubleProp_ConditionalOption.__index = DoubleProp_ConditionalOption

function DoubleProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, DoubleProp_ConditionalOption)
end

function DoubleProp_ConditionalOption:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.condition ~= nil then
		local buf = self.condition:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.i64)
			source, v2 = proto.writeDouble(source, v2, self.kind.value)
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "token" then
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function DoubleProp_ConditionalOption.decode(buf: buffer)
	local doubleProp_ConditionalOption = DoubleProp_ConditionalOption.new()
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
				doubleProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				doubleProp_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				doubleProp_ConditionalOption.kind = { type = "token", value = buffer.tostring(buf2) }
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			if tag == 2 then
				local double
				double, v2 = proto.readDouble(buf, v2)
				doubleProp_ConditionalOption.kind = { type = "literal", value = double }
			else
				local _, v4 = proto.readFixed64(buf, v2)
				v2 = v4
			end
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return doubleProp_ConditionalOption
end

function DoubleProp_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = proto.json.serializeNumber(self.kind.value)
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		elseif self.kind.type == "token" then
			v2.token = self.kind.value
		end
	end

	return v2
end

function DoubleProp_ConditionalOption:jsonDecode()
	local doubleProp_ConditionalOption = DoubleProp_ConditionalOption.new()

	if self.condition ~= nil then
		doubleProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		doubleProp_ConditionalOption.kind = { type = "literal", value = proto.json.deserializeNumber(self.literal) }
	end

	if self.binding_path ~= nil then
		doubleProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		doubleProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	if self.token ~= nil then
		doubleProp_ConditionalOption.kind = { type = "token", value = self.token }
	end

	return doubleProp_ConditionalOption
end

DoubleProp_ConditionalOption.descriptor = {
	name = "DoubleProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.DoubleProp_ConditionalOption = DoubleProp_ConditionalOption

typeRegistry.default:register(v.DoubleProp_ConditionalOption)

local DoubleProp_ConditionalOptions = {}
DoubleProp_ConditionalOptions.__index = DoubleProp_ConditionalOptions

function DoubleProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, DoubleProp_ConditionalOptions)
end

function DoubleProp_ConditionalOptions:encode(): buffer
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

function DoubleProp_ConditionalOptions.decode(buf: buffer)
	local doubleProp_ConditionalOptions = DoubleProp_ConditionalOptions.new()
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
				table.insert(doubleProp_ConditionalOptions.options, v.DoubleProp_ConditionalOption.decode(buf2))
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

	return doubleProp_ConditionalOptions
end

function DoubleProp_ConditionalOptions:jsonEncode()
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

function DoubleProp_ConditionalOptions:jsonDecode()
	local doubleProp_ConditionalOptions = DoubleProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.DoubleProp_ConditionalOption.jsonDecode(option))
		end

		doubleProp_ConditionalOptions.options = options
	end

	return doubleProp_ConditionalOptions
end

DoubleProp_ConditionalOptions.descriptor = {
	name = "DoubleProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.DoubleProp_ConditionalOptions = DoubleProp_ConditionalOptions

typeRegistry.default:register(v.DoubleProp_ConditionalOptions)

local Int32Prop = {}
Int32Prop.__index = Int32Prop

function Int32Prop.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, Int32Prop)
end

function Int32Prop:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)
			source, v2 = proto.writeVarInt(source, v2, self.kind.value)
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "token" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "conditional" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function Int32Prop.decode(buf: buffer)
	local int32Prop = Int32Prop.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				int32Prop.kind = { type = "literal", value = varIntI32 }
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				int32Prop.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				int32Prop.kind = { type = "token", value = buffer.tostring(buf2) }
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				int32Prop.kind = { type = "conditional", value = v.Int32Prop_ConditionalOptions.decode(buf2) }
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

	return int32Prop
end

function Int32Prop:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		elseif self.kind.type == "token" then
			v2.token = self.kind.value
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		end
	end

	return v2
end

function Int32Prop.jsonDecode(data)
	local int32Prop = Int32Prop.new()

	if data.literal ~= nil then
		int32Prop.kind = { type = "literal", value = data.literal }
	end

	if data.binding_path ~= nil then
		int32Prop.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		int32Prop.kind = { type = "binding_path", value = data.bindingPath }
	end

	if data.token ~= nil then
		int32Prop.kind = { type = "token", value = data.token }
	end

	if data.conditional ~= nil then
		int32Prop.kind = { type = "conditional", value = v.Int32Prop_ConditionalOptions.jsonDecode(data.conditional) }
	end

	return int32Prop
end

Int32Prop.descriptor = {
	name = "Int32Prop",
	fullName = "roblox.apppageplatform.shared.v1beta1.Int32Prop",
}

v.Int32Prop = Int32Prop

typeRegistry.default:register(v.Int32Prop)

local Int32Prop_ConditionalOption = {}
Int32Prop_ConditionalOption.__index = Int32Prop_ConditionalOption

function Int32Prop_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, Int32Prop_ConditionalOption)
end

function Int32Prop_ConditionalOption:encode(): buffer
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
			source, v2 = proto.writeVarInt(source, v2, self.kind.value)
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "token" then
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function Int32Prop_ConditionalOption.decode(buf: buffer)
	local int32Prop_ConditionalOption = Int32Prop_ConditionalOption.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 2 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				int32Prop_ConditionalOption.kind = { type = "literal", value = varIntI32 }
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				int32Prop_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				int32Prop_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				int32Prop_ConditionalOption.kind = { type = "token", value = buffer.tostring(buf2) }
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

	return int32Prop_ConditionalOption
end

function Int32Prop_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		elseif self.kind.type == "token" then
			v2.token = self.kind.value
		end
	end

	return v2
end

function Int32Prop_ConditionalOption:jsonDecode()
	local int32Prop_ConditionalOption = Int32Prop_ConditionalOption.new()

	if self.condition ~= nil then
		int32Prop_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		int32Prop_ConditionalOption.kind = { type = "literal", value = self.literal }
	end

	if self.binding_path ~= nil then
		int32Prop_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		int32Prop_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	if self.token ~= nil then
		int32Prop_ConditionalOption.kind = { type = "token", value = self.token }
	end

	return int32Prop_ConditionalOption
end

Int32Prop_ConditionalOption.descriptor = {
	name = "Int32Prop_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.Int32Prop_ConditionalOption = Int32Prop_ConditionalOption

typeRegistry.default:register(v.Int32Prop_ConditionalOption)

local Int32Prop_ConditionalOptions = {}
Int32Prop_ConditionalOptions.__index = Int32Prop_ConditionalOptions

function Int32Prop_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, Int32Prop_ConditionalOptions)
end

function Int32Prop_ConditionalOptions:encode(): buffer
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

function Int32Prop_ConditionalOptions.decode(buf: buffer)
	local int32Prop_ConditionalOptions = Int32Prop_ConditionalOptions.new()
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
				table.insert(int32Prop_ConditionalOptions.options, v.Int32Prop_ConditionalOption.decode(buf2))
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

	return int32Prop_ConditionalOptions
end

function Int32Prop_ConditionalOptions:jsonEncode()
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

function Int32Prop_ConditionalOptions:jsonDecode()
	local int32Prop_ConditionalOptions = Int32Prop_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.Int32Prop_ConditionalOption.jsonDecode(option))
		end

		int32Prop_ConditionalOptions.options = options
	end

	return int32Prop_ConditionalOptions
end

Int32Prop_ConditionalOptions.descriptor = {
	name = "Int32Prop_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.Int32Prop_ConditionalOptions = Int32Prop_ConditionalOptions

typeRegistry.default:register(v.Int32Prop_ConditionalOptions)

local Int64Prop = {}
Int64Prop.__index = Int64Prop

function Int64Prop.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, Int64Prop)
end

function Int64Prop:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)
			source, v2 = proto.writeVarInt(source, v2, self.kind.value)
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "token" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "conditional" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function Int64Prop.decode(buf: buffer)
	local int64Prop = Int64Prop.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local varIntI64
				varIntI64, v2 = proto.readVarIntI64(buf, v2)
				int64Prop.kind = { type = "literal", value = varIntI64 }
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				int64Prop.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				int64Prop.kind = { type = "token", value = buffer.tostring(buf2) }
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				int64Prop.kind = { type = "conditional", value = v.Int64Prop_ConditionalOptions.decode(buf2) }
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

	return int64Prop
end

function Int64Prop:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		elseif self.kind.type == "token" then
			v2.token = self.kind.value
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		end
	end

	return v2
end

function Int64Prop.jsonDecode(data)
	local int64Prop = Int64Prop.new()

	if data.literal ~= nil then
		int64Prop.kind = { type = "literal", value = data.literal }
	end

	if data.binding_path ~= nil then
		int64Prop.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		int64Prop.kind = { type = "binding_path", value = data.bindingPath }
	end

	if data.token ~= nil then
		int64Prop.kind = { type = "token", value = data.token }
	end

	if data.conditional ~= nil then
		int64Prop.kind = { type = "conditional", value = v.Int64Prop_ConditionalOptions.jsonDecode(data.conditional) }
	end

	return int64Prop
end

Int64Prop.descriptor = {
	name = "Int64Prop",
	fullName = "roblox.apppageplatform.shared.v1beta1.Int64Prop",
}

v.Int64Prop = Int64Prop

typeRegistry.default:register(v.Int64Prop)

local Int64Prop_ConditionalOption = {}
Int64Prop_ConditionalOption.__index = Int64Prop_ConditionalOption

function Int64Prop_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, Int64Prop_ConditionalOption)
end

function Int64Prop_ConditionalOption:encode(): buffer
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
			source, v2 = proto.writeVarInt(source, v2, self.kind.value)
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "token" then
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function Int64Prop_ConditionalOption.decode(buf: buffer)
	local int64Prop_ConditionalOption = Int64Prop_ConditionalOption.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 2 then
				local varIntI64
				varIntI64, v2 = proto.readVarIntI64(buf, v2)
				int64Prop_ConditionalOption.kind = { type = "literal", value = varIntI64 }
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				int64Prop_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				int64Prop_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				int64Prop_ConditionalOption.kind = { type = "token", value = buffer.tostring(buf2) }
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

	return int64Prop_ConditionalOption
end

function Int64Prop_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		elseif self.kind.type == "token" then
			v2.token = self.kind.value
		end
	end

	return v2
end

function Int64Prop_ConditionalOption:jsonDecode()
	local int64Prop_ConditionalOption = Int64Prop_ConditionalOption.new()

	if self.condition ~= nil then
		int64Prop_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		int64Prop_ConditionalOption.kind = { type = "literal", value = self.literal }
	end

	if self.binding_path ~= nil then
		int64Prop_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		int64Prop_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	if self.token ~= nil then
		int64Prop_ConditionalOption.kind = { type = "token", value = self.token }
	end

	return int64Prop_ConditionalOption
end

Int64Prop_ConditionalOption.descriptor = {
	name = "Int64Prop_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.Int64Prop_ConditionalOption = Int64Prop_ConditionalOption

typeRegistry.default:register(v.Int64Prop_ConditionalOption)

local Int64Prop_ConditionalOptions = {}
Int64Prop_ConditionalOptions.__index = Int64Prop_ConditionalOptions

function Int64Prop_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, Int64Prop_ConditionalOptions)
end

function Int64Prop_ConditionalOptions:encode(): buffer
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

function Int64Prop_ConditionalOptions.decode(buf: buffer)
	local int64Prop_ConditionalOptions = Int64Prop_ConditionalOptions.new()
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
				table.insert(int64Prop_ConditionalOptions.options, v.Int64Prop_ConditionalOption.decode(buf2))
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

	return int64Prop_ConditionalOptions
end

function Int64Prop_ConditionalOptions:jsonEncode()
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

function Int64Prop_ConditionalOptions:jsonDecode()
	local int64Prop_ConditionalOptions = Int64Prop_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.Int64Prop_ConditionalOption.jsonDecode(option))
		end

		int64Prop_ConditionalOptions.options = options
	end

	return int64Prop_ConditionalOptions
end

Int64Prop_ConditionalOptions.descriptor = {
	name = "Int64Prop_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.Int64Prop_ConditionalOptions = Int64Prop_ConditionalOptions

typeRegistry.default:register(v.Int64Prop_ConditionalOptions)

local BoolProp = {}
BoolProp.__index = BoolProp

function BoolProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, BoolProp)
end

function BoolProp:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)
			source, v2 = proto.writeVarInt(source, v2, if self.kind.value then 1 else 0)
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

function BoolProp.decode(buf: buffer)
	local boolProp = BoolProp.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)
				boolProp.kind = { type = "literal", value = varInt ~= 0 }
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				boolProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				boolProp.kind = { type = "conditional", value = v.BoolProp_ConditionalOptions.decode(buf2) }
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

	return boolProp
end

function BoolProp:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		end
	end

	return v2
end

function BoolProp.jsonDecode(data)
	local boolProp = BoolProp.new()

	if data.literal ~= nil then
		boolProp.kind = { type = "literal", value = data.literal }
	end

	if data.binding_path ~= nil then
		boolProp.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		boolProp.kind = { type = "binding_path", value = data.bindingPath }
	end

	if data.conditional ~= nil then
		boolProp.kind = { type = "conditional", value = v.BoolProp_ConditionalOptions.jsonDecode(data.conditional) }
	end

	return boolProp
end

BoolProp.descriptor = {
	name = "BoolProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.BoolProp",
}

v.BoolProp = BoolProp

typeRegistry.default:register(v.BoolProp)

local BoolProp_ConditionalOption = {}
BoolProp_ConditionalOption.__index = BoolProp_ConditionalOption

function BoolProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, BoolProp_ConditionalOption)
end

function BoolProp_ConditionalOption:encode(): buffer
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
			source, v2 = proto.writeVarInt(source, v2, if self.kind.value then 1 else 0)
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function BoolProp_ConditionalOption.decode(buf: buffer)
	local boolProp_ConditionalOption = BoolProp_ConditionalOption.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 2 then
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)
				boolProp_ConditionalOption.kind = { type = "literal", value = varInt ~= 0 }
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				boolProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				boolProp_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return boolProp_ConditionalOption
end

function BoolProp_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function BoolProp_ConditionalOption:jsonDecode()
	local boolProp_ConditionalOption = BoolProp_ConditionalOption.new()

	if self.condition ~= nil then
		boolProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		boolProp_ConditionalOption.kind = { type = "literal", value = self.literal }
	end

	if self.binding_path ~= nil then
		boolProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		boolProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	return boolProp_ConditionalOption
end

BoolProp_ConditionalOption.descriptor = {
	name = "BoolProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.BoolProp_ConditionalOption = BoolProp_ConditionalOption

typeRegistry.default:register(v.BoolProp_ConditionalOption)

local BoolProp_ConditionalOptions = {}
BoolProp_ConditionalOptions.__index = BoolProp_ConditionalOptions

function BoolProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, BoolProp_ConditionalOptions)
end

function BoolProp_ConditionalOptions:encode(): buffer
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

function BoolProp_ConditionalOptions.decode(buf: buffer)
	local boolProp_ConditionalOptions = BoolProp_ConditionalOptions.new()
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
				table.insert(boolProp_ConditionalOptions.options, v.BoolProp_ConditionalOption.decode(buf2))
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

	return boolProp_ConditionalOptions
end

function BoolProp_ConditionalOptions:jsonEncode()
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

function BoolProp_ConditionalOptions:jsonDecode()
	local boolProp_ConditionalOptions = BoolProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.BoolProp_ConditionalOption.jsonDecode(option))
		end

		boolProp_ConditionalOptions.options = options
	end

	return boolProp_ConditionalOptions
end

BoolProp_ConditionalOptions.descriptor = {
	name = "BoolProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.BoolProp_ConditionalOptions = BoolProp_ConditionalOptions

typeRegistry.default:register(v.BoolProp_ConditionalOptions)

local StructProp = {}
StructProp.__index = StructProp

function StructProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, StructProp)
end

function StructProp:encode(): buffer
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

function StructProp.decode(buf: buffer)
	local structProp = StructProp.new()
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
				structProp.kind = { type = "literal", value = struct.Struct.decode(buf2) }
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				structProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				structProp.kind = { type = "conditional", value = v.StructProp_ConditionalOptions.decode(buf2) }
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

	return structProp
end

function StructProp:jsonEncode()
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

function StructProp.jsonDecode(data)
	local structProp = StructProp.new()

	if data.literal ~= nil then
		structProp.kind = { type = "literal", value = struct.Struct.jsonDecode(data.literal) }
	end

	if data.binding_path ~= nil then
		structProp.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		structProp.kind = { type = "binding_path", value = data.bindingPath }
	end

	if data.conditional ~= nil then
		structProp.kind = { type = "conditional", value = v.StructProp_ConditionalOptions.jsonDecode(data.conditional) }
	end

	return structProp
end

StructProp.descriptor = {
	name = "StructProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.StructProp",
}

v.StructProp = StructProp

typeRegistry.default:register(v.StructProp)

local StructProp_ConditionalOption = {}
StructProp_ConditionalOption.__index = StructProp_ConditionalOption

function StructProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, StructProp_ConditionalOption)
end

function StructProp_ConditionalOption:encode(): buffer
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

function StructProp_ConditionalOption.decode(buf: buffer)
	local structProp_ConditionalOption = StructProp_ConditionalOption.new()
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
				structProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				structProp_ConditionalOption.kind = { type = "literal", value = struct.Struct.decode(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				structProp_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return structProp_ConditionalOption
end

function StructProp_ConditionalOption:jsonEncode()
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

function StructProp_ConditionalOption:jsonDecode()
	local structProp_ConditionalOption = StructProp_ConditionalOption.new()

	if self.condition ~= nil then
		structProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		structProp_ConditionalOption.kind = { type = "literal", value = struct.Struct.jsonDecode(self.literal) }
	end

	if self.binding_path ~= nil then
		structProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		structProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	return structProp_ConditionalOption
end

StructProp_ConditionalOption.descriptor = {
	name = "StructProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.StructProp_ConditionalOption = StructProp_ConditionalOption

typeRegistry.default:register(v.StructProp_ConditionalOption)

local StructProp_ConditionalOptions = {}
StructProp_ConditionalOptions.__index = StructProp_ConditionalOptions

function StructProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, StructProp_ConditionalOptions)
end

function StructProp_ConditionalOptions:encode(): buffer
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

function StructProp_ConditionalOptions.decode(buf: buffer)
	local structProp_ConditionalOptions = StructProp_ConditionalOptions.new()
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
				table.insert(structProp_ConditionalOptions.options, v.StructProp_ConditionalOption.decode(buf2))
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

	return structProp_ConditionalOptions
end

function StructProp_ConditionalOptions:jsonEncode()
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

function StructProp_ConditionalOptions:jsonDecode()
	local structProp_ConditionalOptions = StructProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.StructProp_ConditionalOption.jsonDecode(option))
		end

		structProp_ConditionalOptions.options = options
	end

	return structProp_ConditionalOptions
end

StructProp_ConditionalOptions.descriptor = {
	name = "StructProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.StructProp_ConditionalOptions = StructProp_ConditionalOptions

typeRegistry.default:register(v.StructProp_ConditionalOptions)

local ImageStringProp = {}
ImageStringProp.__index = ImageStringProp

function ImageStringProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
		alt = if p == nil or p.alt == nil then nil else p.alt,
	}, ImageStringProp)
end

function ImageStringProp:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "format" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.kind.type == "conditional" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.kind.type == "translation" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	if self.alt ~= nil then
		local buf = self.alt:encode()
		source, v2 = proto.writeTag(source, v2, 6, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ImageStringProp.decode(buf: buffer)
	local imageStringProp = ImageStringProp.new()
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
				imageStringProp.kind = { type = "literal", value = buffer.tostring(buf2) }
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				imageStringProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				imageStringProp.kind = { type = "format", value = v.StringFormat.decode(buf2) }
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				imageStringProp.kind = {
					type = "conditional",
					value = v.ImageStringProp_ConditionalOptions.decode(buf2),
				}
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				imageStringProp.kind = { type = "translation", value = v.TranslationRef.decode(buf2) }
			elseif tag == 6 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				imageStringProp.alt = v.StringFormat.decode(buf2)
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

	return imageStringProp
end

function ImageStringProp:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		elseif self.kind.type == "format" then
			v2.format = self.kind.value:jsonEncode()
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		elseif self.kind.type == "translation" then
			v2.translation = self.kind.value:jsonEncode()
		end
	end

	if self.alt ~= nil then
		v2.alt = self.alt:jsonEncode()
	end

	return v2
end

function ImageStringProp:jsonDecode()
	local imageStringProp = ImageStringProp.new()

	if self.literal ~= nil then
		imageStringProp.kind = { type = "literal", value = self.literal }
	end

	if self.binding_path ~= nil then
		imageStringProp.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		imageStringProp.kind = { type = "binding_path", value = self.bindingPath }
	end

	if self.format ~= nil then
		imageStringProp.kind = { type = "format", value = v.StringFormat.jsonDecode(self.format) }
	end

	if self.conditional ~= nil then
		imageStringProp.kind = {
			type = "conditional",
			value = v.ImageStringProp_ConditionalOptions.jsonDecode(self.conditional),
		}
	end

	if self.translation ~= nil then
		imageStringProp.kind = { type = "translation", value = v.TranslationRef.jsonDecode(self.translation) }
	end

	if self.alt ~= nil then
		imageStringProp.alt = v.StringFormat.jsonDecode(self.alt)
	end

	return imageStringProp
end

ImageStringProp.descriptor = {
	name = "ImageStringProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.ImageStringProp",
}

v.ImageStringProp = ImageStringProp

typeRegistry.default:register(v.ImageStringProp)

local ImageStringProp_ConditionalOption = {}
ImageStringProp_ConditionalOption.__index = ImageStringProp_ConditionalOption

function ImageStringProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, ImageStringProp_ConditionalOption)
end

function ImageStringProp_ConditionalOption:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.condition ~= nil then
		local buf = self.condition:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "format" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.kind.type == "translation" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ImageStringProp_ConditionalOption.decode(buf: buffer)
	local imageStringProp_ConditionalOption = ImageStringProp_ConditionalOption.new()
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
				imageStringProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				imageStringProp_ConditionalOption.kind = { type = "literal", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				imageStringProp_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				imageStringProp_ConditionalOption.kind = { type = "format", value = v.StringFormat.decode(buf2) }
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				imageStringProp_ConditionalOption.kind = { type = "translation", value = v.TranslationRef.decode(buf2) }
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

	return imageStringProp_ConditionalOption
end

function ImageStringProp_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		elseif self.kind.type == "format" then
			v2.format = self.kind.value:jsonEncode()
		elseif self.kind.type == "translation" then
			v2.translation = self.kind.value:jsonEncode()
		end
	end

	return v2
end

function ImageStringProp_ConditionalOption:jsonDecode()
	local imageStringProp_ConditionalOption = ImageStringProp_ConditionalOption.new()

	if self.condition ~= nil then
		imageStringProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		imageStringProp_ConditionalOption.kind = { type = "literal", value = self.literal }
	end

	if self.binding_path ~= nil then
		imageStringProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		imageStringProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	if self.format ~= nil then
		imageStringProp_ConditionalOption.kind = { type = "format", value = v.StringFormat.jsonDecode(self.format) }
	end

	if self.translation ~= nil then
		imageStringProp_ConditionalOption.kind = {
			type = "translation",
			value = v.TranslationRef.jsonDecode(self.translation),
		}
	end

	return imageStringProp_ConditionalOption
end

ImageStringProp_ConditionalOption.descriptor = {
	name = "ImageStringProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.ImageStringProp_ConditionalOption = ImageStringProp_ConditionalOption

typeRegistry.default:register(v.ImageStringProp_ConditionalOption)

local ImageStringProp_ConditionalOptions = {}
ImageStringProp_ConditionalOptions.__index = ImageStringProp_ConditionalOptions

function ImageStringProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, ImageStringProp_ConditionalOptions)
end

function ImageStringProp_ConditionalOptions:encode(): buffer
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

function ImageStringProp_ConditionalOptions.decode(buf: buffer)
	local imageStringProp_ConditionalOptions = ImageStringProp_ConditionalOptions.new()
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
					imageStringProp_ConditionalOptions.options,
					v.ImageStringProp_ConditionalOption.decode(buf2)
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

	return imageStringProp_ConditionalOptions
end

function ImageStringProp_ConditionalOptions:jsonEncode()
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

function ImageStringProp_ConditionalOptions:jsonDecode()
	local imageStringProp_ConditionalOptions = ImageStringProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.ImageStringProp_ConditionalOption.jsonDecode(option))
		end

		imageStringProp_ConditionalOptions.options = options
	end

	return imageStringProp_ConditionalOptions
end

ImageStringProp_ConditionalOptions.descriptor = {
	name = "ImageStringProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.ImageStringProp_ConditionalOptions = ImageStringProp_ConditionalOptions

typeRegistry.default:register(v.ImageStringProp_ConditionalOptions)

local ImageSetProp = {}
ImageSetProp.__index = ImageSetProp

function ImageSetProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, ImageSetProp)
end

function ImageSetProp:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "format" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.kind.type == "conditional" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.kind.type == "translation" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ImageSetProp.decode(buf: buffer)
	local imageSetProp = ImageSetProp.new()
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
				imageSetProp.kind = { type = "literal", value = buffer.tostring(buf2) }
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				imageSetProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				imageSetProp.kind = { type = "format", value = v.StringFormat.decode(buf2) }
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				imageSetProp.kind = { type = "conditional", value = v.ImageSetProp_ConditionalOptions.decode(buf2) }
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				imageSetProp.kind = { type = "translation", value = v.TranslationRef.decode(buf2) }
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

	return imageSetProp
end

function ImageSetProp:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		elseif self.kind.type == "format" then
			v2.format = self.kind.value:jsonEncode()
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		elseif self.kind.type == "translation" then
			v2.translation = self.kind.value:jsonEncode()
		end
	end

	return v2
end

function ImageSetProp.jsonDecode(data)
	local imageSetProp = ImageSetProp.new()

	if data.literal ~= nil then
		imageSetProp.kind = { type = "literal", value = data.literal }
	end

	if data.binding_path ~= nil then
		imageSetProp.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		imageSetProp.kind = { type = "binding_path", value = data.bindingPath }
	end

	if data.format ~= nil then
		imageSetProp.kind = { type = "format", value = v.StringFormat.jsonDecode(data.format) }
	end

	if data.conditional ~= nil then
		imageSetProp.kind = {
			type = "conditional",
			value = v.ImageSetProp_ConditionalOptions.jsonDecode(data.conditional),
		}
	end

	if data.translation ~= nil then
		imageSetProp.kind = { type = "translation", value = v.TranslationRef.jsonDecode(data.translation) }
	end

	return imageSetProp
end

ImageSetProp.descriptor = {
	name = "ImageSetProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.ImageSetProp",
}

v.ImageSetProp = ImageSetProp

typeRegistry.default:register(v.ImageSetProp)

local ImageSetProp_ConditionalOption = {}
ImageSetProp_ConditionalOption.__index = ImageSetProp_ConditionalOption

function ImageSetProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, ImageSetProp_ConditionalOption)
end

function ImageSetProp_ConditionalOption:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.condition ~= nil then
		local buf = self.condition:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "format" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.kind.type == "translation" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ImageSetProp_ConditionalOption.decode(buf: buffer)
	local imageSetProp_ConditionalOption = ImageSetProp_ConditionalOption.new()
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
				imageSetProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				imageSetProp_ConditionalOption.kind = { type = "literal", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				imageSetProp_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				imageSetProp_ConditionalOption.kind = { type = "format", value = v.StringFormat.decode(buf2) }
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				imageSetProp_ConditionalOption.kind = { type = "translation", value = v.TranslationRef.decode(buf2) }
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

	return imageSetProp_ConditionalOption
end

function ImageSetProp_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		elseif self.kind.type == "format" then
			v2.format = self.kind.value:jsonEncode()
		elseif self.kind.type == "translation" then
			v2.translation = self.kind.value:jsonEncode()
		end
	end

	return v2
end

function ImageSetProp_ConditionalOption:jsonDecode()
	local imageSetProp_ConditionalOption = ImageSetProp_ConditionalOption.new()

	if self.condition ~= nil then
		imageSetProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		imageSetProp_ConditionalOption.kind = { type = "literal", value = self.literal }
	end

	if self.binding_path ~= nil then
		imageSetProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		imageSetProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	if self.format ~= nil then
		imageSetProp_ConditionalOption.kind = { type = "format", value = v.StringFormat.jsonDecode(self.format) }
	end

	if self.translation ~= nil then
		imageSetProp_ConditionalOption.kind = {
			type = "translation",
			value = v.TranslationRef.jsonDecode(self.translation),
		}
	end

	return imageSetProp_ConditionalOption
end

ImageSetProp_ConditionalOption.descriptor = {
	name = "ImageSetProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.ImageSetProp_ConditionalOption = ImageSetProp_ConditionalOption

typeRegistry.default:register(v.ImageSetProp_ConditionalOption)

local ImageSetProp_ConditionalOptions = {}
ImageSetProp_ConditionalOptions.__index = ImageSetProp_ConditionalOptions

function ImageSetProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, ImageSetProp_ConditionalOptions)
end

function ImageSetProp_ConditionalOptions:encode(): buffer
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

function ImageSetProp_ConditionalOptions.decode(buf: buffer)
	local imageSetProp_ConditionalOptions = ImageSetProp_ConditionalOptions.new()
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
				table.insert(imageSetProp_ConditionalOptions.options, v.ImageSetProp_ConditionalOption.decode(buf2))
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

	return imageSetProp_ConditionalOptions
end

function ImageSetProp_ConditionalOptions:jsonEncode()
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

function ImageSetProp_ConditionalOptions:jsonDecode()
	local imageSetProp_ConditionalOptions = ImageSetProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.ImageSetProp_ConditionalOption.jsonDecode(option))
		end

		imageSetProp_ConditionalOptions.options = options
	end

	return imageSetProp_ConditionalOptions
end

ImageSetProp_ConditionalOptions.descriptor = {
	name = "ImageSetProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.ImageSetProp_ConditionalOptions = ImageSetProp_ConditionalOptions

typeRegistry.default:register(v.ImageSetProp_ConditionalOptions)

local ColorProp = {}
ColorProp.__index = ColorProp

function ColorProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, ColorProp)
end

function ColorProp:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "token" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "conditional" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ColorProp.decode(buf: buffer)
	local colorProp = ColorProp.new()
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
				colorProp.kind = { type = "literal", value = buffer.tostring(buf2) }
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				colorProp.kind = { type = "token", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				colorProp.kind = { type = "conditional", value = v.ColorProp_ConditionalOptions.decode(buf2) }
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				colorProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return colorProp
end

function ColorProp:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value
		elseif self.kind.type == "token" then
			v2.token = self.kind.value
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function ColorProp.jsonDecode(data)
	local colorProp = ColorProp.new()

	if data.literal ~= nil then
		colorProp.kind = { type = "literal", value = data.literal }
	end

	if data.token ~= nil then
		colorProp.kind = { type = "token", value = data.token }
	end

	if data.conditional ~= nil then
		colorProp.kind = { type = "conditional", value = v.ColorProp_ConditionalOptions.jsonDecode(data.conditional) }
	end

	if data.binding_path ~= nil then
		colorProp.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		colorProp.kind = { type = "binding_path", value = data.bindingPath }
	end

	return colorProp
end

ColorProp.descriptor = {
	name = "ColorProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.ColorProp",
}

v.ColorProp = ColorProp

typeRegistry.default:register(v.ColorProp)

local ColorProp_ConditionalOption = {}
ColorProp_ConditionalOption.__index = ColorProp_ConditionalOption

function ColorProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, ColorProp_ConditionalOption)
end

function ColorProp_ConditionalOption:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.condition ~= nil then
		local buf = self.condition:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "token" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ColorProp_ConditionalOption.decode(buf: buffer)
	local colorProp_ConditionalOption = ColorProp_ConditionalOption.new()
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
				colorProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				colorProp_ConditionalOption.kind = { type = "literal", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				colorProp_ConditionalOption.kind = { type = "token", value = buffer.tostring(buf2) }
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				colorProp_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return colorProp_ConditionalOption
end

function ColorProp_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value
		elseif self.kind.type == "token" then
			v2.token = self.kind.value
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function ColorProp_ConditionalOption:jsonDecode()
	local colorProp_ConditionalOption = ColorProp_ConditionalOption.new()

	if self.condition ~= nil then
		colorProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		colorProp_ConditionalOption.kind = { type = "literal", value = self.literal }
	end

	if self.token ~= nil then
		colorProp_ConditionalOption.kind = { type = "token", value = self.token }
	end

	if self.binding_path ~= nil then
		colorProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		colorProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	return colorProp_ConditionalOption
end

ColorProp_ConditionalOption.descriptor = {
	name = "ColorProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.ColorProp_ConditionalOption = ColorProp_ConditionalOption

typeRegistry.default:register(v.ColorProp_ConditionalOption)

local ColorProp_ConditionalOptions = {}
ColorProp_ConditionalOptions.__index = ColorProp_ConditionalOptions

function ColorProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, ColorProp_ConditionalOptions)
end

function ColorProp_ConditionalOptions:encode(): buffer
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

function ColorProp_ConditionalOptions.decode(buf: buffer)
	local colorProp_ConditionalOptions = ColorProp_ConditionalOptions.new()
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
				table.insert(colorProp_ConditionalOptions.options, v.ColorProp_ConditionalOption.decode(buf2))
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

	return colorProp_ConditionalOptions
end

function ColorProp_ConditionalOptions:jsonEncode()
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

function ColorProp_ConditionalOptions:jsonDecode()
	local colorProp_ConditionalOptions = ColorProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.ColorProp_ConditionalOption.jsonDecode(option))
		end

		colorProp_ConditionalOptions.options = options
	end

	return colorProp_ConditionalOptions
end

ColorProp_ConditionalOptions.descriptor = {
	name = "ColorProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.ColorProp_ConditionalOptions = ColorProp_ConditionalOptions

typeRegistry.default:register(v.ColorProp_ConditionalOptions)

local TypographyProp = {}
TypographyProp.__index = TypographyProp

function TypographyProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, TypographyProp)
end

function TypographyProp:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "token" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "conditional" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function TypographyProp.decode(buf: buffer)
	local typographyProp = TypographyProp.new()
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
				typographyProp.kind = { type = "token", value = buffer.tostring(buf2) }
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				typographyProp.kind = { type = "conditional", value = v.TypographyProp_ConditionalOptions.decode(buf2) }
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

	return typographyProp
end

function TypographyProp:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "token" then
			v2.token = self.kind.value
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		end
	end

	return v2
end

function TypographyProp.jsonDecode(value)
	local typographyProp = TypographyProp.new()

	if value.token ~= nil then
		typographyProp.kind = { type = "token", value = value.token }
	end

	if value.conditional ~= nil then
		typographyProp.kind = {
			type = "conditional",
			value = v.TypographyProp_ConditionalOptions.jsonDecode(value.conditional),
		}
	end

	return typographyProp
end

TypographyProp.descriptor = {
	name = "TypographyProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.TypographyProp",
}

v.TypographyProp = TypographyProp

typeRegistry.default:register(v.TypographyProp)

local TypographyProp_ConditionalOption = {}
TypographyProp_ConditionalOption.__index = TypographyProp_ConditionalOption

function TypographyProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, TypographyProp_ConditionalOption)
end

function TypographyProp_ConditionalOption:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.condition ~= nil then
		local buf = self.condition:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.kind ~= nil and self.kind.type == "token" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.kind.value)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function TypographyProp_ConditionalOption.decode(buf: buffer)
	local typographyProp_ConditionalOption = TypographyProp_ConditionalOption.new()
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
				typographyProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				typographyProp_ConditionalOption.kind = { type = "token", value = buffer.tostring(buf2) }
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

	return typographyProp_ConditionalOption
end

function TypographyProp_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil and self.kind.type == "token" then
		v2.token = self.kind.value
	end

	return v2
end

function TypographyProp_ConditionalOption:jsonDecode()
	local typographyProp_ConditionalOption = TypographyProp_ConditionalOption.new()

	if self.condition ~= nil then
		typographyProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.token ~= nil then
		typographyProp_ConditionalOption.kind = { type = "token", value = self.token }
	end

	return typographyProp_ConditionalOption
end

TypographyProp_ConditionalOption.descriptor = {
	name = "TypographyProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.TypographyProp_ConditionalOption = TypographyProp_ConditionalOption

typeRegistry.default:register(v.TypographyProp_ConditionalOption)

local TypographyProp_ConditionalOptions = {}
TypographyProp_ConditionalOptions.__index = TypographyProp_ConditionalOptions

function TypographyProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, TypographyProp_ConditionalOptions)
end

function TypographyProp_ConditionalOptions:encode(): buffer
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

function TypographyProp_ConditionalOptions.decode(buf: buffer)
	local typographyProp_ConditionalOptions = TypographyProp_ConditionalOptions.new()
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
				table.insert(typographyProp_ConditionalOptions.options, v.TypographyProp_ConditionalOption.decode(buf2))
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

	return typographyProp_ConditionalOptions
end

function TypographyProp_ConditionalOptions:jsonEncode()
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

function TypographyProp_ConditionalOptions:jsonDecode()
	local typographyProp_ConditionalOptions = TypographyProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.TypographyProp_ConditionalOption.jsonDecode(option))
		end

		typographyProp_ConditionalOptions.options = options
	end

	return typographyProp_ConditionalOptions
end

TypographyProp_ConditionalOptions.descriptor = {
	name = "TypographyProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.TypographyProp_ConditionalOptions = TypographyProp_ConditionalOptions

typeRegistry.default:register(v.TypographyProp_ConditionalOptions)

local TypographyFontProp = {}
TypographyFontProp.__index = TypographyFontProp

function TypographyFontProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, TypographyFontProp)
end

function TypographyFontProp:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "token" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "conditional" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function TypographyFontProp.decode(buf: buffer)
	local typographyFontProp = TypographyFontProp.new()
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
				typographyFontProp.kind = { type = "token", value = buffer.tostring(buf2) }
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				typographyFontProp.kind = {
					type = "conditional",
					value = v.TypographyFontProp_ConditionalOptions.decode(buf2),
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

	return typographyFontProp
end

function TypographyFontProp:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "token" then
			v2.token = self.kind.value
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		end
	end

	return v2
end

function TypographyFontProp.jsonDecode(value)
	local typographyFontProp = TypographyFontProp.new()

	if value.token ~= nil then
		typographyFontProp.kind = { type = "token", value = value.token }
	end

	if value.conditional ~= nil then
		typographyFontProp.kind = {
			type = "conditional",
			value = v.TypographyFontProp_ConditionalOptions.jsonDecode(value.conditional),
		}
	end

	return typographyFontProp
end

TypographyFontProp.descriptor = {
	name = "TypographyFontProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.TypographyFontProp",
}

v.TypographyFontProp = TypographyFontProp

typeRegistry.default:register(v.TypographyFontProp)

local TypographyFontProp_ConditionalOption = {}
TypographyFontProp_ConditionalOption.__index = TypographyFontProp_ConditionalOption

function TypographyFontProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, TypographyFontProp_ConditionalOption)
end

function TypographyFontProp_ConditionalOption:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.condition ~= nil then
		local buf = self.condition:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.kind ~= nil and self.kind.type == "token" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.kind.value)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function TypographyFontProp_ConditionalOption.decode(buf: buffer)
	local typographyFontProp_ConditionalOption = TypographyFontProp_ConditionalOption.new()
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
				typographyFontProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				typographyFontProp_ConditionalOption.kind = { type = "token", value = buffer.tostring(buf2) }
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

	return typographyFontProp_ConditionalOption
end

function TypographyFontProp_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil and self.kind.type == "token" then
		v2.token = self.kind.value
	end

	return v2
end

function TypographyFontProp_ConditionalOption:jsonDecode()
	local typographyFontProp_ConditionalOption = TypographyFontProp_ConditionalOption.new()

	if self.condition ~= nil then
		typographyFontProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.token ~= nil then
		typographyFontProp_ConditionalOption.kind = { type = "token", value = self.token }
	end

	return typographyFontProp_ConditionalOption
end

TypographyFontProp_ConditionalOption.descriptor = {
	name = "TypographyFontProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.TypographyFontProp_ConditionalOption = TypographyFontProp_ConditionalOption

typeRegistry.default:register(v.TypographyFontProp_ConditionalOption)

local TypographyFontProp_ConditionalOptions = {}
TypographyFontProp_ConditionalOptions.__index = TypographyFontProp_ConditionalOptions

function TypographyFontProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, TypographyFontProp_ConditionalOptions)
end

function TypographyFontProp_ConditionalOptions:encode(): buffer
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

function TypographyFontProp_ConditionalOptions.decode(buf: buffer)
	local typographyFontProp_ConditionalOptions = TypographyFontProp_ConditionalOptions.new()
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
					typographyFontProp_ConditionalOptions.options,
					v.TypographyFontProp_ConditionalOption.decode(buf2)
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

	return typographyFontProp_ConditionalOptions
end

function TypographyFontProp_ConditionalOptions:jsonEncode()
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

function TypographyFontProp_ConditionalOptions:jsonDecode()
	local typographyFontProp_ConditionalOptions = TypographyFontProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.TypographyFontProp_ConditionalOption.jsonDecode(option))
		end

		typographyFontProp_ConditionalOptions.options = options
	end

	return typographyFontProp_ConditionalOptions
end

TypographyFontProp_ConditionalOptions.descriptor = {
	name = "TypographyFontProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.TypographyFontProp_ConditionalOptions = TypographyFontProp_ConditionalOptions

typeRegistry.default:register(v.TypographyFontProp_ConditionalOptions)

local ColorStyleProp = {}
ColorStyleProp.__index = ColorStyleProp

function ColorStyleProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, ColorStyleProp)
end

function ColorStyleProp:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "token" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "conditional" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ColorStyleProp.decode(buf: buffer)
	local colorStyleProp = ColorStyleProp.new()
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
				colorStyleProp.kind = { type = "token", value = buffer.tostring(buf2) }
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				colorStyleProp.kind = { type = "conditional", value = v.ColorStyleProp_ConditionalOptions.decode(buf2) }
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

	return colorStyleProp
end

function ColorStyleProp:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "token" then
			v2.token = self.kind.value
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		end
	end

	return v2
end

function ColorStyleProp.jsonDecode(value)
	local colorStyleProp = ColorStyleProp.new()

	if value.token ~= nil then
		colorStyleProp.kind = { type = "token", value = value.token }
	end

	if value.conditional ~= nil then
		colorStyleProp.kind = {
			type = "conditional",
			value = v.ColorStyleProp_ConditionalOptions.jsonDecode(value.conditional),
		}
	end

	return colorStyleProp
end

ColorStyleProp.descriptor = {
	name = "ColorStyleProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.ColorStyleProp",
}

v.ColorStyleProp = ColorStyleProp

typeRegistry.default:register(v.ColorStyleProp)

local ColorStyleProp_ConditionalOption = {}
ColorStyleProp_ConditionalOption.__index = ColorStyleProp_ConditionalOption

function ColorStyleProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, ColorStyleProp_ConditionalOption)
end

function ColorStyleProp_ConditionalOption:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.condition ~= nil then
		local buf = self.condition:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.kind ~= nil and self.kind.type == "token" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.kind.value)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ColorStyleProp_ConditionalOption.decode(buf: buffer)
	local colorStyleProp_ConditionalOption = ColorStyleProp_ConditionalOption.new()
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
				colorStyleProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				colorStyleProp_ConditionalOption.kind = { type = "token", value = buffer.tostring(buf2) }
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

	return colorStyleProp_ConditionalOption
end

function ColorStyleProp_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil and self.kind.type == "token" then
		v2.token = self.kind.value
	end

	return v2
end

function ColorStyleProp_ConditionalOption:jsonDecode()
	local colorStyleProp_ConditionalOption = ColorStyleProp_ConditionalOption.new()

	if self.condition ~= nil then
		colorStyleProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.token ~= nil then
		colorStyleProp_ConditionalOption.kind = { type = "token", value = self.token }
	end

	return colorStyleProp_ConditionalOption
end

ColorStyleProp_ConditionalOption.descriptor = {
	name = "ColorStyleProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.ColorStyleProp_ConditionalOption = ColorStyleProp_ConditionalOption

typeRegistry.default:register(v.ColorStyleProp_ConditionalOption)

local ColorStyleProp_ConditionalOptions = {}
ColorStyleProp_ConditionalOptions.__index = ColorStyleProp_ConditionalOptions

function ColorStyleProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, ColorStyleProp_ConditionalOptions)
end

function ColorStyleProp_ConditionalOptions:encode(): buffer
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

function ColorStyleProp_ConditionalOptions.decode(buf: buffer)
	local colorStyleProp_ConditionalOptions = ColorStyleProp_ConditionalOptions.new()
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
				table.insert(colorStyleProp_ConditionalOptions.options, v.ColorStyleProp_ConditionalOption.decode(buf2))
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

	return colorStyleProp_ConditionalOptions
end

function ColorStyleProp_ConditionalOptions:jsonEncode()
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

function ColorStyleProp_ConditionalOptions:jsonDecode()
	local colorStyleProp_ConditionalOptions = ColorStyleProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.ColorStyleProp_ConditionalOption.jsonDecode(option))
		end

		colorStyleProp_ConditionalOptions.options = options
	end

	return colorStyleProp_ConditionalOptions
end

ColorStyleProp_ConditionalOptions.descriptor = {
	name = "ColorStyleProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.ColorStyleProp_ConditionalOptions = ColorStyleProp_ConditionalOptions

typeRegistry.default:register(v.ColorStyleProp_ConditionalOptions)

local FillBehaviorProp = {}
FillBehaviorProp.__index = FillBehaviorProp

function FillBehaviorProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, FillBehaviorProp)
end

function FillBehaviorProp:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "conditional" then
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

function FillBehaviorProp.decode(buf: buffer)
	local fillBehaviorProp = FillBehaviorProp.new()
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
				fillBehaviorProp.kind = { type = "literal", value = buffer.tostring(buf2) }
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				fillBehaviorProp.kind = {
					type = "conditional",
					value = v.FillBehaviorProp_ConditionalOptions.decode(buf2),
				}
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				fillBehaviorProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return fillBehaviorProp
end

function FillBehaviorProp:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function FillBehaviorProp.jsonDecode(data)
	local fillBehaviorProp = FillBehaviorProp.new()

	if data.literal ~= nil then
		fillBehaviorProp.kind = { type = "literal", value = data.literal }
	end

	if data.conditional ~= nil then
		fillBehaviorProp.kind = {
			type = "conditional",
			value = v.FillBehaviorProp_ConditionalOptions.jsonDecode(data.conditional),
		}
	end

	if data.binding_path ~= nil then
		fillBehaviorProp.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		fillBehaviorProp.kind = { type = "binding_path", value = data.bindingPath }
	end

	return fillBehaviorProp
end

FillBehaviorProp.descriptor = {
	name = "FillBehaviorProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.FillBehaviorProp",
}

v.FillBehaviorProp = FillBehaviorProp

typeRegistry.default:register(v.FillBehaviorProp)

local FillBehaviorProp_ConditionalOption = {}
FillBehaviorProp_ConditionalOption.__index = FillBehaviorProp_ConditionalOption

function FillBehaviorProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, FillBehaviorProp_ConditionalOption)
end

function FillBehaviorProp_ConditionalOption:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.condition ~= nil then
		local buf = self.condition:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function FillBehaviorProp_ConditionalOption.decode(buf: buffer)
	local fillBehaviorProp_ConditionalOption = FillBehaviorProp_ConditionalOption.new()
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
				fillBehaviorProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				fillBehaviorProp_ConditionalOption.kind = { type = "literal", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				fillBehaviorProp_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return fillBehaviorProp_ConditionalOption
end

function FillBehaviorProp_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function FillBehaviorProp_ConditionalOption:jsonDecode()
	local fillBehaviorProp_ConditionalOption = FillBehaviorProp_ConditionalOption.new()

	if self.condition ~= nil then
		fillBehaviorProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		fillBehaviorProp_ConditionalOption.kind = { type = "literal", value = self.literal }
	end

	if self.binding_path ~= nil then
		fillBehaviorProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		fillBehaviorProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	return fillBehaviorProp_ConditionalOption
end

FillBehaviorProp_ConditionalOption.descriptor = {
	name = "FillBehaviorProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.FillBehaviorProp_ConditionalOption = FillBehaviorProp_ConditionalOption

typeRegistry.default:register(v.FillBehaviorProp_ConditionalOption)

local FillBehaviorProp_ConditionalOptions = {}
FillBehaviorProp_ConditionalOptions.__index = FillBehaviorProp_ConditionalOptions

function FillBehaviorProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, FillBehaviorProp_ConditionalOptions)
end

function FillBehaviorProp_ConditionalOptions:encode(): buffer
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

function FillBehaviorProp_ConditionalOptions.decode(buf: buffer)
	local fillBehaviorProp_ConditionalOptions = FillBehaviorProp_ConditionalOptions.new()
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
					fillBehaviorProp_ConditionalOptions.options,
					v.FillBehaviorProp_ConditionalOption.decode(buf2)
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

	return fillBehaviorProp_ConditionalOptions
end

function FillBehaviorProp_ConditionalOptions:jsonEncode()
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

function FillBehaviorProp_ConditionalOptions:jsonDecode()
	local fillBehaviorProp_ConditionalOptions = FillBehaviorProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.FillBehaviorProp_ConditionalOption.jsonDecode(option))
		end

		fillBehaviorProp_ConditionalOptions.options = options
	end

	return fillBehaviorProp_ConditionalOptions
end

FillBehaviorProp_ConditionalOptions.descriptor = {
	name = "FillBehaviorProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.FillBehaviorProp_ConditionalOptions = FillBehaviorProp_ConditionalOptions

typeRegistry.default:register(v.FillBehaviorProp_ConditionalOptions)

local InputSizeProp = {}
InputSizeProp.__index = InputSizeProp

function InputSizeProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, InputSizeProp)
end

function InputSizeProp:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "conditional" then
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

function InputSizeProp.decode(buf: buffer)
	local inputSizeProp = InputSizeProp.new()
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
				inputSizeProp.kind = { type = "literal", value = buffer.tostring(buf2) }
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				inputSizeProp.kind = { type = "conditional", value = v.InputSizeProp_ConditionalOptions.decode(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				inputSizeProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return inputSizeProp
end

function InputSizeProp:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function InputSizeProp.jsonDecode(data)
	local inputSizeProp = InputSizeProp.new()

	if data.literal ~= nil then
		inputSizeProp.kind = { type = "literal", value = data.literal }
	end

	if data.conditional ~= nil then
		inputSizeProp.kind = {
			type = "conditional",
			value = v.InputSizeProp_ConditionalOptions.jsonDecode(data.conditional),
		}
	end

	if data.binding_path ~= nil then
		inputSizeProp.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		inputSizeProp.kind = { type = "binding_path", value = data.bindingPath }
	end

	return inputSizeProp
end

InputSizeProp.descriptor = {
	name = "InputSizeProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.InputSizeProp",
}

v.InputSizeProp = InputSizeProp

typeRegistry.default:register(v.InputSizeProp)

local InputSizeProp_ConditionalOption = {}
InputSizeProp_ConditionalOption.__index = InputSizeProp_ConditionalOption

function InputSizeProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, InputSizeProp_ConditionalOption)
end

function InputSizeProp_ConditionalOption:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.condition ~= nil then
		local buf = self.condition:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function InputSizeProp_ConditionalOption.decode(buf: buffer)
	local inputSizeProp_ConditionalOption = InputSizeProp_ConditionalOption.new()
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
				inputSizeProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				inputSizeProp_ConditionalOption.kind = { type = "literal", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				inputSizeProp_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return inputSizeProp_ConditionalOption
end

function InputSizeProp_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function InputSizeProp_ConditionalOption:jsonDecode()
	local inputSizeProp_ConditionalOption = InputSizeProp_ConditionalOption.new()

	if self.condition ~= nil then
		inputSizeProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		inputSizeProp_ConditionalOption.kind = { type = "literal", value = self.literal }
	end

	if self.binding_path ~= nil then
		inputSizeProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		inputSizeProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	return inputSizeProp_ConditionalOption
end

InputSizeProp_ConditionalOption.descriptor = {
	name = "InputSizeProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.InputSizeProp_ConditionalOption = InputSizeProp_ConditionalOption

typeRegistry.default:register(v.InputSizeProp_ConditionalOption)

local InputSizeProp_ConditionalOptions = {}
InputSizeProp_ConditionalOptions.__index = InputSizeProp_ConditionalOptions

function InputSizeProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, InputSizeProp_ConditionalOptions)
end

function InputSizeProp_ConditionalOptions:encode(): buffer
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

function InputSizeProp_ConditionalOptions.decode(buf: buffer)
	local inputSizeProp_ConditionalOptions = InputSizeProp_ConditionalOptions.new()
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
				table.insert(inputSizeProp_ConditionalOptions.options, v.InputSizeProp_ConditionalOption.decode(buf2))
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

	return inputSizeProp_ConditionalOptions
end

function InputSizeProp_ConditionalOptions:jsonEncode()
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

function InputSizeProp_ConditionalOptions:jsonDecode()
	local inputSizeProp_ConditionalOptions = InputSizeProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.InputSizeProp_ConditionalOption.jsonDecode(option))
		end

		inputSizeProp_ConditionalOptions.options = options
	end

	return inputSizeProp_ConditionalOptions
end

InputSizeProp_ConditionalOptions.descriptor = {
	name = "InputSizeProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.InputSizeProp_ConditionalOptions = InputSizeProp_ConditionalOptions

typeRegistry.default:register(v.InputSizeProp_ConditionalOptions)

local UDimProp = {}
UDimProp.__index = UDimProp

function UDimProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, UDimProp)
end

function UDimProp:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "token" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "conditional" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function UDimProp.decode(buf: buffer)
	local udimProp = UDimProp.new()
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
				udimProp.kind = { type = "literal", value = buffer.tostring(buf2) }
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				udimProp.kind = { type = "token", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				udimProp.kind = { type = "conditional", value = v.UDimProp_ConditionalOptions.decode(buf2) }
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				udimProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return udimProp
end

function UDimProp:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value
		elseif self.kind.type == "token" then
			v2.token = self.kind.value
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function UDimProp.jsonDecode(data)
	local udimProp = UDimProp.new()

	if data.literal ~= nil then
		udimProp.kind = { type = "literal", value = data.literal }
	end

	if data.token ~= nil then
		udimProp.kind = { type = "token", value = data.token }
	end

	if data.conditional ~= nil then
		udimProp.kind = { type = "conditional", value = v.UDimProp_ConditionalOptions.jsonDecode(data.conditional) }
	end

	if data.binding_path ~= nil then
		udimProp.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		udimProp.kind = { type = "binding_path", value = data.bindingPath }
	end

	return udimProp
end

UDimProp.descriptor = {
	name = "UDimProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.UDimProp",
}

v.UDimProp = UDimProp

typeRegistry.default:register(v.UDimProp)

local UDimProp_ConditionalOption = {}
UDimProp_ConditionalOption.__index = UDimProp_ConditionalOption

function UDimProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, UDimProp_ConditionalOption)
end

function UDimProp_ConditionalOption:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.condition ~= nil then
		local buf = self.condition:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "token" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function UDimProp_ConditionalOption.decode(buf: buffer)
	local udimProp_ConditionalOption = UDimProp_ConditionalOption.new()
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
				udimProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				udimProp_ConditionalOption.kind = { type = "literal", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				udimProp_ConditionalOption.kind = { type = "token", value = buffer.tostring(buf2) }
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				udimProp_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return udimProp_ConditionalOption
end

function UDimProp_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value
		elseif self.kind.type == "token" then
			v2.token = self.kind.value
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function UDimProp_ConditionalOption:jsonDecode()
	local udimProp_ConditionalOption = UDimProp_ConditionalOption.new()

	if self.condition ~= nil then
		udimProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		udimProp_ConditionalOption.kind = { type = "literal", value = self.literal }
	end

	if self.token ~= nil then
		udimProp_ConditionalOption.kind = { type = "token", value = self.token }
	end

	if self.binding_path ~= nil then
		udimProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		udimProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	return udimProp_ConditionalOption
end

UDimProp_ConditionalOption.descriptor = {
	name = "UDimProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.UDimProp_ConditionalOption = UDimProp_ConditionalOption

typeRegistry.default:register(v.UDimProp_ConditionalOption)

local UDimProp_ConditionalOptions = {}
UDimProp_ConditionalOptions.__index = UDimProp_ConditionalOptions

function UDimProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, UDimProp_ConditionalOptions)
end

function UDimProp_ConditionalOptions:encode(): buffer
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

function UDimProp_ConditionalOptions.decode(buf: buffer)
	local udimProp_ConditionalOptions = UDimProp_ConditionalOptions.new()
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
				table.insert(udimProp_ConditionalOptions.options, v.UDimProp_ConditionalOption.decode(buf2))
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

	return udimProp_ConditionalOptions
end

function UDimProp_ConditionalOptions:jsonEncode()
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

function UDimProp_ConditionalOptions:jsonDecode()
	local udimProp_ConditionalOptions = UDimProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.UDimProp_ConditionalOption.jsonDecode(option))
		end

		udimProp_ConditionalOptions.options = options
	end

	return udimProp_ConditionalOptions
end

UDimProp_ConditionalOptions.descriptor = {
	name = "UDimProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.UDimProp_ConditionalOptions = UDimProp_ConditionalOptions

typeRegistry.default:register(v.UDimProp_ConditionalOptions)

local UDim2Prop = {}
UDim2Prop.__index = UDim2Prop

function UDim2Prop.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, UDim2Prop)
end

function UDim2Prop:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "token" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "conditional" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function UDim2Prop.decode(buf: buffer)
	local udim2Prop = UDim2Prop.new()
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
				udim2Prop.kind = { type = "literal", value = buffer.tostring(buf2) }
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				udim2Prop.kind = { type = "token", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				udim2Prop.kind = { type = "conditional", value = v.UDim2Prop_ConditionalOptions.decode(buf2) }
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				udim2Prop.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return udim2Prop
end

function UDim2Prop:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value
		elseif self.kind.type == "token" then
			v2.token = self.kind.value
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function UDim2Prop.jsonDecode(data)
	local udim2Prop = UDim2Prop.new()

	if data.literal ~= nil then
		udim2Prop.kind = { type = "literal", value = data.literal }
	end

	if data.token ~= nil then
		udim2Prop.kind = { type = "token", value = data.token }
	end

	if data.conditional ~= nil then
		udim2Prop.kind = { type = "conditional", value = v.UDim2Prop_ConditionalOptions.jsonDecode(data.conditional) }
	end

	if data.binding_path ~= nil then
		udim2Prop.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		udim2Prop.kind = { type = "binding_path", value = data.bindingPath }
	end

	return udim2Prop
end

UDim2Prop.descriptor = {
	name = "UDim2Prop",
	fullName = "roblox.apppageplatform.shared.v1beta1.UDim2Prop",
}

v.UDim2Prop = UDim2Prop

typeRegistry.default:register(v.UDim2Prop)

local UDim2Prop_ConditionalOption = {}
UDim2Prop_ConditionalOption.__index = UDim2Prop_ConditionalOption

function UDim2Prop_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, UDim2Prop_ConditionalOption)
end

function UDim2Prop_ConditionalOption:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.condition ~= nil then
		local buf = self.condition:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "token" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function UDim2Prop_ConditionalOption.decode(buf: buffer)
	local udim2Prop_ConditionalOption = UDim2Prop_ConditionalOption.new()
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
				udim2Prop_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				udim2Prop_ConditionalOption.kind = { type = "literal", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				udim2Prop_ConditionalOption.kind = { type = "token", value = buffer.tostring(buf2) }
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				udim2Prop_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return udim2Prop_ConditionalOption
end

function UDim2Prop_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value
		elseif self.kind.type == "token" then
			v2.token = self.kind.value
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function UDim2Prop_ConditionalOption:jsonDecode()
	local udim2Prop_ConditionalOption = UDim2Prop_ConditionalOption.new()

	if self.condition ~= nil then
		udim2Prop_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		udim2Prop_ConditionalOption.kind = { type = "literal", value = self.literal }
	end

	if self.token ~= nil then
		udim2Prop_ConditionalOption.kind = { type = "token", value = self.token }
	end

	if self.binding_path ~= nil then
		udim2Prop_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		udim2Prop_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	return udim2Prop_ConditionalOption
end

UDim2Prop_ConditionalOption.descriptor = {
	name = "UDim2Prop_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.UDim2Prop_ConditionalOption = UDim2Prop_ConditionalOption

typeRegistry.default:register(v.UDim2Prop_ConditionalOption)

local UDim2Prop_ConditionalOptions = {}
UDim2Prop_ConditionalOptions.__index = UDim2Prop_ConditionalOptions

function UDim2Prop_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, UDim2Prop_ConditionalOptions)
end

function UDim2Prop_ConditionalOptions:encode(): buffer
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

function UDim2Prop_ConditionalOptions.decode(buf: buffer)
	local udim2Prop_ConditionalOptions = UDim2Prop_ConditionalOptions.new()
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
				table.insert(udim2Prop_ConditionalOptions.options, v.UDim2Prop_ConditionalOption.decode(buf2))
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

	return udim2Prop_ConditionalOptions
end

function UDim2Prop_ConditionalOptions:jsonEncode()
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

function UDim2Prop_ConditionalOptions:jsonDecode()
	local udim2Prop_ConditionalOptions = UDim2Prop_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.UDim2Prop_ConditionalOption.jsonDecode(option))
		end

		udim2Prop_ConditionalOptions.options = options
	end

	return udim2Prop_ConditionalOptions
end

UDim2Prop_ConditionalOptions.descriptor = {
	name = "UDim2Prop_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.UDim2Prop_ConditionalOptions = UDim2Prop_ConditionalOptions

typeRegistry.default:register(v.UDim2Prop_ConditionalOptions)

local Vector2Prop = {}
Vector2Prop.__index = Vector2Prop

function Vector2Prop.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, Vector2Prop)
end

function Vector2Prop:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "token" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "conditional" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function Vector2Prop.decode(buf: buffer)
	local vector2Prop = Vector2Prop.new()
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
				vector2Prop.kind = { type = "literal", value = buffer.tostring(buf2) }
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				vector2Prop.kind = { type = "token", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				vector2Prop.kind = { type = "conditional", value = v.Vector2Prop_ConditionalOptions.decode(buf2) }
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				vector2Prop.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return vector2Prop
end

function Vector2Prop:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value
		elseif self.kind.type == "token" then
			v2.token = self.kind.value
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function Vector2Prop.jsonDecode(data)
	local vector2Prop = Vector2Prop.new()

	if data.literal ~= nil then
		vector2Prop.kind = { type = "literal", value = data.literal }
	end

	if data.token ~= nil then
		vector2Prop.kind = { type = "token", value = data.token }
	end

	if data.conditional ~= nil then
		vector2Prop.kind = {
			type = "conditional",
			value = v.Vector2Prop_ConditionalOptions.jsonDecode(data.conditional),
		}
	end

	if data.binding_path ~= nil then
		vector2Prop.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		vector2Prop.kind = { type = "binding_path", value = data.bindingPath }
	end

	return vector2Prop
end

Vector2Prop.descriptor = {
	name = "Vector2Prop",
	fullName = "roblox.apppageplatform.shared.v1beta1.Vector2Prop",
}

v.Vector2Prop = Vector2Prop

typeRegistry.default:register(v.Vector2Prop)

local Vector2Prop_ConditionalOption = {}
Vector2Prop_ConditionalOption.__index = Vector2Prop_ConditionalOption

function Vector2Prop_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, Vector2Prop_ConditionalOption)
end

function Vector2Prop_ConditionalOption:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.condition ~= nil then
		local buf = self.condition:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "token" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function Vector2Prop_ConditionalOption.decode(buf: buffer)
	local vector2Prop_ConditionalOption = Vector2Prop_ConditionalOption.new()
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
				vector2Prop_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				vector2Prop_ConditionalOption.kind = { type = "literal", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				vector2Prop_ConditionalOption.kind = { type = "token", value = buffer.tostring(buf2) }
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				vector2Prop_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return vector2Prop_ConditionalOption
end

function Vector2Prop_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value
		elseif self.kind.type == "token" then
			v2.token = self.kind.value
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function Vector2Prop_ConditionalOption:jsonDecode()
	local vector2Prop_ConditionalOption = Vector2Prop_ConditionalOption.new()

	if self.condition ~= nil then
		vector2Prop_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		vector2Prop_ConditionalOption.kind = { type = "literal", value = self.literal }
	end

	if self.token ~= nil then
		vector2Prop_ConditionalOption.kind = { type = "token", value = self.token }
	end

	if self.binding_path ~= nil then
		vector2Prop_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		vector2Prop_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	return vector2Prop_ConditionalOption
end

Vector2Prop_ConditionalOption.descriptor = {
	name = "Vector2Prop_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.Vector2Prop_ConditionalOption = Vector2Prop_ConditionalOption

typeRegistry.default:register(v.Vector2Prop_ConditionalOption)

local Vector2Prop_ConditionalOptions = {}
Vector2Prop_ConditionalOptions.__index = Vector2Prop_ConditionalOptions

function Vector2Prop_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, Vector2Prop_ConditionalOptions)
end

function Vector2Prop_ConditionalOptions:encode(): buffer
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

function Vector2Prop_ConditionalOptions.decode(buf: buffer)
	local vector2Prop_ConditionalOptions = Vector2Prop_ConditionalOptions.new()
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
				table.insert(vector2Prop_ConditionalOptions.options, v.Vector2Prop_ConditionalOption.decode(buf2))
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

	return vector2Prop_ConditionalOptions
end

function Vector2Prop_ConditionalOptions:jsonEncode()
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

function Vector2Prop_ConditionalOptions:jsonDecode()
	local vector2Prop_ConditionalOptions = Vector2Prop_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.Vector2Prop_ConditionalOption.jsonDecode(option))
		end

		vector2Prop_ConditionalOptions.options = options
	end

	return vector2Prop_ConditionalOptions
end

Vector2Prop_ConditionalOptions.descriptor = {
	name = "Vector2Prop_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.Vector2Prop_ConditionalOptions = Vector2Prop_ConditionalOptions

typeRegistry.default:register(v.Vector2Prop_ConditionalOptions)

local IconProp = {}
IconProp.__index = IconProp

function IconProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, IconProp)
end

function IconProp:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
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

function IconProp.decode(buf: buffer)
	local iconProp = IconProp.new()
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
				iconProp.kind = { type = "literal", value = buffer.tostring(buf2) }
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				iconProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				iconProp.kind = { type = "conditional", value = v.IconProp_ConditionalOptions.decode(buf2) }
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

	return iconProp
end

function IconProp:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		end
	end

	return v2
end

function IconProp.jsonDecode(data)
	local iconProp = IconProp.new()

	if data.literal ~= nil then
		iconProp.kind = { type = "literal", value = data.literal }
	end

	if data.binding_path ~= nil then
		iconProp.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		iconProp.kind = { type = "binding_path", value = data.bindingPath }
	end

	if data.conditional ~= nil then
		iconProp.kind = { type = "conditional", value = v.IconProp_ConditionalOptions.jsonDecode(data.conditional) }
	end

	return iconProp
end

IconProp.descriptor = {
	name = "IconProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.IconProp",
}

v.IconProp = IconProp

typeRegistry.default:register(v.IconProp)

local IconProp_ConditionalOption = {}
IconProp_ConditionalOption.__index = IconProp_ConditionalOption

function IconProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, IconProp_ConditionalOption)
end

function IconProp_ConditionalOption:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.condition ~= nil then
		local buf = self.condition:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function IconProp_ConditionalOption.decode(buf: buffer)
	local iconProp_ConditionalOption = IconProp_ConditionalOption.new()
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
				iconProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				iconProp_ConditionalOption.kind = { type = "literal", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				iconProp_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return iconProp_ConditionalOption
end

function IconProp_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function IconProp_ConditionalOption:jsonDecode()
	local iconProp_ConditionalOption = IconProp_ConditionalOption.new()

	if self.condition ~= nil then
		iconProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		iconProp_ConditionalOption.kind = { type = "literal", value = self.literal }
	end

	if self.binding_path ~= nil then
		iconProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		iconProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	return iconProp_ConditionalOption
end

IconProp_ConditionalOption.descriptor = {
	name = "IconProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.IconProp_ConditionalOption = IconProp_ConditionalOption

typeRegistry.default:register(v.IconProp_ConditionalOption)

local IconProp_ConditionalOptions = {}
IconProp_ConditionalOptions.__index = IconProp_ConditionalOptions

function IconProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, IconProp_ConditionalOptions)
end

function IconProp_ConditionalOptions:encode(): buffer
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

function IconProp_ConditionalOptions.decode(buf: buffer)
	local iconProp_ConditionalOptions = IconProp_ConditionalOptions.new()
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
				table.insert(iconProp_ConditionalOptions.options, v.IconProp_ConditionalOption.decode(buf2))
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

	return iconProp_ConditionalOptions
end

function IconProp_ConditionalOptions:jsonEncode()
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

function IconProp_ConditionalOptions:jsonDecode()
	local iconProp_ConditionalOptions = IconProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.IconProp_ConditionalOption.jsonDecode(option))
		end

		iconProp_ConditionalOptions.options = options
	end

	return iconProp_ConditionalOptions
end

IconProp_ConditionalOptions.descriptor = {
	name = "IconProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.IconProp_ConditionalOptions = IconProp_ConditionalOptions

typeRegistry.default:register(v.IconProp_ConditionalOptions)

local FoundationIconConfigProp = {}
FoundationIconConfigProp.__index = FoundationIconConfigProp

function FoundationIconConfigProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, FoundationIconConfigProp)
end

function FoundationIconConfigProp:encode(): buffer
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

function FoundationIconConfigProp.decode(buf: buffer)
	local foundationIconConfigProp = FoundationIconConfigProp.new()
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
				foundationIconConfigProp.kind = {
					type = "literal",
					value = v.FoundationIconConfigProp_FoundationIconConfig.decode(buf2),
				}
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				foundationIconConfigProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				foundationIconConfigProp.kind = {
					type = "conditional",
					value = v.FoundationIconConfigProp_ConditionalOptions.decode(buf2),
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

	return foundationIconConfigProp
end

function FoundationIconConfigProp:jsonEncode()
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

function FoundationIconConfigProp.jsonDecode(data)
	local foundationIconConfigProp = FoundationIconConfigProp.new()

	if data.literal ~= nil then
		foundationIconConfigProp.kind = {
			type = "literal",
			value = v.FoundationIconConfigProp_FoundationIconConfig.jsonDecode(data.literal),
		}
	end

	if data.binding_path ~= nil then
		foundationIconConfigProp.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		foundationIconConfigProp.kind = { type = "binding_path", value = data.bindingPath }
	end

	if data.conditional ~= nil then
		foundationIconConfigProp.kind = {
			type = "conditional",
			value = v.FoundationIconConfigProp_ConditionalOptions.jsonDecode(data.conditional),
		}
	end

	return foundationIconConfigProp
end

FoundationIconConfigProp.descriptor = {
	name = "FoundationIconConfigProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.FoundationIconConfigProp",
}

v.FoundationIconConfigProp = FoundationIconConfigProp

typeRegistry.default:register(v.FoundationIconConfigProp)

local FoundationIconConfigProp_ConditionalOption = {}
FoundationIconConfigProp_ConditionalOption.__index = FoundationIconConfigProp_ConditionalOption

function FoundationIconConfigProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, FoundationIconConfigProp_ConditionalOption)
end

function FoundationIconConfigProp_ConditionalOption:encode(): buffer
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

function FoundationIconConfigProp_ConditionalOption.decode(buf: buffer)
	local foundationIconConfigProp_ConditionalOption = FoundationIconConfigProp_ConditionalOption.new()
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
				foundationIconConfigProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				foundationIconConfigProp_ConditionalOption.kind = {
					type = "literal",
					value = v.FoundationIconConfigProp_FoundationIconConfig.decode(buf2),
				}
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				foundationIconConfigProp_ConditionalOption.kind = {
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

	return foundationIconConfigProp_ConditionalOption
end

function FoundationIconConfigProp_ConditionalOption:jsonEncode()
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

function FoundationIconConfigProp_ConditionalOption:jsonDecode()
	local foundationIconConfigProp_ConditionalOption = FoundationIconConfigProp_ConditionalOption.new()

	if self.condition ~= nil then
		foundationIconConfigProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		foundationIconConfigProp_ConditionalOption.kind = {
			type = "literal",
			value = v.FoundationIconConfigProp_FoundationIconConfig.jsonDecode(self.literal),
		}
	end

	if self.binding_path ~= nil then
		foundationIconConfigProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		foundationIconConfigProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	return foundationIconConfigProp_ConditionalOption
end

FoundationIconConfigProp_ConditionalOption.descriptor = {
	name = "FoundationIconConfigProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.FoundationIconConfigProp_ConditionalOption = FoundationIconConfigProp_ConditionalOption

typeRegistry.default:register(v.FoundationIconConfigProp_ConditionalOption)

local FoundationIconConfigProp_ConditionalOptions = {}
FoundationIconConfigProp_ConditionalOptions.__index = FoundationIconConfigProp_ConditionalOptions

function FoundationIconConfigProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, FoundationIconConfigProp_ConditionalOptions)
end

function FoundationIconConfigProp_ConditionalOptions:encode(): buffer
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

function FoundationIconConfigProp_ConditionalOptions.decode(buf: buffer)
	local foundationIconConfigProp_ConditionalOptions = FoundationIconConfigProp_ConditionalOptions.new()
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
					foundationIconConfigProp_ConditionalOptions.options,
					v.FoundationIconConfigProp_ConditionalOption.decode(buf2)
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

	return foundationIconConfigProp_ConditionalOptions
end

function FoundationIconConfigProp_ConditionalOptions:jsonEncode()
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

function FoundationIconConfigProp_ConditionalOptions:jsonDecode()
	local foundationIconConfigProp_ConditionalOptions = FoundationIconConfigProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.FoundationIconConfigProp_ConditionalOption.jsonDecode(option))
		end

		foundationIconConfigProp_ConditionalOptions.options = options
	end

	return foundationIconConfigProp_ConditionalOptions
end

FoundationIconConfigProp_ConditionalOptions.descriptor = {
	name = "FoundationIconConfigProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.FoundationIconConfigProp_ConditionalOptions = FoundationIconConfigProp_ConditionalOptions

typeRegistry.default:register(v.FoundationIconConfigProp_ConditionalOptions)

local FoundationIconConfigProp_FoundationIconConfig = {}
FoundationIconConfigProp_FoundationIconConfig.__index = FoundationIconConfigProp_FoundationIconConfig

function FoundationIconConfigProp_FoundationIconConfig.new(p)
	return setmetatable({
		name = if p == nil or p.name == nil then nil else p.name,
		variant = if p == nil or p.variant == nil then nil else p.variant,
	}, FoundationIconConfigProp_FoundationIconConfig)
end

function FoundationIconConfigProp_FoundationIconConfig:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.name ~= nil then
		local buf = self.name:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.variant ~= nil then
		local buf = self.variant:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function FoundationIconConfigProp_FoundationIconConfig.decode(buf: buffer)
	local foundationIconConfigProp_FoundationIconConfig = FoundationIconConfigProp_FoundationIconConfig.new()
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
				foundationIconConfigProp_FoundationIconConfig.name = v.StringProp.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				foundationIconConfigProp_FoundationIconConfig.variant = v.StringProp.decode(buf2)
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

	return foundationIconConfigProp_FoundationIconConfig
end

function FoundationIconConfigProp_FoundationIconConfig:jsonEncode()
	local v2 = {}

	if self.name ~= nil then
		v2.name = self.name:jsonEncode()
	end

	if self.variant ~= nil then
		v2.variant = self.variant:jsonEncode()
	end

	return v2
end

function FoundationIconConfigProp_FoundationIconConfig:jsonDecode()
	local foundationIconConfigProp_FoundationIconConfig = FoundationIconConfigProp_FoundationIconConfig.new()

	if self.name ~= nil then
		foundationIconConfigProp_FoundationIconConfig.name = v.StringProp.jsonDecode(self.name)
	end

	if self.variant ~= nil then
		foundationIconConfigProp_FoundationIconConfig.variant = v.StringProp.jsonDecode(self.variant)
	end

	return foundationIconConfigProp_FoundationIconConfig
end

FoundationIconConfigProp_FoundationIconConfig.descriptor = {
	name = "FoundationIconConfigProp_FoundationIconConfig",
	fullName = "roblox.apppageplatform.shared.v1beta1.FoundationIconConfig",
}

v.FoundationIconConfigProp_FoundationIconConfig = FoundationIconConfigProp_FoundationIconConfig

typeRegistry.default:register(v.FoundationIconConfigProp_FoundationIconConfig)

local IconSizeProp = {}
IconSizeProp.__index = IconSizeProp

function IconSizeProp.new(p)
	return setmetatable({
		oneof_prop = if p == nil or p.oneof_prop == nil then nil else p.oneof_prop,
	}, IconSizeProp)
end

function IconSizeProp:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.oneof_prop ~= nil then
		if self.oneof_prop.type == "string_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "int32_prop" then
			local buf = self.oneof_prop.value:encode()
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function IconSizeProp.decode(buf: buffer)
	local iconSizeProp = IconSizeProp.new()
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
				iconSizeProp.oneof_prop = { type = "string_prop", value = v.StringProp.decode(buf2) }
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				iconSizeProp.oneof_prop = { type = "int32_prop", value = v.Int32Prop.decode(buf2) }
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

	return iconSizeProp
end

function IconSizeProp:jsonEncode()
	local v2 = {}

	if self.oneof_prop ~= nil then
		if self.oneof_prop.type == "string_prop" then
			v2.stringProp = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "int32_prop" then
			v2.int32Prop = self.oneof_prop.value:jsonEncode()
		end
	end

	return v2
end

function IconSizeProp.jsonDecode(data)
	local iconSizeProp = IconSizeProp.new()

	if data.string_prop ~= nil then
		iconSizeProp.oneof_prop = { type = "string_prop", value = v.StringProp.jsonDecode(data.string_prop) }
	end

	if data.stringProp ~= nil then
		iconSizeProp.oneof_prop = { type = "string_prop", value = v.StringProp.jsonDecode(data.stringProp) }
	end

	if data.int32_prop ~= nil then
		iconSizeProp.oneof_prop = { type = "int32_prop", value = v.Int32Prop.jsonDecode(data.int32_prop) }
	end

	if data.int32Prop ~= nil then
		iconSizeProp.oneof_prop = { type = "int32_prop", value = v.Int32Prop.jsonDecode(data.int32Prop) }
	end

	return iconSizeProp
end

IconSizeProp.descriptor = {
	name = "IconSizeProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.IconSizeProp",
}

v.IconSizeProp = IconSizeProp

typeRegistry.default:register(v.IconSizeProp)

local GradientProp = {}
GradientProp.__index = GradientProp

function GradientProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, GradientProp)
end

function GradientProp:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.kind.type == "conditional" then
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

function GradientProp.decode(buf: buffer)
	local gradientProp = GradientProp.new()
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
				gradientProp.kind = { type = "literal", value = v.GradientProp_GradientData.decode(buf2) }
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				gradientProp.kind = { type = "conditional", value = v.GradientProp_ConditionalOptions.decode(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				gradientProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return gradientProp
end

function GradientProp:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value:jsonEncode()
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function GradientProp.jsonDecode(data)
	local gradientProp = GradientProp.new()

	if data.literal ~= nil then
		gradientProp.kind = { type = "literal", value = v.GradientProp_GradientData.jsonDecode(data.literal) }
	end

	if data.conditional ~= nil then
		gradientProp.kind = {
			type = "conditional",
			value = v.GradientProp_ConditionalOptions.jsonDecode(data.conditional),
		}
	end

	if data.binding_path ~= nil then
		gradientProp.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		gradientProp.kind = { type = "binding_path", value = data.bindingPath }
	end

	return gradientProp
end

GradientProp.descriptor = {
	name = "GradientProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.GradientProp",
}

v.GradientProp = GradientProp

typeRegistry.default:register(v.GradientProp)

local GradientProp_ConditionalOption = {}
GradientProp_ConditionalOption.__index = GradientProp_ConditionalOption

function GradientProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, GradientProp_ConditionalOption)
end

function GradientProp_ConditionalOption:encode(): buffer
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

function GradientProp_ConditionalOption.decode(buf: buffer)
	local gradientProp_ConditionalOption = GradientProp_ConditionalOption.new()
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
				gradientProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				gradientProp_ConditionalOption.kind = {
					type = "literal",
					value = v.GradientProp_GradientData.decode(buf2),
				}
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				gradientProp_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return gradientProp_ConditionalOption
end

function GradientProp_ConditionalOption:jsonEncode()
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

function GradientProp_ConditionalOption:jsonDecode()
	local gradientProp_ConditionalOption = GradientProp_ConditionalOption.new()

	if self.condition ~= nil then
		gradientProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		gradientProp_ConditionalOption.kind = {
			type = "literal",
			value = v.GradientProp_GradientData.jsonDecode(self.literal),
		}
	end

	if self.binding_path ~= nil then
		gradientProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		gradientProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	return gradientProp_ConditionalOption
end

GradientProp_ConditionalOption.descriptor = {
	name = "GradientProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.GradientProp_ConditionalOption = GradientProp_ConditionalOption

typeRegistry.default:register(v.GradientProp_ConditionalOption)

local GradientProp_ConditionalOptions = {}
GradientProp_ConditionalOptions.__index = GradientProp_ConditionalOptions

function GradientProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, GradientProp_ConditionalOptions)
end

function GradientProp_ConditionalOptions:encode(): buffer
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

function GradientProp_ConditionalOptions.decode(buf: buffer)
	local gradientProp_ConditionalOptions = GradientProp_ConditionalOptions.new()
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
				table.insert(gradientProp_ConditionalOptions.options, v.GradientProp_ConditionalOption.decode(buf2))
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

	return gradientProp_ConditionalOptions
end

function GradientProp_ConditionalOptions:jsonEncode()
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

function GradientProp_ConditionalOptions:jsonDecode()
	local gradientProp_ConditionalOptions = GradientProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.GradientProp_ConditionalOption.jsonDecode(option))
		end

		gradientProp_ConditionalOptions.options = options
	end

	return gradientProp_ConditionalOptions
end

GradientProp_ConditionalOptions.descriptor = {
	name = "GradientProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.GradientProp_ConditionalOptions = GradientProp_ConditionalOptions

typeRegistry.default:register(v.GradientProp_ConditionalOptions)

local GradientProp_GradientData = {}
GradientProp_GradientData.__index = GradientProp_GradientData

function GradientProp_GradientData.new(data)
	return setmetatable({
		start_color = (data == nil or data.start_color == nil) and "" or data.start_color,
		end_color = (data == nil or data.end_color == nil) and "" or data.end_color,
		start_opacity = if data == nil or data.start_opacity == nil then 0 else data.start_opacity,
		end_opacity = if data == nil or data.end_opacity == nil then 0 else data.end_opacity,
		degree = if data == nil or data.degree == nil then 0 else data.degree,
		midpoint_percent = if data == nil or data.midpoint_percent == nil then 0 else data.midpoint_percent,
	}, GradientProp_GradientData)
end

function GradientProp_GradientData:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.start_color ~= nil and self.start_color ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.start_color)
	end

	if self.end_color ~= nil and self.end_color ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.end_color)
	end

	if self.start_opacity ~= nil and self.start_opacity ~= 0 then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.i32)
		source, v2 = proto.writeFloat(source, v2, self.start_opacity)
	end

	if self.end_opacity ~= nil and self.end_opacity ~= 0 then
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.i32)
		source, v2 = proto.writeFloat(source, v2, self.end_opacity)
	end

	if self.degree ~= nil and self.degree ~= 0 then
		source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.degree)
	end

	if self.midpoint_percent ~= nil and self.midpoint_percent ~= 0 then
		source, v2 = proto.writeTag(source, v2, 6, proto.wireTypes.i32)
		source, v2 = proto.writeFloat(source, v2, self.midpoint_percent)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function GradientProp_GradientData.decode(buf: buffer)
	local gradientProp_GradientData = GradientProp_GradientData.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 5 then
				local degree
				degree, v2 = proto.readVarIntI32(buf, v2)
				gradientProp_GradientData.degree = degree
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				gradientProp_GradientData.start_color = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				gradientProp_GradientData.end_color = buffer.tostring(buf2)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			if tag == 3 then
				local start_opacity
				start_opacity, v2 = proto.readFloat(buf, v2)
				gradientProp_GradientData.start_opacity = start_opacity
			elseif tag == 4 then
				local end_opacity
				end_opacity, v2 = proto.readFloat(buf, v2)
				gradientProp_GradientData.end_opacity = end_opacity
			elseif tag == 6 then
				local midpoint_percent
				midpoint_percent, v2 = proto.readFloat(buf, v2)
				gradientProp_GradientData.midpoint_percent = midpoint_percent
			else
				local _, v4 = proto.readFixed32(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return gradientProp_GradientData
end

function GradientProp_GradientData:jsonEncode()
	local v2 = {}

	if self.start_color ~= nil and self.start_color ~= "" then
		v2.startColor = self.start_color
	end

	if self.end_color ~= nil and self.end_color ~= "" then
		v2.endColor = self.end_color
	end

	if self.start_opacity ~= nil and self.start_opacity ~= 0 then
		v2.startOpacity = proto.json.serializeNumber(self.start_opacity)
	end

	if self.end_opacity ~= nil and self.end_opacity ~= 0 then
		v2.endOpacity = proto.json.serializeNumber(self.end_opacity)
	end

	if self.degree ~= nil and self.degree ~= 0 then
		v2.degree = self.degree
	end

	if self.midpoint_percent ~= nil and self.midpoint_percent ~= 0 then
		v2.midpointPercent = proto.json.serializeNumber(self.midpoint_percent)
	end

	return v2
end

function GradientProp_GradientData:jsonDecode()
	local gradientProp_GradientData = GradientProp_GradientData.new()

	if self.start_color ~= nil then
		gradientProp_GradientData.start_color = self.start_color
	end

	if self.startColor ~= nil then
		gradientProp_GradientData.start_color = self.startColor
	end

	if self.end_color ~= nil then
		gradientProp_GradientData.end_color = self.end_color
	end

	if self.endColor ~= nil then
		gradientProp_GradientData.end_color = self.endColor
	end

	if self.start_opacity ~= nil then
		gradientProp_GradientData.start_opacity = proto.json.deserializeNumber(self.start_opacity)
	end

	if self.startOpacity ~= nil then
		gradientProp_GradientData.start_opacity = proto.json.deserializeNumber(self.startOpacity)
	end

	if self.end_opacity ~= nil then
		gradientProp_GradientData.end_opacity = proto.json.deserializeNumber(self.end_opacity)
	end

	if self.endOpacity ~= nil then
		gradientProp_GradientData.end_opacity = proto.json.deserializeNumber(self.endOpacity)
	end

	if self.degree ~= nil then
		gradientProp_GradientData.degree = self.degree
	end

	if self.midpoint_percent ~= nil then
		gradientProp_GradientData.midpoint_percent = proto.json.deserializeNumber(self.midpoint_percent)
	end

	if self.midpointPercent ~= nil then
		gradientProp_GradientData.midpoint_percent = proto.json.deserializeNumber(self.midpointPercent)
	end

	return gradientProp_GradientData
end

GradientProp_GradientData.descriptor = {
	name = "GradientProp_GradientData",
	fullName = "roblox.apppageplatform.shared.v1beta1.GradientData",
}

v.GradientProp_GradientData = GradientProp_GradientData

typeRegistry.default:register(v.GradientProp_GradientData)

local ArrayOfStructProp = {}
ArrayOfStructProp.__index = ArrayOfStructProp

function ArrayOfStructProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, ArrayOfStructProp)
end

function ArrayOfStructProp:encode(): buffer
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

function ArrayOfStructProp.decode(buf: buffer)
	local arrayOfStructProp = ArrayOfStructProp.new()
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
				arrayOfStructProp.kind = { type = "literal", value = v.ArrayOfStructProp_ArrayOfStructs.decode(buf2) }
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				arrayOfStructProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				arrayOfStructProp.kind = {
					type = "conditional",
					value = v.ArrayOfStructProp_ConditionalOptions.decode(buf2),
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

	return arrayOfStructProp
end

function ArrayOfStructProp:jsonEncode()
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

function ArrayOfStructProp.jsonDecode(data)
	local arrayOfStructProp = ArrayOfStructProp.new()

	if data.literal ~= nil then
		arrayOfStructProp.kind = {
			type = "literal",
			value = v.ArrayOfStructProp_ArrayOfStructs.jsonDecode(data.literal),
		}
	end

	if data.binding_path ~= nil then
		arrayOfStructProp.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		arrayOfStructProp.kind = { type = "binding_path", value = data.bindingPath }
	end

	if data.conditional ~= nil then
		arrayOfStructProp.kind = {
			type = "conditional",
			value = v.ArrayOfStructProp_ConditionalOptions.jsonDecode(data.conditional),
		}
	end

	return arrayOfStructProp
end

ArrayOfStructProp.descriptor = {
	name = "ArrayOfStructProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.ArrayOfStructProp",
}

v.ArrayOfStructProp = ArrayOfStructProp

typeRegistry.default:register(v.ArrayOfStructProp)

local ArrayOfStructProp_ConditionalOption = {}
ArrayOfStructProp_ConditionalOption.__index = ArrayOfStructProp_ConditionalOption

function ArrayOfStructProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, ArrayOfStructProp_ConditionalOption)
end

function ArrayOfStructProp_ConditionalOption:encode(): buffer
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

function ArrayOfStructProp_ConditionalOption.decode(buf: buffer)
	local arrayOfStructProp_ConditionalOption = ArrayOfStructProp_ConditionalOption.new()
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
				arrayOfStructProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				arrayOfStructProp_ConditionalOption.kind = {
					type = "literal",
					value = v.ArrayOfStructProp_ArrayOfStructs.decode(buf2),
				}
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				arrayOfStructProp_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return arrayOfStructProp_ConditionalOption
end

function ArrayOfStructProp_ConditionalOption:jsonEncode()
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

function ArrayOfStructProp_ConditionalOption:jsonDecode()
	local arrayOfStructProp_ConditionalOption = ArrayOfStructProp_ConditionalOption.new()

	if self.condition ~= nil then
		arrayOfStructProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		arrayOfStructProp_ConditionalOption.kind = {
			type = "literal",
			value = v.ArrayOfStructProp_ArrayOfStructs.jsonDecode(self.literal),
		}
	end

	if self.binding_path ~= nil then
		arrayOfStructProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		arrayOfStructProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	return arrayOfStructProp_ConditionalOption
end

ArrayOfStructProp_ConditionalOption.descriptor = {
	name = "ArrayOfStructProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.ArrayOfStructProp_ConditionalOption = ArrayOfStructProp_ConditionalOption

typeRegistry.default:register(v.ArrayOfStructProp_ConditionalOption)

local ArrayOfStructProp_ConditionalOptions = {}
ArrayOfStructProp_ConditionalOptions.__index = ArrayOfStructProp_ConditionalOptions

function ArrayOfStructProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, ArrayOfStructProp_ConditionalOptions)
end

function ArrayOfStructProp_ConditionalOptions:encode(): buffer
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

function ArrayOfStructProp_ConditionalOptions.decode(buf: buffer)
	local arrayOfStructProp_ConditionalOptions = ArrayOfStructProp_ConditionalOptions.new()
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
					arrayOfStructProp_ConditionalOptions.options,
					v.ArrayOfStructProp_ConditionalOption.decode(buf2)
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

	return arrayOfStructProp_ConditionalOptions
end

function ArrayOfStructProp_ConditionalOptions:jsonEncode()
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

function ArrayOfStructProp_ConditionalOptions:jsonDecode()
	local arrayOfStructProp_ConditionalOptions = ArrayOfStructProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.ArrayOfStructProp_ConditionalOption.jsonDecode(option))
		end

		arrayOfStructProp_ConditionalOptions.options = options
	end

	return arrayOfStructProp_ConditionalOptions
end

ArrayOfStructProp_ConditionalOptions.descriptor = {
	name = "ArrayOfStructProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.ArrayOfStructProp_ConditionalOptions = ArrayOfStructProp_ConditionalOptions

typeRegistry.default:register(v.ArrayOfStructProp_ConditionalOptions)

local ArrayOfStructProp_ArrayOfStructs = {}
ArrayOfStructProp_ArrayOfStructs.__index = ArrayOfStructProp_ArrayOfStructs

function ArrayOfStructProp_ArrayOfStructs.new(p)
	return setmetatable({
		entry = if p == nil or p.entry == nil then {} else p.entry,
	}, ArrayOfStructProp_ArrayOfStructs)
end

function ArrayOfStructProp_ArrayOfStructs:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.entry ~= nil and #self.entry > 0 then
		for _, v3 in self.entry do
			local buf = v3:encode()
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ArrayOfStructProp_ArrayOfStructs.decode(buf: buffer)
	local arrayOfStructProp_ArrayOfStructs = ArrayOfStructProp_ArrayOfStructs.new()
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
				table.insert(arrayOfStructProp_ArrayOfStructs.entry, struct.Struct.decode(buf2))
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

	return arrayOfStructProp_ArrayOfStructs
end

function ArrayOfStructProp_ArrayOfStructs:jsonEncode()
	local v2 = {}

	if self.entry ~= nil and #self.entry > 0 then
		local entry = {}
		for _, v3 in self.entry do
			table.insert(entry, v3:jsonEncode())
		end
		v2.entry = entry
	end

	return v2
end

function ArrayOfStructProp_ArrayOfStructs:jsonDecode()
	local arrayOfStructProp_ArrayOfStructs = ArrayOfStructProp_ArrayOfStructs.new()

	if self.entry ~= nil then
		local entry = {}
		for _, v2 in self.entry do
			table.insert(entry, struct.Struct.jsonDecode(v2))
		end

		arrayOfStructProp_ArrayOfStructs.entry = entry
	end

	return arrayOfStructProp_ArrayOfStructs
end

ArrayOfStructProp_ArrayOfStructs.descriptor = {
	name = "ArrayOfStructProp_ArrayOfStructs",
	fullName = "roblox.apppageplatform.shared.v1beta1.ArrayOfStructs",
}

v.ArrayOfStructProp_ArrayOfStructs = ArrayOfStructProp_ArrayOfStructs

typeRegistry.default:register(v.ArrayOfStructProp_ArrayOfStructs)

local PymkItemData = {}
PymkItemData.__index = PymkItemData

function PymkItemData.new(data)
	return setmetatable({
		item_id = (data == nil or data.item_id == nil) and "" or data.item_id,
		has_pending_friend_request = data ~= nil
			and data.has_pending_friend_request ~= nil
			and data.has_pending_friend_request,
		is_seed_user_friend = data ~= nil and data.is_seed_user_friend ~= nil and data.is_seed_user_friend,
	}, PymkItemData)
end

function PymkItemData:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.item_id ~= nil and self.item_id ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.item_id)
	end

	if self.has_pending_friend_request then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, if self.has_pending_friend_request then 1 else 0)
	end

	if self.is_seed_user_friend then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, if self.is_seed_user_friend then 1 else 0)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function PymkItemData.decode(buf: buffer)
	local pymkItemData = PymkItemData.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 2 then
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)
				pymkItemData.has_pending_friend_request = varInt ~= 0
			elseif tag == 3 then
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)
				pymkItemData.is_seed_user_friend = varInt ~= 0
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				pymkItemData.item_id = buffer.tostring(buf2)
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

	return pymkItemData
end

function PymkItemData:jsonEncode()
	local v2 = {}

	if self.item_id ~= nil and self.item_id ~= "" then
		v2.itemId = self.item_id
	end

	if self.has_pending_friend_request then
		v2.hasPendingFriendRequest = self.has_pending_friend_request
	end

	if self.is_seed_user_friend then
		v2.isSeedUserFriend = self.is_seed_user_friend
	end

	return v2
end

function PymkItemData:jsonDecode()
	local pymkItemData = PymkItemData.new()

	if self.item_id ~= nil then
		pymkItemData.item_id = self.item_id
	end

	if self.itemId ~= nil then
		pymkItemData.item_id = self.itemId
	end

	if self.has_pending_friend_request ~= nil then
		pymkItemData.has_pending_friend_request = self.has_pending_friend_request
	end

	if self.hasPendingFriendRequest ~= nil then
		pymkItemData.has_pending_friend_request = self.hasPendingFriendRequest
	end

	if self.is_seed_user_friend ~= nil then
		pymkItemData.is_seed_user_friend = self.is_seed_user_friend
	end

	if self.isSeedUserFriend ~= nil then
		pymkItemData.is_seed_user_friend = self.isSeedUserFriend
	end

	return pymkItemData
end

PymkItemData.descriptor = {
	name = "PymkItemData",
	fullName = "roblox.apppageplatform.shared.v1beta1.PymkItemData",
}

v.PymkItemData = PymkItemData

typeRegistry.default:register(v.PymkItemData)

local ArrayOfPymkItemDataProp = {}
ArrayOfPymkItemDataProp.__index = ArrayOfPymkItemDataProp

function ArrayOfPymkItemDataProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, ArrayOfPymkItemDataProp)
end

function ArrayOfPymkItemDataProp:encode(): buffer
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

function ArrayOfPymkItemDataProp.decode(buf: buffer)
	local arrayOfPymkItemDataProp = ArrayOfPymkItemDataProp.new()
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
				arrayOfPymkItemDataProp.kind = {
					type = "literal",
					value = v.ArrayOfPymkItemDataProp_PymkItems.decode(buf2),
				}
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				arrayOfPymkItemDataProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				arrayOfPymkItemDataProp.kind = {
					type = "conditional",
					value = v.ArrayOfPymkItemDataProp_ConditionalOptions.decode(buf2),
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

	return arrayOfPymkItemDataProp
end

function ArrayOfPymkItemDataProp:jsonEncode()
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

function ArrayOfPymkItemDataProp.jsonDecode(data)
	local arrayOfPymkItemDataProp = ArrayOfPymkItemDataProp.new()

	if data.literal ~= nil then
		arrayOfPymkItemDataProp.kind = {
			type = "literal",
			value = v.ArrayOfPymkItemDataProp_PymkItems.jsonDecode(data.literal),
		}
	end

	if data.binding_path ~= nil then
		arrayOfPymkItemDataProp.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		arrayOfPymkItemDataProp.kind = { type = "binding_path", value = data.bindingPath }
	end

	if data.conditional ~= nil then
		arrayOfPymkItemDataProp.kind = {
			type = "conditional",
			value = v.ArrayOfPymkItemDataProp_ConditionalOptions.jsonDecode(data.conditional),
		}
	end

	return arrayOfPymkItemDataProp
end

ArrayOfPymkItemDataProp.descriptor = {
	name = "ArrayOfPymkItemDataProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.ArrayOfPymkItemDataProp",
}

v.ArrayOfPymkItemDataProp = ArrayOfPymkItemDataProp

typeRegistry.default:register(v.ArrayOfPymkItemDataProp)

local ArrayOfPymkItemDataProp_ConditionalOption = {}
ArrayOfPymkItemDataProp_ConditionalOption.__index = ArrayOfPymkItemDataProp_ConditionalOption

function ArrayOfPymkItemDataProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, ArrayOfPymkItemDataProp_ConditionalOption)
end

function ArrayOfPymkItemDataProp_ConditionalOption:encode(): buffer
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

function ArrayOfPymkItemDataProp_ConditionalOption.decode(buf: buffer)
	local arrayOfPymkItemDataProp_ConditionalOption = ArrayOfPymkItemDataProp_ConditionalOption.new()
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
				arrayOfPymkItemDataProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				arrayOfPymkItemDataProp_ConditionalOption.kind = {
					type = "literal",
					value = v.ArrayOfPymkItemDataProp_PymkItems.decode(buf2),
				}
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				arrayOfPymkItemDataProp_ConditionalOption.kind = {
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

	return arrayOfPymkItemDataProp_ConditionalOption
end

function ArrayOfPymkItemDataProp_ConditionalOption:jsonEncode()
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

function ArrayOfPymkItemDataProp_ConditionalOption:jsonDecode()
	local arrayOfPymkItemDataProp_ConditionalOption = ArrayOfPymkItemDataProp_ConditionalOption.new()

	if self.condition ~= nil then
		arrayOfPymkItemDataProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		arrayOfPymkItemDataProp_ConditionalOption.kind = {
			type = "literal",
			value = v.ArrayOfPymkItemDataProp_PymkItems.jsonDecode(self.literal),
		}
	end

	if self.binding_path ~= nil then
		arrayOfPymkItemDataProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		arrayOfPymkItemDataProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	return arrayOfPymkItemDataProp_ConditionalOption
end

ArrayOfPymkItemDataProp_ConditionalOption.descriptor = {
	name = "ArrayOfPymkItemDataProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.ArrayOfPymkItemDataProp_ConditionalOption = ArrayOfPymkItemDataProp_ConditionalOption

typeRegistry.default:register(v.ArrayOfPymkItemDataProp_ConditionalOption)

local ArrayOfPymkItemDataProp_ConditionalOptions = {}
ArrayOfPymkItemDataProp_ConditionalOptions.__index = ArrayOfPymkItemDataProp_ConditionalOptions

function ArrayOfPymkItemDataProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, ArrayOfPymkItemDataProp_ConditionalOptions)
end

function ArrayOfPymkItemDataProp_ConditionalOptions:encode(): buffer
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

function ArrayOfPymkItemDataProp_ConditionalOptions.decode(buf: buffer)
	local arrayOfPymkItemDataProp_ConditionalOptions = ArrayOfPymkItemDataProp_ConditionalOptions.new()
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
					arrayOfPymkItemDataProp_ConditionalOptions.options,
					v.ArrayOfPymkItemDataProp_ConditionalOption.decode(buf2)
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

	return arrayOfPymkItemDataProp_ConditionalOptions
end

function ArrayOfPymkItemDataProp_ConditionalOptions:jsonEncode()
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

function ArrayOfPymkItemDataProp_ConditionalOptions:jsonDecode()
	local arrayOfPymkItemDataProp_ConditionalOptions = ArrayOfPymkItemDataProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.ArrayOfPymkItemDataProp_ConditionalOption.jsonDecode(option))
		end

		arrayOfPymkItemDataProp_ConditionalOptions.options = options
	end

	return arrayOfPymkItemDataProp_ConditionalOptions
end

ArrayOfPymkItemDataProp_ConditionalOptions.descriptor = {
	name = "ArrayOfPymkItemDataProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.ArrayOfPymkItemDataProp_ConditionalOptions = ArrayOfPymkItemDataProp_ConditionalOptions

typeRegistry.default:register(v.ArrayOfPymkItemDataProp_ConditionalOptions)

local ArrayOfPymkItemDataProp_PymkItems = {}
ArrayOfPymkItemDataProp_PymkItems.__index = ArrayOfPymkItemDataProp_PymkItems

function ArrayOfPymkItemDataProp_PymkItems.new(p)
	return setmetatable({
		items = if p == nil or p.items == nil then {} else p.items,
	}, ArrayOfPymkItemDataProp_PymkItems)
end

function ArrayOfPymkItemDataProp_PymkItems:encode(): buffer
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

function ArrayOfPymkItemDataProp_PymkItems.decode(buf: buffer)
	local arrayOfPymkItemDataProp_PymkItems = ArrayOfPymkItemDataProp_PymkItems.new()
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
				table.insert(arrayOfPymkItemDataProp_PymkItems.items, v.PymkItemData.decode(buf2))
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

	return arrayOfPymkItemDataProp_PymkItems
end

function ArrayOfPymkItemDataProp_PymkItems:jsonEncode()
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

function ArrayOfPymkItemDataProp_PymkItems:jsonDecode()
	local arrayOfPymkItemDataProp_PymkItems = ArrayOfPymkItemDataProp_PymkItems.new()

	if self.items ~= nil then
		local items = {}
		for _, item in self.items do
			table.insert(items, v.PymkItemData.jsonDecode(item))
		end

		arrayOfPymkItemDataProp_PymkItems.items = items
	end

	return arrayOfPymkItemDataProp_PymkItems
end

ArrayOfPymkItemDataProp_PymkItems.descriptor = {
	name = "ArrayOfPymkItemDataProp_PymkItems",
	fullName = "roblox.apppageplatform.shared.v1beta1.PymkItems",
}

v.ArrayOfPymkItemDataProp_PymkItems = ArrayOfPymkItemDataProp_PymkItems

typeRegistry.default:register(v.ArrayOfPymkItemDataProp_PymkItems)

local UiScaledFloatProp = {}
UiScaledFloatProp.__index = UiScaledFloatProp

function UiScaledFloatProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, UiScaledFloatProp)
end

function UiScaledFloatProp:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "token" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "conditional" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function UiScaledFloatProp.decode(buf: buffer)
	local uiScaledFloatProp = UiScaledFloatProp.new()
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
				uiScaledFloatProp.kind = { type = "literal", value = buffer.tostring(buf2) }
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				uiScaledFloatProp.kind = { type = "token", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				uiScaledFloatProp.kind = {
					type = "conditional",
					value = v.UiScaledFloatProp_ConditionalOptions.decode(buf2),
				}
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				uiScaledFloatProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return uiScaledFloatProp
end

function UiScaledFloatProp:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value
		elseif self.kind.type == "token" then
			v2.token = self.kind.value
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function UiScaledFloatProp.jsonDecode(data)
	local uiScaledFloatProp = UiScaledFloatProp.new()

	if data.literal ~= nil then
		uiScaledFloatProp.kind = { type = "literal", value = data.literal }
	end

	if data.token ~= nil then
		uiScaledFloatProp.kind = { type = "token", value = data.token }
	end

	if data.conditional ~= nil then
		uiScaledFloatProp.kind = {
			type = "conditional",
			value = v.UiScaledFloatProp_ConditionalOptions.jsonDecode(data.conditional),
		}
	end

	if data.binding_path ~= nil then
		uiScaledFloatProp.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		uiScaledFloatProp.kind = { type = "binding_path", value = data.bindingPath }
	end

	return uiScaledFloatProp
end

UiScaledFloatProp.descriptor = {
	name = "UiScaledFloatProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.UiScaledFloatProp",
}

v.UiScaledFloatProp = UiScaledFloatProp

typeRegistry.default:register(v.UiScaledFloatProp)

local UiScaledFloatProp_ConditionalOption = {}
UiScaledFloatProp_ConditionalOption.__index = UiScaledFloatProp_ConditionalOption

function UiScaledFloatProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, UiScaledFloatProp_ConditionalOption)
end

function UiScaledFloatProp_ConditionalOption:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.condition ~= nil then
		local buf = self.condition:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "token" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function UiScaledFloatProp_ConditionalOption.decode(buf: buffer)
	local uiScaledFloatProp_ConditionalOption = UiScaledFloatProp_ConditionalOption.new()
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
				uiScaledFloatProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				uiScaledFloatProp_ConditionalOption.kind = { type = "literal", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				uiScaledFloatProp_ConditionalOption.kind = { type = "token", value = buffer.tostring(buf2) }
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				uiScaledFloatProp_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return uiScaledFloatProp_ConditionalOption
end

function UiScaledFloatProp_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value
		elseif self.kind.type == "token" then
			v2.token = self.kind.value
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function UiScaledFloatProp_ConditionalOption:jsonDecode()
	local uiScaledFloatProp_ConditionalOption = UiScaledFloatProp_ConditionalOption.new()

	if self.condition ~= nil then
		uiScaledFloatProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		uiScaledFloatProp_ConditionalOption.kind = { type = "literal", value = self.literal }
	end

	if self.token ~= nil then
		uiScaledFloatProp_ConditionalOption.kind = { type = "token", value = self.token }
	end

	if self.binding_path ~= nil then
		uiScaledFloatProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		uiScaledFloatProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	return uiScaledFloatProp_ConditionalOption
end

UiScaledFloatProp_ConditionalOption.descriptor = {
	name = "UiScaledFloatProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.UiScaledFloatProp_ConditionalOption = UiScaledFloatProp_ConditionalOption

typeRegistry.default:register(v.UiScaledFloatProp_ConditionalOption)

local UiScaledFloatProp_ConditionalOptions = {}
UiScaledFloatProp_ConditionalOptions.__index = UiScaledFloatProp_ConditionalOptions

function UiScaledFloatProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, UiScaledFloatProp_ConditionalOptions)
end

function UiScaledFloatProp_ConditionalOptions:encode(): buffer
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

function UiScaledFloatProp_ConditionalOptions.decode(buf: buffer)
	local uiScaledFloatProp_ConditionalOptions = UiScaledFloatProp_ConditionalOptions.new()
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
					uiScaledFloatProp_ConditionalOptions.options,
					v.UiScaledFloatProp_ConditionalOption.decode(buf2)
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

	return uiScaledFloatProp_ConditionalOptions
end

function UiScaledFloatProp_ConditionalOptions:jsonEncode()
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

function UiScaledFloatProp_ConditionalOptions:jsonDecode()
	local uiScaledFloatProp_ConditionalOptions = UiScaledFloatProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.UiScaledFloatProp_ConditionalOption.jsonDecode(option))
		end

		uiScaledFloatProp_ConditionalOptions.options = options
	end

	return uiScaledFloatProp_ConditionalOptions
end

UiScaledFloatProp_ConditionalOptions.descriptor = {
	name = "UiScaledFloatProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.UiScaledFloatProp_ConditionalOptions = UiScaledFloatProp_ConditionalOptions

typeRegistry.default:register(v.UiScaledFloatProp_ConditionalOptions)

local UiScaledUDimProp = {}
UiScaledUDimProp.__index = UiScaledUDimProp

function UiScaledUDimProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, UiScaledUDimProp)
end

function UiScaledUDimProp:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "token" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "conditional" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function UiScaledUDimProp.decode(buf: buffer)
	local uiScaledUDimProp = UiScaledUDimProp.new()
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
				uiScaledUDimProp.kind = { type = "literal", value = buffer.tostring(buf2) }
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				uiScaledUDimProp.kind = { type = "token", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				uiScaledUDimProp.kind = {
					type = "conditional",
					value = v.UiScaledUDimProp_ConditionalOptions.decode(buf2),
				}
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				uiScaledUDimProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return uiScaledUDimProp
end

function UiScaledUDimProp:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value
		elseif self.kind.type == "token" then
			v2.token = self.kind.value
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function UiScaledUDimProp.jsonDecode(data)
	local uiScaledUDimProp = UiScaledUDimProp.new()

	if data.literal ~= nil then
		uiScaledUDimProp.kind = { type = "literal", value = data.literal }
	end

	if data.token ~= nil then
		uiScaledUDimProp.kind = { type = "token", value = data.token }
	end

	if data.conditional ~= nil then
		uiScaledUDimProp.kind = {
			type = "conditional",
			value = v.UiScaledUDimProp_ConditionalOptions.jsonDecode(data.conditional),
		}
	end

	if data.binding_path ~= nil then
		uiScaledUDimProp.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		uiScaledUDimProp.kind = { type = "binding_path", value = data.bindingPath }
	end

	return uiScaledUDimProp
end

UiScaledUDimProp.descriptor = {
	name = "UiScaledUDimProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.UiScaledUDimProp",
}

v.UiScaledUDimProp = UiScaledUDimProp

typeRegistry.default:register(v.UiScaledUDimProp)

local UiScaledUDimProp_ConditionalOption = {}
UiScaledUDimProp_ConditionalOption.__index = UiScaledUDimProp_ConditionalOption

function UiScaledUDimProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, UiScaledUDimProp_ConditionalOption)
end

function UiScaledUDimProp_ConditionalOption:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.condition ~= nil then
		local buf = self.condition:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "token" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function UiScaledUDimProp_ConditionalOption.decode(buf: buffer)
	local uiScaledUDimProp_ConditionalOption = UiScaledUDimProp_ConditionalOption.new()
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
				uiScaledUDimProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				uiScaledUDimProp_ConditionalOption.kind = { type = "literal", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				uiScaledUDimProp_ConditionalOption.kind = { type = "token", value = buffer.tostring(buf2) }
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				uiScaledUDimProp_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return uiScaledUDimProp_ConditionalOption
end

function UiScaledUDimProp_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value
		elseif self.kind.type == "token" then
			v2.token = self.kind.value
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function UiScaledUDimProp_ConditionalOption:jsonDecode()
	local uiScaledUDimProp_ConditionalOption = UiScaledUDimProp_ConditionalOption.new()

	if self.condition ~= nil then
		uiScaledUDimProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		uiScaledUDimProp_ConditionalOption.kind = { type = "literal", value = self.literal }
	end

	if self.token ~= nil then
		uiScaledUDimProp_ConditionalOption.kind = { type = "token", value = self.token }
	end

	if self.binding_path ~= nil then
		uiScaledUDimProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		uiScaledUDimProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	return uiScaledUDimProp_ConditionalOption
end

UiScaledUDimProp_ConditionalOption.descriptor = {
	name = "UiScaledUDimProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.UiScaledUDimProp_ConditionalOption = UiScaledUDimProp_ConditionalOption

typeRegistry.default:register(v.UiScaledUDimProp_ConditionalOption)

local UiScaledUDimProp_ConditionalOptions = {}
UiScaledUDimProp_ConditionalOptions.__index = UiScaledUDimProp_ConditionalOptions

function UiScaledUDimProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, UiScaledUDimProp_ConditionalOptions)
end

function UiScaledUDimProp_ConditionalOptions:encode(): buffer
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

function UiScaledUDimProp_ConditionalOptions.decode(buf: buffer)
	local uiScaledUDimProp_ConditionalOptions = UiScaledUDimProp_ConditionalOptions.new()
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
					uiScaledUDimProp_ConditionalOptions.options,
					v.UiScaledUDimProp_ConditionalOption.decode(buf2)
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

	return uiScaledUDimProp_ConditionalOptions
end

function UiScaledUDimProp_ConditionalOptions:jsonEncode()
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

function UiScaledUDimProp_ConditionalOptions:jsonDecode()
	local uiScaledUDimProp_ConditionalOptions = UiScaledUDimProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.UiScaledUDimProp_ConditionalOption.jsonDecode(option))
		end

		uiScaledUDimProp_ConditionalOptions.options = options
	end

	return uiScaledUDimProp_ConditionalOptions
end

UiScaledUDimProp_ConditionalOptions.descriptor = {
	name = "UiScaledUDimProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.UiScaledUDimProp_ConditionalOptions = UiScaledUDimProp_ConditionalOptions

typeRegistry.default:register(v.UiScaledUDimProp_ConditionalOptions)

local UiScaledUDim2Prop = {}
UiScaledUDim2Prop.__index = UiScaledUDim2Prop

function UiScaledUDim2Prop.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, UiScaledUDim2Prop)
end

function UiScaledUDim2Prop:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "token" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "conditional" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function UiScaledUDim2Prop.decode(buf: buffer)
	local uiScaledUDim2Prop = UiScaledUDim2Prop.new()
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
				uiScaledUDim2Prop.kind = { type = "literal", value = buffer.tostring(buf2) }
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				uiScaledUDim2Prop.kind = { type = "token", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				uiScaledUDim2Prop.kind = {
					type = "conditional",
					value = v.UiScaledUDim2Prop_ConditionalOptions.decode(buf2),
				}
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				uiScaledUDim2Prop.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return uiScaledUDim2Prop
end

function UiScaledUDim2Prop:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value
		elseif self.kind.type == "token" then
			v2.token = self.kind.value
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function UiScaledUDim2Prop.jsonDecode(data)
	local uiScaledUDim2Prop = UiScaledUDim2Prop.new()

	if data.literal ~= nil then
		uiScaledUDim2Prop.kind = { type = "literal", value = data.literal }
	end

	if data.token ~= nil then
		uiScaledUDim2Prop.kind = { type = "token", value = data.token }
	end

	if data.conditional ~= nil then
		uiScaledUDim2Prop.kind = {
			type = "conditional",
			value = v.UiScaledUDim2Prop_ConditionalOptions.jsonDecode(data.conditional),
		}
	end

	if data.binding_path ~= nil then
		uiScaledUDim2Prop.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		uiScaledUDim2Prop.kind = { type = "binding_path", value = data.bindingPath }
	end

	return uiScaledUDim2Prop
end

UiScaledUDim2Prop.descriptor = {
	name = "UiScaledUDim2Prop",
	fullName = "roblox.apppageplatform.shared.v1beta1.UiScaledUDim2Prop",
}

v.UiScaledUDim2Prop = UiScaledUDim2Prop

typeRegistry.default:register(v.UiScaledUDim2Prop)

local UiScaledUDim2Prop_ConditionalOption = {}
UiScaledUDim2Prop_ConditionalOption.__index = UiScaledUDim2Prop_ConditionalOption

function UiScaledUDim2Prop_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, UiScaledUDim2Prop_ConditionalOption)
end

function UiScaledUDim2Prop_ConditionalOption:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.condition ~= nil then
		local buf = self.condition:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "token" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function UiScaledUDim2Prop_ConditionalOption.decode(buf: buffer)
	local uiScaledUDim2Prop_ConditionalOption = UiScaledUDim2Prop_ConditionalOption.new()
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
				uiScaledUDim2Prop_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				uiScaledUDim2Prop_ConditionalOption.kind = { type = "literal", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				uiScaledUDim2Prop_ConditionalOption.kind = { type = "token", value = buffer.tostring(buf2) }
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				uiScaledUDim2Prop_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return uiScaledUDim2Prop_ConditionalOption
end

function UiScaledUDim2Prop_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value
		elseif self.kind.type == "token" then
			v2.token = self.kind.value
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function UiScaledUDim2Prop_ConditionalOption:jsonDecode()
	local uiScaledUDim2Prop_ConditionalOption = UiScaledUDim2Prop_ConditionalOption.new()

	if self.condition ~= nil then
		uiScaledUDim2Prop_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		uiScaledUDim2Prop_ConditionalOption.kind = { type = "literal", value = self.literal }
	end

	if self.token ~= nil then
		uiScaledUDim2Prop_ConditionalOption.kind = { type = "token", value = self.token }
	end

	if self.binding_path ~= nil then
		uiScaledUDim2Prop_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		uiScaledUDim2Prop_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	return uiScaledUDim2Prop_ConditionalOption
end

UiScaledUDim2Prop_ConditionalOption.descriptor = {
	name = "UiScaledUDim2Prop_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.UiScaledUDim2Prop_ConditionalOption = UiScaledUDim2Prop_ConditionalOption

typeRegistry.default:register(v.UiScaledUDim2Prop_ConditionalOption)

local UiScaledUDim2Prop_ConditionalOptions = {}
UiScaledUDim2Prop_ConditionalOptions.__index = UiScaledUDim2Prop_ConditionalOptions

function UiScaledUDim2Prop_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, UiScaledUDim2Prop_ConditionalOptions)
end

function UiScaledUDim2Prop_ConditionalOptions:encode(): buffer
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

function UiScaledUDim2Prop_ConditionalOptions.decode(buf: buffer)
	local uiScaledUDim2Prop_ConditionalOptions = UiScaledUDim2Prop_ConditionalOptions.new()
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
					uiScaledUDim2Prop_ConditionalOptions.options,
					v.UiScaledUDim2Prop_ConditionalOption.decode(buf2)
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

	return uiScaledUDim2Prop_ConditionalOptions
end

function UiScaledUDim2Prop_ConditionalOptions:jsonEncode()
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

function UiScaledUDim2Prop_ConditionalOptions:jsonDecode()
	local uiScaledUDim2Prop_ConditionalOptions = UiScaledUDim2Prop_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.UiScaledUDim2Prop_ConditionalOption.jsonDecode(option))
		end

		uiScaledUDim2Prop_ConditionalOptions.options = options
	end

	return uiScaledUDim2Prop_ConditionalOptions
end

UiScaledUDim2Prop_ConditionalOptions.descriptor = {
	name = "UiScaledUDim2Prop_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.UiScaledUDim2Prop_ConditionalOptions = UiScaledUDim2Prop_ConditionalOptions

typeRegistry.default:register(v.UiScaledUDim2Prop_ConditionalOptions)

local AvatarConfigProp = {}
AvatarConfigProp.__index = AvatarConfigProp

function AvatarConfigProp.new(p)
	return setmetatable({
		user_id = if p == nil or p.user_id == nil then nil else p.user_id,
		user_presence = if p == nil or p.user_presence == nil then nil else p.user_presence,
	}, AvatarConfigProp)
end

function AvatarConfigProp:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.user_id ~= nil then
		local buf = self.user_id:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.user_presence ~= nil then
		local buf = self.user_presence:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function AvatarConfigProp.decode(buf: buffer)
	local avatarConfigProp = AvatarConfigProp.new()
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
				avatarConfigProp.user_id = v.Int64Prop.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				avatarConfigProp.user_presence = v.StringProp.decode(buf2)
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

	return avatarConfigProp
end

function AvatarConfigProp:jsonEncode()
	local v2 = {}

	if self.user_id ~= nil then
		v2.userId = self.user_id:jsonEncode()
	end

	if self.user_presence ~= nil then
		v2.userPresence = self.user_presence:jsonEncode()
	end

	return v2
end

function AvatarConfigProp:jsonDecode()
	local avatarConfigProp = AvatarConfigProp.new()

	if self.user_id ~= nil then
		avatarConfigProp.user_id = v.Int64Prop.jsonDecode(self.user_id)
	end

	if self.userId ~= nil then
		avatarConfigProp.user_id = v.Int64Prop.jsonDecode(self.userId)
	end

	if self.user_presence ~= nil then
		avatarConfigProp.user_presence = v.StringProp.jsonDecode(self.user_presence)
	end

	if self.userPresence ~= nil then
		avatarConfigProp.user_presence = v.StringProp.jsonDecode(self.userPresence)
	end

	return avatarConfigProp
end

AvatarConfigProp.descriptor = {
	name = "AvatarConfigProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.AvatarConfigProp",
}

v.AvatarConfigProp = AvatarConfigProp

typeRegistry.default:register(v.AvatarConfigProp)

local AvatarProp = {}
AvatarProp.__index = AvatarProp

function AvatarProp.new(p)
	return setmetatable({
		oneof_prop = if p == nil or p.oneof_prop == nil then nil else p.oneof_prop,
	}, AvatarProp)
end

function AvatarProp:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.oneof_prop ~= nil then
		if self.oneof_prop.type == "user_id" then
			local buf = self.oneof_prop.value:encode()
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "avatar_config" then
			local buf = self.oneof_prop.value:encode()
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function AvatarProp.decode(buf: buffer)
	local avatarProp = AvatarProp.new()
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
				avatarProp.oneof_prop = { type = "user_id", value = v.Int64Prop.decode(buf2) }
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				avatarProp.oneof_prop = { type = "avatar_config", value = v.AvatarConfigProp.decode(buf2) }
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

	return avatarProp
end

function AvatarProp:jsonEncode()
	local v2 = {}

	if self.oneof_prop ~= nil then
		if self.oneof_prop.type == "user_id" then
			v2.userId = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "avatar_config" then
			v2.avatarConfig = self.oneof_prop.value:jsonEncode()
		end
	end

	return v2
end

function AvatarProp.jsonDecode(data)
	local avatarProp = AvatarProp.new()

	if data.user_id ~= nil then
		avatarProp.oneof_prop = { type = "user_id", value = v.Int64Prop.jsonDecode(data.user_id) }
	end

	if data.userId ~= nil then
		avatarProp.oneof_prop = { type = "user_id", value = v.Int64Prop.jsonDecode(data.userId) }
	end

	if data.avatar_config ~= nil then
		avatarProp.oneof_prop = { type = "avatar_config", value = v.AvatarConfigProp.jsonDecode(data.avatar_config) }
	end

	if data.avatarConfig ~= nil then
		avatarProp.oneof_prop = { type = "avatar_config", value = v.AvatarConfigProp.jsonDecode(data.avatarConfig) }
	end

	return avatarProp
end

AvatarProp.descriptor = {
	name = "AvatarProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.AvatarProp",
}

v.AvatarProp = AvatarProp

typeRegistry.default:register(v.AvatarProp)

local ArrayOfAvatarProp = {}
ArrayOfAvatarProp.__index = ArrayOfAvatarProp

function ArrayOfAvatarProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, ArrayOfAvatarProp)
end

function ArrayOfAvatarProp:encode(): buffer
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

function ArrayOfAvatarProp.decode(buf: buffer)
	local arrayOfAvatarProp = ArrayOfAvatarProp.new()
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
				arrayOfAvatarProp.kind = { type = "literal", value = v.ArrayOfAvatarProp_ArrayOfAvatars.decode(buf2) }
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				arrayOfAvatarProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				arrayOfAvatarProp.kind = {
					type = "conditional",
					value = v.ArrayOfAvatarProp_ConditionalOptions.decode(buf2),
				}
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				arrayOfAvatarProp.kind = { type = "array_map", value = v.ArrayOfAvatarProp_ArrayMap.decode(buf2) }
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

	return arrayOfAvatarProp
end

function ArrayOfAvatarProp:jsonEncode()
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

function ArrayOfAvatarProp.jsonDecode(data)
	local arrayOfAvatarProp = ArrayOfAvatarProp.new()

	if data.literal ~= nil then
		arrayOfAvatarProp.kind = {
			type = "literal",
			value = v.ArrayOfAvatarProp_ArrayOfAvatars.jsonDecode(data.literal),
		}
	end

	if data.binding_path ~= nil then
		arrayOfAvatarProp.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		arrayOfAvatarProp.kind = { type = "binding_path", value = data.bindingPath }
	end

	if data.conditional ~= nil then
		arrayOfAvatarProp.kind = {
			type = "conditional",
			value = v.ArrayOfAvatarProp_ConditionalOptions.jsonDecode(data.conditional),
		}
	end

	if data.array_map ~= nil then
		arrayOfAvatarProp.kind = { type = "array_map", value = v.ArrayOfAvatarProp_ArrayMap.jsonDecode(data.array_map) }
	end

	if data.arrayMap ~= nil then
		arrayOfAvatarProp.kind = { type = "array_map", value = v.ArrayOfAvatarProp_ArrayMap.jsonDecode(data.arrayMap) }
	end

	return arrayOfAvatarProp
end

ArrayOfAvatarProp.descriptor = {
	name = "ArrayOfAvatarProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.ArrayOfAvatarProp",
}

v.ArrayOfAvatarProp = ArrayOfAvatarProp

typeRegistry.default:register(v.ArrayOfAvatarProp)

local ArrayOfAvatarProp_ConditionalOption = {}
ArrayOfAvatarProp_ConditionalOption.__index = ArrayOfAvatarProp_ConditionalOption

function ArrayOfAvatarProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, ArrayOfAvatarProp_ConditionalOption)
end

function ArrayOfAvatarProp_ConditionalOption:encode(): buffer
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

function ArrayOfAvatarProp_ConditionalOption.decode(buf: buffer)
	local arrayOfAvatarProp_ConditionalOption = ArrayOfAvatarProp_ConditionalOption.new()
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
				arrayOfAvatarProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				arrayOfAvatarProp_ConditionalOption.kind = {
					type = "literal",
					value = v.ArrayOfAvatarProp_ArrayOfAvatars.decode(buf2),
				}
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				arrayOfAvatarProp_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return arrayOfAvatarProp_ConditionalOption
end

function ArrayOfAvatarProp_ConditionalOption:jsonEncode()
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

function ArrayOfAvatarProp_ConditionalOption:jsonDecode()
	local arrayOfAvatarProp_ConditionalOption = ArrayOfAvatarProp_ConditionalOption.new()

	if self.condition ~= nil then
		arrayOfAvatarProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		arrayOfAvatarProp_ConditionalOption.kind = {
			type = "literal",
			value = v.ArrayOfAvatarProp_ArrayOfAvatars.jsonDecode(self.literal),
		}
	end

	if self.binding_path ~= nil then
		arrayOfAvatarProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		arrayOfAvatarProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	return arrayOfAvatarProp_ConditionalOption
end

ArrayOfAvatarProp_ConditionalOption.descriptor = {
	name = "ArrayOfAvatarProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.ArrayOfAvatarProp_ConditionalOption = ArrayOfAvatarProp_ConditionalOption

typeRegistry.default:register(v.ArrayOfAvatarProp_ConditionalOption)

local ArrayOfAvatarProp_ConditionalOptions = {}
ArrayOfAvatarProp_ConditionalOptions.__index = ArrayOfAvatarProp_ConditionalOptions

function ArrayOfAvatarProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, ArrayOfAvatarProp_ConditionalOptions)
end

function ArrayOfAvatarProp_ConditionalOptions:encode(): buffer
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

function ArrayOfAvatarProp_ConditionalOptions.decode(buf: buffer)
	local arrayOfAvatarProp_ConditionalOptions = ArrayOfAvatarProp_ConditionalOptions.new()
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
					arrayOfAvatarProp_ConditionalOptions.options,
					v.ArrayOfAvatarProp_ConditionalOption.decode(buf2)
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

	return arrayOfAvatarProp_ConditionalOptions
end

function ArrayOfAvatarProp_ConditionalOptions:jsonEncode()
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

function ArrayOfAvatarProp_ConditionalOptions:jsonDecode()
	local arrayOfAvatarProp_ConditionalOptions = ArrayOfAvatarProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.ArrayOfAvatarProp_ConditionalOption.jsonDecode(option))
		end

		arrayOfAvatarProp_ConditionalOptions.options = options
	end

	return arrayOfAvatarProp_ConditionalOptions
end

ArrayOfAvatarProp_ConditionalOptions.descriptor = {
	name = "ArrayOfAvatarProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.ArrayOfAvatarProp_ConditionalOptions = ArrayOfAvatarProp_ConditionalOptions

typeRegistry.default:register(v.ArrayOfAvatarProp_ConditionalOptions)

local ArrayOfAvatarProp_ArrayOfAvatars = {}
ArrayOfAvatarProp_ArrayOfAvatars.__index = ArrayOfAvatarProp_ArrayOfAvatars

function ArrayOfAvatarProp_ArrayOfAvatars.new(p)
	return setmetatable({
		array = if p == nil or p.array == nil then {} else p.array,
	}, ArrayOfAvatarProp_ArrayOfAvatars)
end

function ArrayOfAvatarProp_ArrayOfAvatars:encode(): buffer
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

function ArrayOfAvatarProp_ArrayOfAvatars.decode(buf: buffer)
	local arrayOfAvatarProp_ArrayOfAvatars = ArrayOfAvatarProp_ArrayOfAvatars.new()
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
				table.insert(arrayOfAvatarProp_ArrayOfAvatars.array, v.AvatarProp.decode(buf2))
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

	return arrayOfAvatarProp_ArrayOfAvatars
end

function ArrayOfAvatarProp_ArrayOfAvatars:jsonEncode()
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

function ArrayOfAvatarProp_ArrayOfAvatars:jsonDecode()
	local arrayOfAvatarProp_ArrayOfAvatars = ArrayOfAvatarProp_ArrayOfAvatars.new()

	if self.array ~= nil then
		local array = {}
		for _, item in self.array do
			table.insert(array, v.AvatarProp.jsonDecode(item))
		end

		arrayOfAvatarProp_ArrayOfAvatars.array = array
	end

	return arrayOfAvatarProp_ArrayOfAvatars
end

ArrayOfAvatarProp_ArrayOfAvatars.descriptor = {
	name = "ArrayOfAvatarProp_ArrayOfAvatars",
	fullName = "roblox.apppageplatform.shared.v1beta1.ArrayOfAvatars",
}

v.ArrayOfAvatarProp_ArrayOfAvatars = ArrayOfAvatarProp_ArrayOfAvatars

typeRegistry.default:register(v.ArrayOfAvatarProp_ArrayOfAvatars)

local ArrayOfAvatarProp_ArrayMap = {}
ArrayOfAvatarProp_ArrayMap.__index = ArrayOfAvatarProp_ArrayMap

function ArrayOfAvatarProp_ArrayMap.new(data)
	return setmetatable({
		kind = if data == nil or data.kind == nil then nil else data.kind,
		item_hydration_specs = if data == nil or data.item_hydration_specs == nil then {} else data.item_hydration_specs,
		field_map = if data == nil or data.field_map == nil then nil else data.field_map,
	}, ArrayOfAvatarProp_ArrayMap)
end

function ArrayOfAvatarProp_ArrayMap:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil and self.kind.type == "binding_path" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.kind.value)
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

function ArrayOfAvatarProp_ArrayMap.decode(buf: buffer)
	local arrayOfAvatarProp_ArrayMap = ArrayOfAvatarProp_ArrayMap.new()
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
				arrayOfAvatarProp_ArrayMap.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				table.insert(
					arrayOfAvatarProp_ArrayMap.item_hydration_specs,
					hydration_data_spec.HydrationDataSpec.decode(buf2)
				)
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				arrayOfAvatarProp_ArrayMap.field_map = v.AvatarConfigProp.decode(buf2)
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

	return arrayOfAvatarProp_ArrayMap
end

function ArrayOfAvatarProp_ArrayMap:jsonEncode()
	local v2 = {}

	if self.kind ~= nil and self.kind.type == "binding_path" then
		v2.bindingPath = self.kind.value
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

function ArrayOfAvatarProp_ArrayMap:jsonDecode()
	local arrayOfAvatarProp_ArrayMap = ArrayOfAvatarProp_ArrayMap.new()

	if self.binding_path ~= nil then
		arrayOfAvatarProp_ArrayMap.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		arrayOfAvatarProp_ArrayMap.kind = { type = "binding_path", value = self.bindingPath }
	end

	if self.item_hydration_specs ~= nil then
		local item_hydration_specs = {}
		for _, item_hydration_spec in self.item_hydration_specs do
			table.insert(
				item_hydration_specs,
				hydration_data_spec.HydrationDataSpec.jsonDecode(item_hydration_spec)
			)
		end

		arrayOfAvatarProp_ArrayMap.item_hydration_specs = item_hydration_specs
	end

	if self.itemHydrationSpecs ~= nil then
		local item_hydration_specs = {}
		for _, itemHydrationSpec in self.itemHydrationSpecs do
			table.insert(
				item_hydration_specs,
				hydration_data_spec.HydrationDataSpec.jsonDecode(itemHydrationSpec)
			)
		end

		arrayOfAvatarProp_ArrayMap.item_hydration_specs = item_hydration_specs
	end

	if self.field_map ~= nil then
		arrayOfAvatarProp_ArrayMap.field_map = v.AvatarConfigProp.jsonDecode(self.field_map)
	end

	if self.fieldMap ~= nil then
		arrayOfAvatarProp_ArrayMap.field_map = v.AvatarConfigProp.jsonDecode(self.fieldMap)
	end

	return arrayOfAvatarProp_ArrayMap
end

ArrayOfAvatarProp_ArrayMap.descriptor = {
	name = "ArrayOfAvatarProp_ArrayMap",
	fullName = "roblox.apppageplatform.shared.v1beta1.ArrayMap",
}

v.ArrayOfAvatarProp_ArrayMap = ArrayOfAvatarProp_ArrayMap

typeRegistry.default:register(v.ArrayOfAvatarProp_ArrayMap)

local ScaleBasisProp = {}
ScaleBasisProp.__index = ScaleBasisProp

function ScaleBasisProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, ScaleBasisProp)
end

function ScaleBasisProp:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)
			source, v2 = proto.writeVarInt(source, v2, v.ScaleBasis.toNumber(self.kind.value))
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

function ScaleBasisProp.decode(buf: buffer)
	local scaleBasisProp = ScaleBasisProp.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				scaleBasisProp.kind = {
					type = "literal",
					value = v.ScaleBasis.fromNumber(varIntI32) or varIntI32,
				}
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				scaleBasisProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				scaleBasisProp.kind = { type = "conditional", value = v.ScaleBasisProp_ConditionalOptions.decode(buf2) }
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

	return scaleBasisProp
end

function ScaleBasisProp:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			if typeof(self.kind.value) == "number" then
				v2.literal = self.kind.value
			else
				v2.literal = v.ScaleBasis.toNumber(self.kind.value)
			end
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		end
	end

	return v2
end

function ScaleBasisProp.jsonDecode(data)
	local scaleBasisProp = ScaleBasisProp.new()

	if data.literal ~= nil then
		scaleBasisProp.kind = {
			type = "literal",
			value = if typeof(data.literal) == "number"
				then v.ScaleBasis.fromNumber(data.literal) or data.literal
				else v.ScaleBasis.fromName(data.literal) or data.literal,
		}
	end

	if data.binding_path ~= nil then
		scaleBasisProp.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		scaleBasisProp.kind = { type = "binding_path", value = data.bindingPath }
	end

	if data.conditional ~= nil then
		scaleBasisProp.kind = {
			type = "conditional",
			value = v.ScaleBasisProp_ConditionalOptions.jsonDecode(data.conditional),
		}
	end

	return scaleBasisProp
end

ScaleBasisProp.descriptor = {
	name = "ScaleBasisProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.ScaleBasisProp",
}

v.ScaleBasisProp = ScaleBasisProp

typeRegistry.default:register(v.ScaleBasisProp)

local ScaleBasisProp_ConditionalOption = {}
ScaleBasisProp_ConditionalOption.__index = ScaleBasisProp_ConditionalOption

function ScaleBasisProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, ScaleBasisProp_ConditionalOption)
end

function ScaleBasisProp_ConditionalOption:encode(): buffer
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
			source, v2 = proto.writeVarInt(source, v2, v.ScaleBasis.toNumber(self.kind.value))
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ScaleBasisProp_ConditionalOption.decode(buf: buffer)
	local scaleBasisProp_ConditionalOption = ScaleBasisProp_ConditionalOption.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 2 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				scaleBasisProp_ConditionalOption.kind = {
					type = "literal",
					value = v.ScaleBasis.fromNumber(varIntI32) or varIntI32,
				}
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				scaleBasisProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				scaleBasisProp_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return scaleBasisProp_ConditionalOption
end

function ScaleBasisProp_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			if typeof(self.kind.value) == "number" then
				v2.literal = self.kind.value
			else
				v2.literal = v.ScaleBasis.toNumber(self.kind.value)
			end
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function ScaleBasisProp_ConditionalOption:jsonDecode()
	local scaleBasisProp_ConditionalOption = ScaleBasisProp_ConditionalOption.new()

	if self.condition ~= nil then
		scaleBasisProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		scaleBasisProp_ConditionalOption.kind = {
			type = "literal",
			value = if typeof(self.literal) == "number"
				then v.ScaleBasis.fromNumber(self.literal) or self.literal
				else v.ScaleBasis.fromName(self.literal) or self.literal,
		}
	end

	if self.binding_path ~= nil then
		scaleBasisProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		scaleBasisProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	return scaleBasisProp_ConditionalOption
end

ScaleBasisProp_ConditionalOption.descriptor = {
	name = "ScaleBasisProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.ScaleBasisProp_ConditionalOption = ScaleBasisProp_ConditionalOption

typeRegistry.default:register(v.ScaleBasisProp_ConditionalOption)

local ScaleBasisProp_ConditionalOptions = {}
ScaleBasisProp_ConditionalOptions.__index = ScaleBasisProp_ConditionalOptions

function ScaleBasisProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, ScaleBasisProp_ConditionalOptions)
end

function ScaleBasisProp_ConditionalOptions:encode(): buffer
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

function ScaleBasisProp_ConditionalOptions.decode(buf: buffer)
	local scaleBasisProp_ConditionalOptions = ScaleBasisProp_ConditionalOptions.new()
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
				table.insert(scaleBasisProp_ConditionalOptions.options, v.ScaleBasisProp_ConditionalOption.decode(buf2))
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

	return scaleBasisProp_ConditionalOptions
end

function ScaleBasisProp_ConditionalOptions:jsonEncode()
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

function ScaleBasisProp_ConditionalOptions:jsonDecode()
	local scaleBasisProp_ConditionalOptions = ScaleBasisProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.ScaleBasisProp_ConditionalOption.jsonDecode(option))
		end

		scaleBasisProp_ConditionalOptions.options = options
	end

	return scaleBasisProp_ConditionalOptions
end

ScaleBasisProp_ConditionalOptions.descriptor = {
	name = "ScaleBasisProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.ScaleBasisProp_ConditionalOptions = ScaleBasisProp_ConditionalOptions

typeRegistry.default:register(v.ScaleBasisProp_ConditionalOptions)

local StringArrayProp = {}
StringArrayProp.__index = StringArrayProp

function StringArrayProp.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, StringArrayProp)
end

function StringArrayProp:encode(): buffer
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

function StringArrayProp.decode(buf: buffer)
	local stringArrayProp = StringArrayProp.new()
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
				stringArrayProp.kind = { type = "literal", value = v.StringArrayProp_LiteralValue.decode(buf2) }
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				stringArrayProp.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				stringArrayProp.kind = {
					type = "conditional",
					value = v.StringArrayProp_ConditionalOptions.decode(buf2),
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

	return stringArrayProp
end

function StringArrayProp:jsonEncode()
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

function StringArrayProp.jsonDecode(data)
	local stringArrayProp = StringArrayProp.new()

	if data.literal ~= nil then
		stringArrayProp.kind = { type = "literal", value = v.StringArrayProp_LiteralValue.jsonDecode(data.literal) }
	end

	if data.binding_path ~= nil then
		stringArrayProp.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		stringArrayProp.kind = { type = "binding_path", value = data.bindingPath }
	end

	if data.conditional ~= nil then
		stringArrayProp.kind = {
			type = "conditional",
			value = v.StringArrayProp_ConditionalOptions.jsonDecode(data.conditional),
		}
	end

	return stringArrayProp
end

StringArrayProp.descriptor = {
	name = "StringArrayProp",
	fullName = "roblox.apppageplatform.shared.v1beta1.StringArrayProp",
}

v.StringArrayProp = StringArrayProp

typeRegistry.default:register(v.StringArrayProp)

local StringArrayProp_LiteralValue = {}
StringArrayProp_LiteralValue.__index = StringArrayProp_LiteralValue

function StringArrayProp_LiteralValue.new(p)
	return setmetatable({
		items = if p == nil or p.items == nil then {} else p.items,
	}, StringArrayProp_LiteralValue)
end

function StringArrayProp_LiteralValue:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.items ~= nil and #self.items > 0 then
		for _, item in self.items do
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, item)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function StringArrayProp_LiteralValue.decode(buf: buffer)
	local stringArrayProp_LiteralValue = StringArrayProp_LiteralValue.new()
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
				table.insert(stringArrayProp_LiteralValue.items, buffer.tostring(buf2))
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

	return stringArrayProp_LiteralValue
end

function StringArrayProp_LiteralValue:jsonEncode()
	local v2 = {}

	if self.items ~= nil and #self.items > 0 then
		local items = {}
		for _, item in self.items do
			table.insert(items, item)
		end
		v2.items = items
	end

	return v2
end

function StringArrayProp_LiteralValue:jsonDecode()
	local stringArrayProp_LiteralValue = StringArrayProp_LiteralValue.new()

	if self.items ~= nil then
		local items = {}
		for _, item in self.items do
			table.insert(items, item)
		end

		stringArrayProp_LiteralValue.items = items
	end

	return stringArrayProp_LiteralValue
end

StringArrayProp_LiteralValue.descriptor = {
	name = "StringArrayProp_LiteralValue",
	fullName = "roblox.apppageplatform.shared.v1beta1.LiteralValue",
}

v.StringArrayProp_LiteralValue = StringArrayProp_LiteralValue

typeRegistry.default:register(v.StringArrayProp_LiteralValue)

local StringArrayProp_ConditionalOption = {}
StringArrayProp_ConditionalOption.__index = StringArrayProp_ConditionalOption

function StringArrayProp_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, StringArrayProp_ConditionalOption)
end

function StringArrayProp_ConditionalOption:encode(): buffer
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
		elseif self.kind.type == "conditional" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function StringArrayProp_ConditionalOption.decode(buf: buffer)
	local stringArrayProp_ConditionalOption = StringArrayProp_ConditionalOption.new()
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
				stringArrayProp_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				stringArrayProp_ConditionalOption.kind = {
					type = "literal",
					value = v.StringArrayProp_LiteralValue.decode(buf2),
				}
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				stringArrayProp_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				stringArrayProp_ConditionalOption.kind = {
					type = "conditional",
					value = v.StringArrayProp_ConditionalOptions.decode(buf2),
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

	return stringArrayProp_ConditionalOption
end

function StringArrayProp_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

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

function StringArrayProp_ConditionalOption:jsonDecode()
	local stringArrayProp_ConditionalOption = StringArrayProp_ConditionalOption.new()

	if self.condition ~= nil then
		stringArrayProp_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		stringArrayProp_ConditionalOption.kind = {
			type = "literal",
			value = v.StringArrayProp_LiteralValue.jsonDecode(self.literal),
		}
	end

	if self.binding_path ~= nil then
		stringArrayProp_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		stringArrayProp_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	if self.conditional ~= nil then
		stringArrayProp_ConditionalOption.kind = {
			type = "conditional",
			value = v.StringArrayProp_ConditionalOptions.jsonDecode(self.conditional),
		}
	end

	return stringArrayProp_ConditionalOption
end

StringArrayProp_ConditionalOption.descriptor = {
	name = "StringArrayProp_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.StringArrayProp_ConditionalOption = StringArrayProp_ConditionalOption

typeRegistry.default:register(v.StringArrayProp_ConditionalOption)

local StringArrayProp_ConditionalOptions = {}
StringArrayProp_ConditionalOptions.__index = StringArrayProp_ConditionalOptions

function StringArrayProp_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, StringArrayProp_ConditionalOptions)
end

function StringArrayProp_ConditionalOptions:encode(): buffer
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

function StringArrayProp_ConditionalOptions.decode(buf: buffer)
	local stringArrayProp_ConditionalOptions = StringArrayProp_ConditionalOptions.new()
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
					stringArrayProp_ConditionalOptions.options,
					v.StringArrayProp_ConditionalOption.decode(buf2)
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

	return stringArrayProp_ConditionalOptions
end

function StringArrayProp_ConditionalOptions:jsonEncode()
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

function StringArrayProp_ConditionalOptions:jsonDecode()
	local stringArrayProp_ConditionalOptions = StringArrayProp_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.StringArrayProp_ConditionalOption.jsonDecode(option))
		end

		stringArrayProp_ConditionalOptions.options = options
	end

	return stringArrayProp_ConditionalOptions
end

StringArrayProp_ConditionalOptions.descriptor = {
	name = "StringArrayProp_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.StringArrayProp_ConditionalOptions = StringArrayProp_ConditionalOptions

typeRegistry.default:register(v.StringArrayProp_ConditionalOptions)

v.ScaleBasis = {
	fromNumber = function(value: number): string?
		if value == 0 then
			return "SCALE_BASIS_INVALID"
		elseif value == 1 then
			return "SCALE_BASIS_PARENT"
		elseif value == 2 then
			return "SCALE_BASIS_VIEWPORT"
		end
		return nil
	end,

	toNumber = function(kind: string)
		if kind == "SCALE_BASIS_INVALID" then
			return 0
		elseif kind == "SCALE_BASIS_PARENT" then
			return 1
		elseif kind == "SCALE_BASIS_VIEWPORT" then
			return 2
		end
		return kind
	end,

	fromName = function(literal: string): string?
		if literal == "SCALE_BASIS_INVALID" then
			return "SCALE_BASIS_INVALID"
		elseif literal == "SCALE_BASIS_PARENT" then
			return "SCALE_BASIS_PARENT"
		elseif literal == "SCALE_BASIS_VIEWPORT" then
			return "SCALE_BASIS_VIEWPORT"
		end
		return nil
	end,
}

return {
	TranslationRef = v.TranslationRef,
	StringFormat = v.StringFormat,
	StringFormat_FormatArg = v.StringFormat_FormatArg,
	StringFormat_FormatArg_Formatter = v.StringFormat_FormatArg_Formatter,
	StringFormat_FormatArg_Formatter_DateConfig = v.StringFormat_FormatArg_Formatter_DateConfig,
	StringFormat_FormatArg_Formatter_Type = v.StringFormat_FormatArg_Formatter_Type,
	StringProp = v.StringProp,
	StringProp_ConditionalOption = v.StringProp_ConditionalOption,
	StringProp_ConditionalOptions = v.StringProp_ConditionalOptions,
	FloatProp = v.FloatProp,
	FloatProp_ConditionalOption = v.FloatProp_ConditionalOption,
	FloatProp_ConditionalOptions = v.FloatProp_ConditionalOptions,
	ArrayOfFloatProp = v.ArrayOfFloatProp,
	ArrayOfFloatProp_ConditionalOption = v.ArrayOfFloatProp_ConditionalOption,
	ArrayOfFloatProp_ConditionalOptions = v.ArrayOfFloatProp_ConditionalOptions,
	ArrayOfFloatProp_ArrayOfFloats = v.ArrayOfFloatProp_ArrayOfFloats,
	DoubleProp = v.DoubleProp,
	DoubleProp_ConditionalOption = v.DoubleProp_ConditionalOption,
	DoubleProp_ConditionalOptions = v.DoubleProp_ConditionalOptions,
	Int32Prop = v.Int32Prop,
	Int32Prop_ConditionalOption = v.Int32Prop_ConditionalOption,
	Int32Prop_ConditionalOptions = v.Int32Prop_ConditionalOptions,
	Int64Prop = v.Int64Prop,
	Int64Prop_ConditionalOption = v.Int64Prop_ConditionalOption,
	Int64Prop_ConditionalOptions = v.Int64Prop_ConditionalOptions,
	BoolProp = v.BoolProp,
	BoolProp_ConditionalOption = v.BoolProp_ConditionalOption,
	BoolProp_ConditionalOptions = v.BoolProp_ConditionalOptions,
	StructProp = v.StructProp,
	StructProp_ConditionalOption = v.StructProp_ConditionalOption,
	StructProp_ConditionalOptions = v.StructProp_ConditionalOptions,
	ImageStringProp = v.ImageStringProp,
	ImageStringProp_ConditionalOption = v.ImageStringProp_ConditionalOption,
	ImageStringProp_ConditionalOptions = v.ImageStringProp_ConditionalOptions,
	ImageSetProp = v.ImageSetProp,
	ImageSetProp_ConditionalOption = v.ImageSetProp_ConditionalOption,
	ImageSetProp_ConditionalOptions = v.ImageSetProp_ConditionalOptions,
	ColorProp = v.ColorProp,
	ColorProp_ConditionalOption = v.ColorProp_ConditionalOption,
	ColorProp_ConditionalOptions = v.ColorProp_ConditionalOptions,
	TypographyProp = v.TypographyProp,
	TypographyProp_ConditionalOption = v.TypographyProp_ConditionalOption,
	TypographyProp_ConditionalOptions = v.TypographyProp_ConditionalOptions,
	TypographyFontProp = v.TypographyFontProp,
	TypographyFontProp_ConditionalOption = v.TypographyFontProp_ConditionalOption,
	TypographyFontProp_ConditionalOptions = v.TypographyFontProp_ConditionalOptions,
	ColorStyleProp = v.ColorStyleProp,
	ColorStyleProp_ConditionalOption = v.ColorStyleProp_ConditionalOption,
	ColorStyleProp_ConditionalOptions = v.ColorStyleProp_ConditionalOptions,
	FillBehaviorProp = v.FillBehaviorProp,
	FillBehaviorProp_ConditionalOption = v.FillBehaviorProp_ConditionalOption,
	FillBehaviorProp_ConditionalOptions = v.FillBehaviorProp_ConditionalOptions,
	InputSizeProp = v.InputSizeProp,
	InputSizeProp_ConditionalOption = v.InputSizeProp_ConditionalOption,
	InputSizeProp_ConditionalOptions = v.InputSizeProp_ConditionalOptions,
	UDimProp = v.UDimProp,
	UDimProp_ConditionalOption = v.UDimProp_ConditionalOption,
	UDimProp_ConditionalOptions = v.UDimProp_ConditionalOptions,
	UDim2Prop = v.UDim2Prop,
	UDim2Prop_ConditionalOption = v.UDim2Prop_ConditionalOption,
	UDim2Prop_ConditionalOptions = v.UDim2Prop_ConditionalOptions,
	Vector2Prop = v.Vector2Prop,
	Vector2Prop_ConditionalOption = v.Vector2Prop_ConditionalOption,
	Vector2Prop_ConditionalOptions = v.Vector2Prop_ConditionalOptions,
	IconProp = v.IconProp,
	IconProp_ConditionalOption = v.IconProp_ConditionalOption,
	IconProp_ConditionalOptions = v.IconProp_ConditionalOptions,
	FoundationIconConfigProp = v.FoundationIconConfigProp,
	FoundationIconConfigProp_ConditionalOption = v.FoundationIconConfigProp_ConditionalOption,
	FoundationIconConfigProp_ConditionalOptions = v.FoundationIconConfigProp_ConditionalOptions,
	FoundationIconConfigProp_FoundationIconConfig = v.FoundationIconConfigProp_FoundationIconConfig,
	IconSizeProp = v.IconSizeProp,
	GradientProp = v.GradientProp,
	GradientProp_ConditionalOption = v.GradientProp_ConditionalOption,
	GradientProp_ConditionalOptions = v.GradientProp_ConditionalOptions,
	GradientProp_GradientData = v.GradientProp_GradientData,
	ArrayOfStructProp = v.ArrayOfStructProp,
	ArrayOfStructProp_ConditionalOption = v.ArrayOfStructProp_ConditionalOption,
	ArrayOfStructProp_ConditionalOptions = v.ArrayOfStructProp_ConditionalOptions,
	ArrayOfStructProp_ArrayOfStructs = v.ArrayOfStructProp_ArrayOfStructs,
	PymkItemData = v.PymkItemData,
	ArrayOfPymkItemDataProp = v.ArrayOfPymkItemDataProp,
	ArrayOfPymkItemDataProp_ConditionalOption = v.ArrayOfPymkItemDataProp_ConditionalOption,
	ArrayOfPymkItemDataProp_ConditionalOptions = v.ArrayOfPymkItemDataProp_ConditionalOptions,
	ArrayOfPymkItemDataProp_PymkItems = v.ArrayOfPymkItemDataProp_PymkItems,
	UiScaledFloatProp = v.UiScaledFloatProp,
	UiScaledFloatProp_ConditionalOption = v.UiScaledFloatProp_ConditionalOption,
	UiScaledFloatProp_ConditionalOptions = v.UiScaledFloatProp_ConditionalOptions,
	UiScaledUDimProp = v.UiScaledUDimProp,
	UiScaledUDimProp_ConditionalOption = v.UiScaledUDimProp_ConditionalOption,
	UiScaledUDimProp_ConditionalOptions = v.UiScaledUDimProp_ConditionalOptions,
	UiScaledUDim2Prop = v.UiScaledUDim2Prop,
	UiScaledUDim2Prop_ConditionalOption = v.UiScaledUDim2Prop_ConditionalOption,
	UiScaledUDim2Prop_ConditionalOptions = v.UiScaledUDim2Prop_ConditionalOptions,
	AvatarConfigProp = v.AvatarConfigProp,
	AvatarProp = v.AvatarProp,
	ArrayOfAvatarProp = v.ArrayOfAvatarProp,
	ArrayOfAvatarProp_ConditionalOption = v.ArrayOfAvatarProp_ConditionalOption,
	ArrayOfAvatarProp_ConditionalOptions = v.ArrayOfAvatarProp_ConditionalOptions,
	ArrayOfAvatarProp_ArrayOfAvatars = v.ArrayOfAvatarProp_ArrayOfAvatars,
	ArrayOfAvatarProp_ArrayMap = v.ArrayOfAvatarProp_ArrayMap,
	ScaleBasisProp = v.ScaleBasisProp,
	ScaleBasisProp_ConditionalOption = v.ScaleBasisProp_ConditionalOption,
	ScaleBasisProp_ConditionalOptions = v.ScaleBasisProp_ConditionalOptions,
	StringArrayProp = v.StringArrayProp,
	StringArrayProp_LiteralValue = v.StringArrayProp_LiteralValue,
	StringArrayProp_ConditionalOption = v.StringArrayProp_ConditionalOption,
	StringArrayProp_ConditionalOptions = v.StringArrayProp_ConditionalOptions,
	ScaleBasis = v.ScaleBasis,
}