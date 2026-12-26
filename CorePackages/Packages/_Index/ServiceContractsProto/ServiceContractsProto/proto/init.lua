local base64 = require(script.base64)
local message = require(script.message)
local typeRegistry = require(script.typeRegistry)

local Proto = {}

local function readVarIntBytes(buf: buffer, offset: number)
	local v = 0
	local v2 = 0
	local sum = 0

	repeat
		local byte = buffer.readu8(buf, offset)
		local bits = bit32.band(byte, 0x7F)
		v = bit32.bor(v, bit32.lshift(bits, sum))
		v2 = bit32.bor(v2, bit32.lshift(bits, sum - 32))
		sum += 7
		offset += 1
	until not bit32.btest(byte, 128)

	return v, v2, offset
end

function Proto.readVarIntU64(buf: buffer, p: number)
	local varIntBytes, v
	varIntBytes, v, p = readVarIntBytes(buf, p)

	return v * 4294967296 + varIntBytes, p
end

function Proto.readVarIntU32(buf: buffer, p: number)
	local varIntBytes, _, v = readVarIntBytes(buf, p)
	p = v

	return varIntBytes, p
end

function Proto.readVarIntI64(buf: buffer, p: number)
	local v, v2
	v, v2, p = readVarIntBytes(buf, p)

	if v2 < 2147483648 then
		return v2 * 4294967296 + v, p
	end

	v = bit32.bnot(v) + 1
	v2 = bit32.bnot(v2)

	if v > 4294967295 then
		v = 0
		v2 += 1
	end

	return -(v2 * 4294967296 + v), p
end

function Proto.readVarIntI32(buf: buffer, p: number)
	local varIntBytes, _, v = readVarIntBytes(buf, p)
	p = v

	if varIntBytes < 2147483648 then
		return varIntBytes, p
	end

	return varIntBytes - 4294967296, p
end

function Proto.readVarIntS64(buf: buffer, p: number)
	local v, v2
	v, v2, p = readVarIntBytes(buf, p)

	local bits = bit32.btest(v, 1)
	if bits then
		v += 1
		if v > 4294967295 then
			v = 0
			v2 += 1
		end
	end

	if v2 > 4294967295 then
		return -9.223372036854776e18, p
	end

	v = bit32.bor(bit32.rshift(v, 1), bit32.lshift(bit32.band(v2, 1), 31))
	v2 = bit32.rshift(v2, 1)

	if bits then
		return -(v2 * 4294967296 + v), p
	end

	return v2 * 4294967296 + v, p
end

function Proto.readVarIntS32(buf: buffer, p: number)
	local varIntBytes, _, v = readVarIntBytes(buf, p)
	p = v

	if bit32.btest(varIntBytes, 1) then
		return -(varIntBytes + 1) / 2, p
	end

	return varIntBytes / 2, p
end

Proto.readVarInt = Proto.readVarIntI64

function Proto.readFloat(buf: buffer, offset: number): (number, number)
	return buffer.readf32(buf, offset), offset + 4
end

function Proto.readDouble(buf: buffer, offset: number): (number, number)
	return buffer.readf64(buf, offset), offset + 8
end

function Proto.readFixed32(buf: buffer, offset: number): (number, number)
	return buffer.readu32(buf, offset), offset + 4
end

function Proto.readSignedFixed32(buf: buffer, offset: number): (number, number)
	return buffer.readi32(buf, offset), offset + 4
end

function Proto.readFixed64(buf: buffer, offset: number)
	local text = string.format("%08x", buffer.readu32(buf, offset + 4))
		.. string.format("%08x", buffer.readu32(buf, offset))

	return assert(tonumber(text, 16), "Couldn't parse created hex"), offset + 8
end

function Proto.readSignedFixed64(_: buffer, _: number)
	error("TODO: Read sfixed64")
end

function Proto.readTag(buf: buffer, p: number)
	local varInt, v = Proto.readVarInt(buf, p)
	return bit32.rshift(varInt, 3), bit32.band(varInt, 7), v
end

function Proto.readBuffer(source: buffer, p: number)
	local varInt, sourceOffset = Proto.readVarInt(source, p)
	local buf = buffer.create(varInt)
	buffer.copy(buf, 0, source, sourceOffset, varInt)
	return buf, sourceOffset + varInt
end

local function reserveBuffer(buf: buffer, count: number, p: number): buffer
	if buffer.len(buf) - count < p then
		local buf2 = buffer.create(3 ^ math.ceil(math.log(buffer.len(buf) + p, 3)))
		buffer.copy(buf2, 0, buf, 0, count)
		return buf2
	end
	return buf
end

Proto.wireTypes = {
	varint = 0,
	i64 = 1,
	lengthDelimited = 2,
	sgroup = 3,
	egroup = 4,
	i32 = 5,
}

function Proto.writeVarInt(buf: buffer, offset: number, hi: number)
	if hi >= 0 then
		repeat
			buf = reserveBuffer(buf, offset, 1)
			local remainder = hi % 128
			hi //= 128
			buffer.writeu8(buf, offset, if hi == 0 then remainder else remainder + 128)
			offset += 1
		until hi == 0
	else
		local v = -hi
		local v2 = bit32.bnot(v // 4294967296)
		local v3 = bit32.bnot(v % 4294967296) + 1
		if v3 == 4294967296 then
			v3 = 0
			v2 += 1
		end

		buf = reserveBuffer(buf, offset, 10)
		buffer.writeu8(buf, offset, bit32.bor(128, bit32.band(v3, 0x7F)))
		buffer.writeu8(buf, offset + 1, bit32.bor(128, bit32.band(bit32.rshift(v3, 7), 0x7F)))
		buffer.writeu8(buf, offset + 2, bit32.bor(128, bit32.band(bit32.rshift(v3, 14), 0x7F)))
		buffer.writeu8(buf, offset + 3, bit32.bor(128, bit32.band(bit32.rshift(v3, 21), 0x7F)))
		buffer.writeu8(
			buf,
			offset + 4,
			bit32.bor(128, bit32.lshift(bit32.band(v2, 7), 4), bit32.rshift(v3, 28))
		)

		buffer.writeu8(buf, offset + 5, bit32.bor(128, bit32.band(bit32.rshift(v2, 3), 0x7F)))
		buffer.writeu8(buf, offset + 6, bit32.bor(128, bit32.band(bit32.rshift(v2, 10), 0x7F)))
		buffer.writeu8(buf, offset + 7, bit32.bor(128, bit32.band(bit32.rshift(v2, 17), 0x7F)))
		buffer.writeu8(buf, offset + 8, bit32.bor(128, bit32.band(bit32.rshift(v2, 24), 0x7F)))
		buffer.writeu8(buf, offset + 9, bit32.rshift(v2, 31))
		offset += 10
	end

	return buf, offset
end

function Proto.writeVarIntZigZag(buf: buffer, offset: number, value: number)
	local flag = value < 0
	value = math.abs(value)

	local v = value % 4294967296

	local bits = bit32.extract(v, 31)
	v = bit32.lshift(v, 1)
	local v2 = bit32.bor(bit32.lshift(value // 4294967296, 1), bits)

	if flag then
		v -= 1
		if v < 0 then
			v = 4294967295
			v2 -= 1
		end
	end

	repeat
		buf = reserveBuffer(buf, offset, 1)
		local remainder = v % 128
		v = bit32.bor(bit32.rshift(v, 7), bit32.lshift(bit32.band(v2, 0x7F), 25))
		v2 = bit32.rshift(v2, 7)
		local flag2 = v == 0 and v2 == 0
		buffer.writeu8(buf, offset, if flag2 then remainder else remainder + 128)
		offset += 1
	until flag2

	return buf, offset
end

function Proto.writeFloat(buf: buffer, offset: number, value: number)
	buf = reserveBuffer(buf, offset, 4)
	buffer.writef32(buf, offset, value)
	return buf, offset + 4
end

function Proto.writeDouble(buf: buffer, offset: number, value: number)
	buf = reserveBuffer(buf, offset, 8)
	buffer.writef64(buf, offset, value)
	return buf, offset + 8
end

function Proto.writeFixed32(buf: buffer, offset: number, value: number)
	buf = reserveBuffer(buf, offset, 4)
	buffer.writeu32(buf, offset, value)
	return buf, offset + 4
end

function Proto.writeSignedFixed32(buf: buffer, offset: number, value: number)
	buf = reserveBuffer(buf, offset, 4)
	buffer.writei32(buf, offset, value)
	return buf, offset + 4
end

function Proto.writeFixed64(buf: buffer, offset: number, value: number)
	buf = reserveBuffer(buf, offset, 8)

	local text = string.format("%016x", value)
	buffer.writeu32(buf, offset, (assert(tonumber(text:sub(9, 16), 16), "Couldn't parse created hex")))
	buffer.writeu32(buf, offset + 4, (assert(tonumber(text:sub(1, 8), 16), "Couldn't parse created hex")))

	return buf, offset + 8
end

function Proto.writeSignedFixed64(_: buffer, _: number, _: number)
	error("TODO: Write sfixed64")
end

function Proto.writeTag(buf: buffer, offset: number, value: number, p: number)
	return Proto.writeVarInt(buf, offset, bit32.lshift(value, 3) + p)
end

function Proto.writeBuffer(target: buffer, targetOffset: number, source: buffer, count: number)
	target, targetOffset = Proto.writeVarInt(target, targetOffset, count)

	target = reserveBuffer(target, targetOffset, count)
	buffer.copy(target, targetOffset, source, 0, count)

	return target, targetOffset + count
end

function Proto.writeString(target: buffer, targetOffset: number, str: string)
	return Proto.writeBuffer(target, targetOffset, buffer.fromstring(str), #str)
end

Proto.json = {}

function Proto.json.serializeNumber(value: number): number | string
	if value == math.huge then
		return "Infinity"
	elseif value == -math.huge then
		return "-Infinity"
	end
	if value ~= value then return "NaN" end
	return value
end

function Proto.json.deserializeNumber(value)
	if value == "Infinity" then
		return math.huge
	elseif value == "-Infinity" then
		return -math.huge
	elseif value == "NaN" then
		return (0 / 0)
	elseif typeof(value) == "string" then
		local number = tonumber(value)
		assert(number ~= nil, "Number given that could not be parsed")
		return number
	end
	return value
end

function Proto.json.serializeBuffer(buf: buffer)
	return base64.encode(buffer.tostring(buf))
end

function Proto.json.deserializeBuffer(value: string): buffer
	return buffer.fromstring(base64.decode(value))
end

return Proto