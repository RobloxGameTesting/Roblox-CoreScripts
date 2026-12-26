local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = {}

local LeaderboardStatsData = {}
LeaderboardStatsData.__index = LeaderboardStatsData

function LeaderboardStatsData.new(data)
	return setmetatable({
		id = (data == nil or data.id == nil) and "" or data.id,
		rank = if data == nil or data.rank == nil then nil else data.rank,
		score = if data == nil or data.score == nil then 0 else data.score,
	}, LeaderboardStatsData)
end

function LeaderboardStatsData:encode(): buffer
	local source = buffer.create(0)
	local v = 0

	if self.id ~= nil and self.id ~= "" then
		source, v = proto.writeTag(source, v, 1, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.id)
	end

	if self.rank ~= nil then
		source, v = proto.writeTag(source, v, 2, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.rank)
	end

	if self.score ~= nil and self.score ~= 0 then
		source, v = proto.writeTag(source, v, 3, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.score)
	end

	local buf = buffer.create(v)
	buffer.copy(buf, 0, source, 0, v)
	return buf
end

function LeaderboardStatsData.decode(buf: buffer)
	local leaderboardStatsData = LeaderboardStatsData.new()
	local v = 0

	while v < buffer.len(buf) do
		local tag, v2
		tag, v2, v = proto.readTag(buf, v)

		if v2 == proto.wireTypes.varint then
			if tag == 2 then
				local rank
				rank, v = proto.readVarIntI64(buf, v)
				leaderboardStatsData.rank = rank
			elseif tag == 3 then
				local score
				score, v = proto.readVarIntI64(buf, v)
				leaderboardStatsData.score = score
			else
				local _, v3 = proto.readVarInt(buf, v)
				v = v3
			end
		elseif v2 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				leaderboardStatsData.id = buffer.tostring(buf2)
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

	return leaderboardStatsData
end

function LeaderboardStatsData:jsonEncode()
	local v = {}

	if self.id ~= nil and self.id ~= "" then
		v.id = self.id
	end

	if self.rank ~= nil then
		v.rank = self.rank
	end

	if self.score ~= nil and self.score ~= 0 then
		v.score = self.score
	end

	return v
end

function LeaderboardStatsData:jsonDecode()
	local leaderboardStatsData = LeaderboardStatsData.new()

	if self.id ~= nil then
		leaderboardStatsData.id = self.id
	end

	if self.rank ~= nil then
		leaderboardStatsData.rank = self.rank
	end

	if self.score ~= nil then
		leaderboardStatsData.score = self.score
	end

	return leaderboardStatsData
end

LeaderboardStatsData.descriptor = {
	name = "LeaderboardStatsData",
	fullName = "roblox.apppageplatform.shared.v1beta1.LeaderboardStatsData",
}

v.LeaderboardStatsData = LeaderboardStatsData

typeRegistry.default:register(v.LeaderboardStatsData)

return { LeaderboardStatsData = v.LeaderboardStatsData }