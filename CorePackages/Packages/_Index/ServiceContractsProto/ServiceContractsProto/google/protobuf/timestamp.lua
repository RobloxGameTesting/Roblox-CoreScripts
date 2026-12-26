local proto = require(script.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.proto.typeRegistry)

local v = {}

local Timestamp = {}
Timestamp.__index = Timestamp

function Timestamp.new(p)
	return setmetatable({
		seconds = if p == nil or p.seconds == nil then 0 else p.seconds,
		nanos = if p == nil or p.nanos == nil then 0 else p.nanos,
	}, Timestamp)
end

function Timestamp:encode(): buffer
	local source = buffer.create(0)
	local v = 0

	if self.seconds ~= nil and self.seconds ~= 0 then
		source, v = proto.writeTag(source, v, 1, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.seconds)
	end

	if self.nanos ~= nil and self.nanos ~= 0 then
		source, v = proto.writeTag(source, v, 2, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.nanos)
	end

	local buf = buffer.create(v)
	buffer.copy(buf, 0, source, 0, v)
	return buf
end

function Timestamp.decode(buf: buffer)
	local timestamp = Timestamp.new()
	local v = 0

	while v < buffer.len(buf) do
		local tag, v2
		tag, v2, v = proto.readTag(buf, v)

		if v2 == proto.wireTypes.varint then
			if tag == 1 then
				local seconds
				seconds, v = proto.readVarIntI64(buf, v)
				timestamp.seconds = seconds
			elseif tag == 2 then
				local nanos
				nanos, v = proto.readVarIntI32(buf, v)
				timestamp.nanos = nanos
			else
				local _, v3 = proto.readVarInt(buf, v)
				v = v3
			end
		elseif v2 == proto.wireTypes.lengthDelimited then
			local varInt
			varInt, v = proto.readVarInt(buf, v)

			v += varInt
		elseif v2 == proto.wireTypes.i32 then
			local _, v3 = proto.readFixed32(buf, v)
			v = v3
		elseif v2 == proto.wireTypes.i64 then
			local _, v3 = proto.readFixed64(buf, v)
			v = v3
		else
			error("Unsupported wire type: " .. v2)
		end
	end

	return timestamp
end

local function serializeFractionalNanos(nanos: number): string
	if nanos % 1_000_000 == 0 then
		return string.format(".%03d", nanos)
	elseif nanos % 1000 == 0 then
		return string.format(".%06d", nanos)
	end
	return string.format(".%09d", nanos)
end

local function deserializeFractionalNanos(p: string) -- 1 equivalent call inferred from this helper
	local result = assert(tonumber(p), "Invalid nanos string received, couldn't turn into a number")
	for i = #p + 1, 9 do
		result += 10 ^ (i - 1)
	end

	return result
end

function Timestamp:jsonEncode(): string
	if self.seconds > 253402300799 then
		error("Invalid timestamp provided: years after 9999 are not supported")
	end

	if self.seconds < -62135596800 then
		error("Invalid timestamp provided: years before 0001 are not supported")
	end

	local result = os.date("!*t", self.seconds or 0)
	if result == nil then
		error("Invalid timestamp provided: exceeded supported timestamp range on this platform")
	end

	return string.format(
		"%04d-%02d-%02dT%02d:%02d:%02d%sZ",
		result.year,
		result.month,
		result.day,
		result.hour,
		result.min,
		result.sec,
		self.nanos == 0 and "" or serializeFractionalNanos(self.nanos)
	)
end

function Timestamp.jsonDecode(text)
	local match, match2, match3, match4, match5, match6, text2 = string.match(
		text,
		"^([0-9]+)-([0-9]+)-([0-9]+)T([0-9]+):([0-9]+):([0-9]+)(.*)Z$"
	)

	if
		match == nil
		or match2 == nil
		or match3 == nil
		or match4 == nil
		or match5 == nil
		or match6 == nil
		or text2 == nil
	then
		error("Invalid timestamp provided")
	end

	local nanos = 0
	if #text2 ~= 0 then
		local result = string.match(text2, "^%.([0-9]+)$")
		if result == nil then
			error("Invalid nanoseconds provided in timestamp: `" .. text2 .. "`")
		end
		nanos = deserializeFractionalNanos(result) -- inferred equivalent call
	end

	local seconds = os.time({
		year = assert(tonumber(match), "Invalid formatted year"),
		month = assert(tonumber(match2), "Invalid formatted month"),
		day = assert(tonumber(match3), "Invalid formatted day"),
		hour = assert(tonumber(match4), "Invalid formatted hour"),
		min = assert(tonumber(match5), "Invalid formatted min"),
		sec = assert(tonumber(match6), "Invalid formatted sec"),
	})

	return Timestamp.new({
		seconds = seconds,
		nanos = nanos,
	})
end

Timestamp.descriptor = {
	name = "Timestamp",
	fullName = "google.protobuf.Timestamp",
}

v.Timestamp = Timestamp

typeRegistry.default:register(v.Timestamp)

return { Timestamp = v.Timestamp }