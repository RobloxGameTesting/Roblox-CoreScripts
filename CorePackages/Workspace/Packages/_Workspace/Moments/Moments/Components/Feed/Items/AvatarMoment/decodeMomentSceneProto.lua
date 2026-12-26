local function readVarint(buf: buffer, offset: number)
	local sum = 0
	local v = 1
	for _ = 1, 10 do
		if offset >= buffer.len(buf) then
			error("MomentScene protobuf ended inside a varint")
		end
		local byte = buffer.readu8(buf, offset)
		offset += 1
		sum += bit32.band(byte, 0x7F) * v
		if byte < 128 then
			return sum, offset
		end
		v *= 128
	end
	error("MomentScene protobuf contains an invalid varint")
end

local function readLengthDelimited(buf: buffer, offset: number)
	local count
	count, offset = readVarint(buf, offset)
	local sum = offset + count
	if count < 0 or buffer.len(buf) < sum then
		error("MomentScene protobuf contains an invalid byte field")
	end
	return buffer.readstring(buf, offset, count), sum
end

local function skipField(buf: buffer, p: number, p2: number)
	if p2 == 0 then
		local _, v = readVarint(buf, p)
		p = v
		return p
	elseif p2 == 1 then
		p += 8
	elseif p2 == 2 then
		local _, v = readLengthDelimited(buf, p)
		p = v
		return p
	elseif p2 == 5 then
		p += 4
	else
		error(`MomentScene protobuf uses unsupported wire type {p2}`)
	end
	if p > buffer.len(buf) then
		error("MomentScene protobuf ended inside a fixed-width field")
	end
	return p
end

local function decodeMomentSceneProto(buf: buffer)
	local momentSceneProto = {}
	local v = 0
	while v < buffer.len(buf) do
		local varint
		varint, v = readVarint(buf, v)
		local scaledVarint = math.floor(varint / 8)
		local remainder = varint % 8
		if scaledVarint == 0 then
			error("MomentScene protobuf contains field number zero")
		end

		if scaledVarint == 1 or scaledVarint == 5 then
			if remainder ~= 2 then
				error(`MomentScene protobuf field {scaledVarint} has the wrong wire type`)
			end
			local lengthDelimited
			lengthDelimited, v = readLengthDelimited(buf, v)
			if scaledVarint == 1 then
				momentSceneProto.camera_metadata = lengthDelimited
			else
				momentSceneProto.emote_name = lengthDelimited
			end
		elseif scaledVarint >= 2 and scaledVarint <= 4 then
			if remainder ~= 0 then
				error(`MomentScene protobuf field {scaledVarint} has the wrong wire type`)
			end
			local varint2
			varint2, v = readVarint(buf, v)
			if scaledVarint == 2 then
				momentSceneProto.outfit_id = varint2
			elseif scaledVarint == 3 then
				momentSceneProto.emote_asset_id = varint2
			else
				momentSceneProto.background_asset_id = varint2
			end
		else
			v = skipField(buf, v, remainder)
		end
	end
	return momentSceneProto
end

return decodeMomentSceneProto