local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = {}

local PlayabilityData = {}
PlayabilityData.__index = PlayabilityData

function PlayabilityData.new(p)
	return setmetatable({
		is_playable = p ~= nil and p.is_playable ~= nil and p.is_playable,
		playability_status = (p == nil or p.playability_status == nil) and "" or p.playability_status,
	}, PlayabilityData)
end

function PlayabilityData:encode(): buffer
	local source = buffer.create(0)
	local v = 0

	if self.is_playable then
		source, v = proto.writeTag(source, v, 1, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, if self.is_playable then 1 else 0)
	end

	if self.playability_status ~= nil and self.playability_status ~= "" then
		source, v = proto.writeTag(source, v, 2, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.playability_status)
	end

	local buf = buffer.create(v)
	buffer.copy(buf, 0, source, 0, v)
	return buf
end

function PlayabilityData.decode(buf: buffer)
	local playabilityData = PlayabilityData.new()
	local v = 0

	while v < buffer.len(buf) do
		local tag, v2
		tag, v2, v = proto.readTag(buf, v)

		if v2 == proto.wireTypes.varint then
			if tag == 1 then
				local varInt
				varInt, v = proto.readVarInt(buf, v)
				playabilityData.is_playable = varInt ~= 0
			else
				local _, v3 = proto.readVarInt(buf, v)
				v = v3
			end
		elseif v2 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				playabilityData.playability_status = buffer.tostring(buf2)
			else
				local varInt
				varInt, v = proto.readVarInt(buf, v)

				v += varInt
			end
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

	return playabilityData
end

function PlayabilityData:jsonEncode()
	local v = {}

	if self.is_playable then
		v.isPlayable = self.is_playable
	end

	if self.playability_status ~= nil and self.playability_status ~= "" then
		v.playabilityStatus = self.playability_status
	end

	return v
end

function PlayabilityData:jsonDecode()
	local playabilityData = PlayabilityData.new()

	if self.is_playable ~= nil then
		playabilityData.is_playable = self.is_playable
	end

	if self.isPlayable ~= nil then
		playabilityData.is_playable = self.isPlayable
	end

	if self.playability_status ~= nil then
		playabilityData.playability_status = self.playability_status
	end

	if self.playabilityStatus ~= nil then
		playabilityData.playability_status = self.playabilityStatus
	end

	return playabilityData
end

PlayabilityData.descriptor = {
	name = "PlayabilityData",
	fullName = "roblox.apppageplatform.shared.v1beta1.PlayabilityData",
}

v.PlayabilityData = PlayabilityData

typeRegistry.default:register(v.PlayabilityData)

return { PlayabilityData = v.PlayabilityData }