local proto = require(script.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local Struct = {}
Struct.__index = Struct

function Struct.new(p)
	return setmetatable({
		fields = if p == nil or p.fields == nil then {} else p.fields,
	}, Struct)
end

function Struct:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.fields ~= nil and next(self.fields) ~= nil then
		for k, field in self.fields do
			local buf = buffer.create(0)

			local v3, v4 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeString(v3, v4, k)
			local fieldBuf = field:encode()
			v3, v4 = proto.writeTag(v3, v4, 2, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeBuffer(v3, v4, fieldBuf, buffer.len(fieldBuf))
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v3, v4)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function Struct.decode(buf: buffer)
	local struct = Struct.new()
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

				local decoded = v.Struct_FieldsEntry.decode(buf2)

				local value = v.Value.new()

				struct.fields[decoded.key or ""] = decoded.value or value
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

	return struct
end

function Struct:jsonEncode()
	local jsonEncodes = {}

	for k, field in self.fields do
		jsonEncodes[k] = v.Value.jsonEncode(field)
	end

	return jsonEncodes
end

function Struct.jsonDecode(items)
	local fields = {}

	for k, item in items do
		fields[k] = v.Value.jsonDecode(item)
	end

	return Struct.new({ fields = fields })
end

Struct.descriptor = {
	name = "Struct",
	fullName = "google.protobuf.Struct",
}

v.Struct = Struct

typeRegistry.default:register(v.Struct)

local Struct_FieldsEntry = {}
Struct_FieldsEntry.__index = Struct_FieldsEntry

function Struct_FieldsEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, Struct_FieldsEntry)
end

function Struct_FieldsEntry:encode(): buffer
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

function Struct_FieldsEntry.decode(buf: buffer)
	local struct_FieldsEntry = Struct_FieldsEntry.new()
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
				struct_FieldsEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				struct_FieldsEntry.value = v.Value.decode(buf2)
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

	return struct_FieldsEntry
end

function Struct_FieldsEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function Struct_FieldsEntry:jsonDecode()
	local struct_FieldsEntry = Struct_FieldsEntry.new()

	if self.key ~= nil then
		struct_FieldsEntry.key = self.key
	end

	if self.value ~= nil then
		struct_FieldsEntry.value = v.Value.jsonDecode(self.value)
	end

	return struct_FieldsEntry
end

Struct_FieldsEntry.descriptor = {
	name = "Struct_FieldsEntry",
	fullName = "google.protobuf.FieldsEntry",
}

v.Struct_FieldsEntry = Struct_FieldsEntry

typeRegistry.default:register(v.Struct_FieldsEntry)

local Value = {}
Value.__index = Value

function Value.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, Value)
end

function Value:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "null_value" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)
			source, v2 = proto.writeVarInt(source, v2, v.NullValue.toNumber(self.kind.value))
		elseif self.kind.type == "number_value" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.i64)
			source, v2 = proto.writeDouble(source, v2, self.kind.value)
		elseif self.kind.type == "string_value" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "bool_value" then
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.varint)
			source, v2 = proto.writeVarInt(source, v2, if self.kind.value then 1 else 0)
		elseif self.kind.type == "struct_value" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.kind.type == "list_value" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 6, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function Value.decode(buf: buffer)
	local value = Value.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				value.kind = {
					type = "null_value",
					value = v.NullValue.fromNumber(varIntI32) or varIntI32,
				}
			elseif tag == 4 then
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)
				value.kind = { type = "bool_value", value = varInt ~= 0 }
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				value.kind = { type = "string_value", value = buffer.tostring(buf2) }
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				value.kind = { type = "struct_value", value = v.Struct.decode(buf2) }
			elseif tag == 6 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				value.kind = { type = "list_value", value = v.ListValue.decode(buf2) }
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
				value.kind = { type = "number_value", value = double }
			else
				local _, v4 = proto.readFixed64(buf, v2)
				v2 = v4
			end
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return value
end

function Value:jsonEncode()
	local kind = self.kind

	if kind == nil or kind.type == "null_value" then
		return nil
	elseif kind.type == "number_value" or kind.type == "string_value" or kind.type == "bool_value" then
		return kind.value
	elseif kind.type == "list_value" then
		return v.ListValue.jsonEncode(kind.value)
	elseif kind.type == "struct_value" then
		return v.Struct.jsonEncode(kind.value)
	end
	return kind.type
end

function Value.jsonDecode(value)
	if value == nil then
		return Value.new({ kind = { type = "null_value", value = "NULL_VALUE" } })
	elseif typeof(value) == "number" then
		return Value.new({ kind = { type = "number_value", value = value } })
	elseif typeof(value) == "string" then
		return Value.new({ kind = { type = "string_value", value = value } })
	elseif typeof(value) == "boolean" then
		return Value.new({ kind = { type = "bool_value", value = value } })
	elseif typeof(value) == "table" then
		local count = 0
		for _ in value do
			count += 1
			if count > #value then
				break
			end
		end

		if count == #value then
			return Value.new({ kind = { type = "list_value", value = v.ListValue.jsonDecode(value) } })
		end
		return Value.new({ kind = { type = "struct_value", value = v.Struct.jsonDecode(value) } })
	end

	error(`Unknown input type: {typeof(value)}`)
end

Value.descriptor = {
	name = "Value",
	fullName = "google.protobuf.Value",
}

v.Value = Value

typeRegistry.default:register(v.Value)

local ListValue = {}
ListValue.__index = ListValue

function ListValue.new(p)
	return setmetatable({
		values = if p == nil or p.values == nil then {} else p.values,
	}, ListValue)
end

function ListValue:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.values ~= nil and #self.values > 0 then
		for _, value in self.values do
			local buf = value:encode()
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ListValue.decode(buf: buffer)
	local listValue = ListValue.new()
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
				table.insert(listValue.values, v.Value.decode(buf2))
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

	return listValue
end

function ListValue:jsonEncode()
	local jsonEncodes = {}

	for _, value in self.values do
		table.insert(jsonEncodes, v.Value.jsonEncode(value))
	end

	return jsonEncodes
end

function ListValue.jsonDecode(items)
	local values = {}

	for _, item in items do
		table.insert(values, v.Value.jsonDecode(item))
	end

	return ListValue.new({ values = values })
end

ListValue.descriptor = {
	name = "ListValue",
	fullName = "google.protobuf.ListValue",
}

v.ListValue = ListValue

typeRegistry.default:register(v.ListValue)

v.NullValue = {
	fromNumber = function(varIntI32: number): string?
		if varIntI32 == 0 then
			return "NULL_VALUE"
		end
		return nil
	end,

	toNumber = function(value: string)
		if value == "NULL_VALUE" then
			return 0
		end
		return value
	end,

	fromName = function(kind: string): string?
		if kind == "NULL_VALUE" then
			return "NULL_VALUE"
		end
		return nil
	end,
}

return {
	Struct = v.Struct,
	Value = v.Value,
	ListValue = v.ListValue,
	NullValue = v.NullValue,
}