local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local PropCondition = {}
PropCondition.__index = PropCondition

function PropCondition.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, PropCondition)
end

function PropCondition:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "comparison" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.kind.type == "is_null" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.kind.type == "is_not_null" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.kind.type == "and_condition" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.kind.type == "or_condition" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.kind.type == "is_empty" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 6, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.kind.type == "is_not_empty" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 7, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.kind.type == "contains" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 8, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function PropCondition.decode(buf: buffer)
	local propCondition = PropCondition.new()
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
				propCondition.kind = { type = "comparison", value = v.ComparisonCondition.decode(buf2) }
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				propCondition.kind = { type = "is_null", value = v.IsNullCondition.decode(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				propCondition.kind = { type = "is_not_null", value = v.IsNotNullCondition.decode(buf2) }
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				propCondition.kind = { type = "and_condition", value = v.AndCondition.decode(buf2) }
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				propCondition.kind = { type = "or_condition", value = v.OrCondition.decode(buf2) }
			elseif tag == 6 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				propCondition.kind = { type = "is_empty", value = v.IsEmptyCondition.decode(buf2) }
			elseif tag == 7 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				propCondition.kind = { type = "is_not_empty", value = v.IsNotEmptyCondition.decode(buf2) }
			elseif tag == 8 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				propCondition.kind = { type = "contains", value = v.ContainsCondition.decode(buf2) }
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

	return propCondition
end

function PropCondition:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "comparison" then
			v2.comparison = self.kind.value:jsonEncode()
		elseif self.kind.type == "is_null" then
			v2.isNull = self.kind.value:jsonEncode()
		elseif self.kind.type == "is_not_null" then
			v2.isNotNull = self.kind.value:jsonEncode()
		elseif self.kind.type == "and_condition" then
			v2.andCondition = self.kind.value:jsonEncode()
		elseif self.kind.type == "or_condition" then
			v2.orCondition = self.kind.value:jsonEncode()
		elseif self.kind.type == "is_empty" then
			v2.isEmpty = self.kind.value:jsonEncode()
		elseif self.kind.type == "is_not_empty" then
			v2.isNotEmpty = self.kind.value:jsonEncode()
		elseif self.kind.type == "contains" then
			v2.contains = self.kind.value:jsonEncode()
		end
	end

	return v2
end

function PropCondition.jsonDecode(data)
	local propCondition = PropCondition.new()

	if data.comparison ~= nil then
		propCondition.kind = { type = "comparison", value = v.ComparisonCondition.jsonDecode(data.comparison) }
	end

	if data.is_null ~= nil then
		propCondition.kind = { type = "is_null", value = v.IsNullCondition.jsonDecode(data.is_null) }
	end

	if data.isNull ~= nil then
		propCondition.kind = { type = "is_null", value = v.IsNullCondition.jsonDecode(data.isNull) }
	end

	if data.is_not_null ~= nil then
		propCondition.kind = { type = "is_not_null", value = v.IsNotNullCondition.jsonDecode(data.is_not_null) }
	end

	if data.isNotNull ~= nil then
		propCondition.kind = { type = "is_not_null", value = v.IsNotNullCondition.jsonDecode(data.isNotNull) }
	end

	if data.and_condition ~= nil then
		propCondition.kind = { type = "and_condition", value = v.AndCondition.jsonDecode(data.and_condition) }
	end

	if data.andCondition ~= nil then
		propCondition.kind = { type = "and_condition", value = v.AndCondition.jsonDecode(data.andCondition) }
	end

	if data.or_condition ~= nil then
		propCondition.kind = { type = "or_condition", value = v.OrCondition.jsonDecode(data.or_condition) }
	end

	if data.orCondition ~= nil then
		propCondition.kind = { type = "or_condition", value = v.OrCondition.jsonDecode(data.orCondition) }
	end

	if data.is_empty ~= nil then
		propCondition.kind = { type = "is_empty", value = v.IsEmptyCondition.jsonDecode(data.is_empty) }
	end

	if data.isEmpty ~= nil then
		propCondition.kind = { type = "is_empty", value = v.IsEmptyCondition.jsonDecode(data.isEmpty) }
	end

	if data.is_not_empty ~= nil then
		propCondition.kind = { type = "is_not_empty", value = v.IsNotEmptyCondition.jsonDecode(data.is_not_empty) }
	end

	if data.isNotEmpty ~= nil then
		propCondition.kind = { type = "is_not_empty", value = v.IsNotEmptyCondition.jsonDecode(data.isNotEmpty) }
	end

	if data.contains ~= nil then
		propCondition.kind = { type = "contains", value = v.ContainsCondition.jsonDecode(data.contains) }
	end

	return propCondition
end

PropCondition.descriptor = {
	name = "PropCondition",
	fullName = "roblox.apppageplatform.shared.v1beta1.PropCondition",
}

v.PropCondition = PropCondition

typeRegistry.default:register(v.PropCondition)

local ComparisonCondition = {}
ComparisonCondition.__index = ComparisonCondition

function ComparisonCondition.new(data)
	return setmetatable({
		field = (data == nil or data.field == nil) and "" or data.field,
		op = if data == nil or data.op == nil
			then assert(v.ComparisonCondition_Op.fromNumber(0), "Enum has no 0 default")
			else data.op,
		kind = if data == nil or data.kind == nil then nil else data.kind,
	}, ComparisonCondition)
end

function ComparisonCondition:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.field ~= nil and self.field ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.field)
	end

	if self.op ~= nil and (self.op ~= nil and self.op ~= 0 or self.op ~= v.ComparisonCondition_Op.fromNumber(0)) then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, v.ComparisonCondition_Op.toNumber(self.op))
	end

	if self.kind ~= nil then
		if self.kind.type == "string_value" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "bool_value" then
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.varint)
			source, v2 = proto.writeVarInt(source, v2, if self.kind.value then 1 else 0)
		elseif self.kind.type == "int32_value" then
			source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.varint)
			source, v2 = proto.writeVarInt(source, v2, self.kind.value)
		elseif self.kind.type == "int64_value" then
			source, v2 = proto.writeTag(source, v2, 6, proto.wireTypes.varint)
			source, v2 = proto.writeVarInt(source, v2, self.kind.value)
		elseif self.kind.type == "float_value" then
			source, v2 = proto.writeTag(source, v2, 7, proto.wireTypes.i32)
			source, v2 = proto.writeFloat(source, v2, self.kind.value)
		elseif self.kind.type == "double_value" then
			source, v2 = proto.writeTag(source, v2, 8, proto.wireTypes.i64)
			source, v2 = proto.writeDouble(source, v2, self.kind.value)
		elseif self.kind.type == "binding_path_value" then
			source, v2 = proto.writeTag(source, v2, 9, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ComparisonCondition.decode(buf: buffer)
	local comparisonCondition = ComparisonCondition.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 2 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				comparisonCondition.op = v.ComparisonCondition_Op.fromNumber(varIntI32) or varIntI32
			elseif tag == 4 then
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)
				comparisonCondition.kind = { type = "bool_value", value = varInt ~= 0 }
			elseif tag == 5 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				comparisonCondition.kind = { type = "int32_value", value = varIntI32 }
			elseif tag == 6 then
				local varIntI64
				varIntI64, v2 = proto.readVarIntI64(buf, v2)
				comparisonCondition.kind = { type = "int64_value", value = varIntI64 }
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				comparisonCondition.field = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				comparisonCondition.kind = { type = "string_value", value = buffer.tostring(buf2) }
			elseif tag == 9 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				comparisonCondition.kind = { type = "binding_path_value", value = buffer.tostring(buf2) }
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			if tag == 7 then
				local float
				float, v2 = proto.readFloat(buf, v2)
				comparisonCondition.kind = { type = "float_value", value = float }
			else
				local _, v4 = proto.readFixed32(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.i64 then
			if tag == 8 then
				local double
				double, v2 = proto.readDouble(buf, v2)
				comparisonCondition.kind = { type = "double_value", value = double }
			else
				local _, v4 = proto.readFixed64(buf, v2)
				v2 = v4
			end
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return comparisonCondition
end

function ComparisonCondition:jsonEncode()
	local v2 = {}

	if self.field ~= nil and self.field ~= "" then
		v2.field = self.field
	end

	if self.op ~= nil and (self.op ~= nil and self.op ~= 0 or self.op ~= v.ComparisonCondition_Op.fromNumber(0)) then
		if typeof(self.op) == "number" then
			v2.op = self.op
		else
			v2.op = v.ComparisonCondition_Op.toNumber(self.op)
		end
	end

	if self.kind ~= nil then
		if self.kind.type == "string_value" then
			v2.stringValue = self.kind.value
		elseif self.kind.type == "bool_value" then
			v2.boolValue = self.kind.value
		elseif self.kind.type == "int32_value" then
			v2.int32Value = self.kind.value
		elseif self.kind.type == "int64_value" then
			v2.int64Value = self.kind.value
		elseif self.kind.type == "float_value" then
			v2.floatValue = proto.json.serializeNumber(self.kind.value)
		elseif self.kind.type == "double_value" then
			v2.doubleValue = proto.json.serializeNumber(self.kind.value)
		elseif self.kind.type == "binding_path_value" then
			v2.bindingPathValue = self.kind.value
		end
	end

	return v2
end

function ComparisonCondition:jsonDecode()
	local comparisonCondition = ComparisonCondition.new()

	if self.field ~= nil then
		comparisonCondition.field = self.field
	end

	if self.op ~= nil then
		if typeof(self.op) == "number" then
			comparisonCondition.op = v.ComparisonCondition_Op.fromNumber(self.op) or self.op
		else
			comparisonCondition.op = v.ComparisonCondition_Op.fromName(self.op) or self.op
		end
	end

	if self.string_value ~= nil then
		comparisonCondition.kind = { type = "string_value", value = self.string_value }
	end

	if self.stringValue ~= nil then
		comparisonCondition.kind = { type = "string_value", value = self.stringValue }
	end

	if self.bool_value ~= nil then
		comparisonCondition.kind = { type = "bool_value", value = self.bool_value }
	end

	if self.boolValue ~= nil then
		comparisonCondition.kind = { type = "bool_value", value = self.boolValue }
	end

	if self.int32_value ~= nil then
		comparisonCondition.kind = { type = "int32_value", value = self.int32_value }
	end

	if self.int32Value ~= nil then
		comparisonCondition.kind = { type = "int32_value", value = self.int32Value }
	end

	if self.int64_value ~= nil then
		comparisonCondition.kind = { type = "int64_value", value = self.int64_value }
	end

	if self.int64Value ~= nil then
		comparisonCondition.kind = { type = "int64_value", value = self.int64Value }
	end

	if self.float_value ~= nil then
		comparisonCondition.kind = { type = "float_value", value = proto.json.deserializeNumber(self.float_value) }
	end

	if self.floatValue ~= nil then
		comparisonCondition.kind = { type = "float_value", value = proto.json.deserializeNumber(self.floatValue) }
	end

	if self.double_value ~= nil then
		comparisonCondition.kind = { type = "double_value", value = proto.json.deserializeNumber(self.double_value) }
	end

	if self.doubleValue ~= nil then
		comparisonCondition.kind = { type = "double_value", value = proto.json.deserializeNumber(self.doubleValue) }
	end

	if self.binding_path_value ~= nil then
		comparisonCondition.kind = { type = "binding_path_value", value = self.binding_path_value }
	end

	if self.bindingPathValue ~= nil then
		comparisonCondition.kind = { type = "binding_path_value", value = self.bindingPathValue }
	end

	return comparisonCondition
end

ComparisonCondition.descriptor = {
	name = "ComparisonCondition",
	fullName = "roblox.apppageplatform.shared.v1beta1.ComparisonCondition",
}

v.ComparisonCondition = ComparisonCondition

typeRegistry.default:register(v.ComparisonCondition)

v.ComparisonCondition_Op = {
	fromNumber = function(value: number): string?
		if value == 0 then
			return "OP_INVALID"
		elseif value == 1 then
			return "OP_LT"
		elseif value == 2 then
			return "OP_LTE"
		elseif value == 3 then
			return "OP_GT"
		elseif value == 4 then
			return "OP_GTE"
		elseif value == 5 then
			return "OP_E"
		elseif value == 6 then
			return "OP_NE"
		end
		return nil
	end,

	toNumber = function(op)
		if op == "OP_INVALID" then
			return 0
		elseif op == "OP_LT" then
			return 1
		elseif op == "OP_LTE" then
			return 2
		elseif op == "OP_GT" then
			return 3
		elseif op == "OP_GTE" then
			return 4
		elseif op == "OP_E" then
			return 5
		elseif op == "OP_NE" then
			return 6
		end
		return op
	end,

	fromName = function(op: string): string?
		if op == "OP_INVALID" then
			return "OP_INVALID"
		elseif op == "OP_LT" then
			return "OP_LT"
		elseif op == "OP_LTE" then
			return "OP_LTE"
		elseif op == "OP_GT" then
			return "OP_GT"
		elseif op == "OP_GTE" then
			return "OP_GTE"
		elseif op == "OP_E" then
			return "OP_E"
		elseif op == "OP_NE" then
			return "OP_NE"
		end
		return nil
	end,
}

local IsNullCondition = {}
IsNullCondition.__index = IsNullCondition

function IsNullCondition.new(p)
	return setmetatable({
		field = (p == nil or p.field == nil) and "" or p.field,
	}, IsNullCondition)
end

function IsNullCondition:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.field ~= nil and self.field ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.field)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function IsNullCondition.decode(buf: buffer)
	local isNullCondition = IsNullCondition.new()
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
				isNullCondition.field = buffer.tostring(buf2)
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

	return isNullCondition
end

function IsNullCondition:jsonEncode()
	local v2 = {}

	if self.field ~= nil and self.field ~= "" then
		v2.field = self.field
	end

	return v2
end

function IsNullCondition:jsonDecode()
	local isNullCondition = IsNullCondition.new()

	if self.field ~= nil then
		isNullCondition.field = self.field
	end

	return isNullCondition
end

IsNullCondition.descriptor = {
	name = "IsNullCondition",
	fullName = "roblox.apppageplatform.shared.v1beta1.IsNullCondition",
}

v.IsNullCondition = IsNullCondition

typeRegistry.default:register(v.IsNullCondition)

local IsNotNullCondition = {}
IsNotNullCondition.__index = IsNotNullCondition

function IsNotNullCondition.new(p)
	return setmetatable({
		field = (p == nil or p.field == nil) and "" or p.field,
	}, IsNotNullCondition)
end

function IsNotNullCondition:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.field ~= nil and self.field ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.field)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function IsNotNullCondition.decode(buf: buffer)
	local isNotNullCondition = IsNotNullCondition.new()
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
				isNotNullCondition.field = buffer.tostring(buf2)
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

	return isNotNullCondition
end

function IsNotNullCondition:jsonEncode()
	local v2 = {}

	if self.field ~= nil and self.field ~= "" then
		v2.field = self.field
	end

	return v2
end

function IsNotNullCondition:jsonDecode()
	local isNotNullCondition = IsNotNullCondition.new()

	if self.field ~= nil then
		isNotNullCondition.field = self.field
	end

	return isNotNullCondition
end

IsNotNullCondition.descriptor = {
	name = "IsNotNullCondition",
	fullName = "roblox.apppageplatform.shared.v1beta1.IsNotNullCondition",
}

v.IsNotNullCondition = IsNotNullCondition

typeRegistry.default:register(v.IsNotNullCondition)

local IsEmptyCondition = {}
IsEmptyCondition.__index = IsEmptyCondition

function IsEmptyCondition.new(p)
	return setmetatable({
		field = (p == nil or p.field == nil) and "" or p.field,
	}, IsEmptyCondition)
end

function IsEmptyCondition:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.field ~= nil and self.field ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.field)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function IsEmptyCondition.decode(buf: buffer)
	local isEmptyCondition = IsEmptyCondition.new()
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
				isEmptyCondition.field = buffer.tostring(buf2)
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

	return isEmptyCondition
end

function IsEmptyCondition:jsonEncode()
	local v2 = {}

	if self.field ~= nil and self.field ~= "" then
		v2.field = self.field
	end

	return v2
end

function IsEmptyCondition:jsonDecode()
	local isEmptyCondition = IsEmptyCondition.new()

	if self.field ~= nil then
		isEmptyCondition.field = self.field
	end

	return isEmptyCondition
end

IsEmptyCondition.descriptor = {
	name = "IsEmptyCondition",
	fullName = "roblox.apppageplatform.shared.v1beta1.IsEmptyCondition",
}

v.IsEmptyCondition = IsEmptyCondition

typeRegistry.default:register(v.IsEmptyCondition)

local IsNotEmptyCondition = {}
IsNotEmptyCondition.__index = IsNotEmptyCondition

function IsNotEmptyCondition.new(p)
	return setmetatable({
		field = (p == nil or p.field == nil) and "" or p.field,
	}, IsNotEmptyCondition)
end

function IsNotEmptyCondition:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.field ~= nil and self.field ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.field)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function IsNotEmptyCondition.decode(buf: buffer)
	local isNotEmptyCondition = IsNotEmptyCondition.new()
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
				isNotEmptyCondition.field = buffer.tostring(buf2)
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

	return isNotEmptyCondition
end

function IsNotEmptyCondition:jsonEncode()
	local v2 = {}

	if self.field ~= nil and self.field ~= "" then
		v2.field = self.field
	end

	return v2
end

function IsNotEmptyCondition:jsonDecode()
	local isNotEmptyCondition = IsNotEmptyCondition.new()

	if self.field ~= nil then
		isNotEmptyCondition.field = self.field
	end

	return isNotEmptyCondition
end

IsNotEmptyCondition.descriptor = {
	name = "IsNotEmptyCondition",
	fullName = "roblox.apppageplatform.shared.v1beta1.IsNotEmptyCondition",
}

v.IsNotEmptyCondition = IsNotEmptyCondition

typeRegistry.default:register(v.IsNotEmptyCondition)

local ContainsCondition = {}
ContainsCondition.__index = ContainsCondition

function ContainsCondition.new(p)
	return setmetatable({
		field = (p == nil or p.field == nil) and "" or p.field,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, ContainsCondition)
end

function ContainsCondition:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.field ~= nil and self.field ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.field)
	end

	if self.kind ~= nil then
		if self.kind.type == "string_value" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "binding_path_value" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ContainsCondition.decode(buf: buffer)
	local containsCondition = ContainsCondition.new()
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
				containsCondition.field = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				containsCondition.kind = { type = "string_value", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				containsCondition.kind = { type = "binding_path_value", value = buffer.tostring(buf2) }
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

	return containsCondition
end

function ContainsCondition:jsonEncode()
	local v2 = {}

	if self.field ~= nil and self.field ~= "" then
		v2.field = self.field
	end

	if self.kind ~= nil then
		if self.kind.type == "string_value" then
			v2.stringValue = self.kind.value
		elseif self.kind.type == "binding_path_value" then
			v2.bindingPathValue = self.kind.value
		end
	end

	return v2
end

function ContainsCondition:jsonDecode()
	local containsCondition = ContainsCondition.new()

	if self.field ~= nil then
		containsCondition.field = self.field
	end

	if self.string_value ~= nil then
		containsCondition.kind = { type = "string_value", value = self.string_value }
	end

	if self.stringValue ~= nil then
		containsCondition.kind = { type = "string_value", value = self.stringValue }
	end

	if self.binding_path_value ~= nil then
		containsCondition.kind = { type = "binding_path_value", value = self.binding_path_value }
	end

	if self.bindingPathValue ~= nil then
		containsCondition.kind = { type = "binding_path_value", value = self.bindingPathValue }
	end

	return containsCondition
end

ContainsCondition.descriptor = {
	name = "ContainsCondition",
	fullName = "roblox.apppageplatform.shared.v1beta1.ContainsCondition",
}

v.ContainsCondition = ContainsCondition

typeRegistry.default:register(v.ContainsCondition)

local AndCondition = {}
AndCondition.__index = AndCondition

function AndCondition.new(p)
	return setmetatable({
		conditions = if p == nil or p.conditions == nil then {} else p.conditions,
	}, AndCondition)
end

function AndCondition:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.conditions ~= nil and #self.conditions > 0 then
		for _, condition in self.conditions do
			local buf = condition:encode()
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function AndCondition.decode(buf: buffer)
	local andCondition = AndCondition.new()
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
				table.insert(andCondition.conditions, v.PropCondition.decode(buf2))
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

	return andCondition
end

function AndCondition:jsonEncode()
	local v2 = {}

	if self.conditions ~= nil and #self.conditions > 0 then
		local conditions = {}
		for _, condition in self.conditions do
			table.insert(conditions, condition:jsonEncode())
		end
		v2.conditions = conditions
	end

	return v2
end

function AndCondition:jsonDecode()
	local andCondition = AndCondition.new()

	if self.conditions ~= nil then
		local conditions = {}
		for _, condition in self.conditions do
			table.insert(conditions, v.PropCondition.jsonDecode(condition))
		end

		andCondition.conditions = conditions
	end

	return andCondition
end

AndCondition.descriptor = {
	name = "AndCondition",
	fullName = "roblox.apppageplatform.shared.v1beta1.AndCondition",
}

v.AndCondition = AndCondition

typeRegistry.default:register(v.AndCondition)

local OrCondition = {}
OrCondition.__index = OrCondition

function OrCondition.new(p)
	return setmetatable({
		conditions = if p == nil or p.conditions == nil then {} else p.conditions,
	}, OrCondition)
end

function OrCondition:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.conditions ~= nil and #self.conditions > 0 then
		for _, condition in self.conditions do
			local buf = condition:encode()
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function OrCondition.decode(buf: buffer)
	local orCondition = OrCondition.new()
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
				table.insert(orCondition.conditions, v.PropCondition.decode(buf2))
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

	return orCondition
end

function OrCondition:jsonEncode()
	local v2 = {}

	if self.conditions ~= nil and #self.conditions > 0 then
		local conditions = {}
		for _, condition in self.conditions do
			table.insert(conditions, condition:jsonEncode())
		end
		v2.conditions = conditions
	end

	return v2
end

function OrCondition:jsonDecode()
	local orCondition = OrCondition.new()

	if self.conditions ~= nil then
		local conditions = {}
		for _, condition in self.conditions do
			table.insert(conditions, v.PropCondition.jsonDecode(condition))
		end

		orCondition.conditions = conditions
	end

	return orCondition
end

OrCondition.descriptor = {
	name = "OrCondition",
	fullName = "roblox.apppageplatform.shared.v1beta1.OrCondition",
}

v.OrCondition = OrCondition

typeRegistry.default:register(v.OrCondition)

return {
	PropCondition = v.PropCondition,
	ComparisonCondition = v.ComparisonCondition,
	ComparisonCondition_Op = v.ComparisonCondition_Op,
	IsNullCondition = v.IsNullCondition,
	IsNotNullCondition = v.IsNotNullCondition,
	IsEmptyCondition = v.IsEmptyCondition,
	IsNotEmptyCondition = v.IsNotEmptyCondition,
	ContainsCondition = v.ContainsCondition,
	AndCondition = v.AndCondition,
	OrCondition = v.OrCondition,
}