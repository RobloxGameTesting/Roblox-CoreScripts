local proto = require(script.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.proto.typeRegistry)

local v = {}

local Duration = {}
Duration.__index = Duration

function Duration.new(p)
	return setmetatable({
		seconds = if p == nil or p.seconds == nil then 0 else p.seconds,
		nanos = if p == nil or p.nanos == nil then 0 else p.nanos,
	}, Duration)
end

function Duration:encode(): buffer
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

function Duration.decode(buf: buffer)
	local duration = Duration.new()
	local v = 0

	while v < buffer.len(buf) do
		local tag, v2
		tag, v2, v = proto.readTag(buf, v)

		if v2 == proto.wireTypes.varint then
			if tag == 1 then
				local seconds
				seconds, v = proto.readVarIntI64(buf, v)
				duration.seconds = seconds
			elseif tag == 2 then
				local nanos
				nanos, v = proto.readVarIntI32(buf, v)
				duration.nanos = nanos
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

	return duration
end

local function serializeFractionalNanos(nanos: number): string
	nanos *= math.sign(nanos)

	local text = tostring(nanos)
	local count = 9 - #text
	local text2 = string.rep("0", count)

	while text:sub(-1) == "0" do
		text = text:sub(1, -2)
	end

	return `.{text2}{text}s`
end

local function deserializeFractionalNanos(match: string) -- 1 equivalent call inferred from this helper
	local result = assert(tonumber(match), "Invalid nanos string received, couldn't turn into a number")
	for _ = #match + 1, 9 do
		result *= 10
	end

	return result
end

function Duration:jsonEncode(): string
	assert(
		self.seconds == nil or self.seconds >= -315_576_000_000 and self.seconds <= 315_576_000_000,
		"Seconds out of range"
	)

	assert(self.nanos == nil or self.nanos >= -999999999 and self.nanos <= 999999999, "Nanoseconds out of range")

	if self.nanos == nil or self.nanos == 0 or self.nanos % 1_000_000_000 == 0 then
		return `{self.seconds}s`
	end

	local text = self.seconds == 0 and math.sign(self.nanos) == -1 and "-" or ""
	return string.format("%s%d%s", text, self.seconds or 0, serializeFractionalNanos(self.nanos))
end

function Duration.jsonDecode(text)
	local result = string.match(text, "^([%-0-9]+)s$")
	local seconds
	local nanos = 0
	if result ~= nil then
		seconds = assert(
			tonumber(result),
			"Invalid duration string received--was formatted as just having seconds, but wasn't a properly formatted int"
		)
	else
		local match, match2 = string.match(text, "^([%-0-9]+)%.([0-9]+)s$")
		assert(match ~= nil, "Invalid duration string received--seconds provided are invalid")
		assert(match2 ~= nil, "Invalid duration string received--nanos provided are invalid")

		seconds = assert(tonumber(match), "Invalid duration string received--seconds provided are invalid")
		nanos = deserializeFractionalNanos(match2) * (match:sub(1, 1) == "-" and -1 or 1) -- inferred equivalent call
	end

	if seconds > 315_576_000_000 then
		error(`Duration seconds cannot exceed {315_576_000_000}`)
	elseif seconds < -315_576_000_000 then
		error(`Duration seconds cannot be less than {-315_576_000_000}`)
	end

	return Duration.new({
		seconds = seconds,
		nanos = nanos,
	})
end

Duration.descriptor = {
	name = "Duration",
	fullName = "google.protobuf.Duration",
}

v.Duration = Duration

typeRegistry.default:register(v.Duration)

return { Duration = v.Duration }