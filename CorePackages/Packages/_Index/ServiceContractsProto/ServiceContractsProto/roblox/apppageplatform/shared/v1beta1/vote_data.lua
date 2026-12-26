local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = {}

local custom_options = require(script.Parent.custom_options)

local VoteData = {}
VoteData.__index = VoteData

function VoteData.new(data)
	return setmetatable({
		total_up_votes = if data == nil or data.total_up_votes == nil then 0 else data.total_up_votes,
		total_down_votes = if data == nil or data.total_down_votes == nil then 0 else data.total_down_votes,
		user_vote = if data == nil or data.user_vote == nil then nil else data.user_vote,
	}, VoteData)
end

function VoteData:encode(): buffer
	local source = buffer.create(0)
	local v = 0

	if self.total_up_votes ~= nil and self.total_up_votes ~= 0 then
		source, v = proto.writeTag(source, v, 1, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.total_up_votes)
	end

	if self.total_down_votes ~= nil and self.total_down_votes ~= 0 then
		source, v = proto.writeTag(source, v, 2, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.total_down_votes)
	end

	if self.user_vote ~= nil then
		source, v = proto.writeTag(source, v, 3, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, if self.user_vote then 1 else 0)
	end

	local buf = buffer.create(v)
	buffer.copy(buf, 0, source, 0, v)
	return buf
end

function VoteData.decode(buf: buffer)
	local voteData = VoteData.new()
	local v = 0

	while v < buffer.len(buf) do
		local tag, v2
		tag, v2, v = proto.readTag(buf, v)

		if v2 == proto.wireTypes.varint then
			if tag == 1 then
				local total_up_votes
				total_up_votes, v = proto.readVarIntI64(buf, v)
				voteData.total_up_votes = total_up_votes
			elseif tag == 2 then
				local total_down_votes
				total_down_votes, v = proto.readVarIntI64(buf, v)
				voteData.total_down_votes = total_down_votes
			elseif tag == 3 then
				local varInt
				varInt, v = proto.readVarInt(buf, v)
				voteData.user_vote = varInt ~= 0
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

	return voteData
end

function VoteData:jsonEncode()
	local v = {}

	if self.total_up_votes ~= nil and self.total_up_votes ~= 0 then
		v.totalUpVotes = self.total_up_votes
	end

	if self.total_down_votes ~= nil and self.total_down_votes ~= 0 then
		v.totalDownVotes = self.total_down_votes
	end

	if self.user_vote ~= nil then
		v.userVote = self.user_vote
	end

	return v
end

function VoteData:jsonDecode()
	local voteData = VoteData.new()

	if self.total_up_votes ~= nil then
		voteData.total_up_votes = self.total_up_votes
	end

	if self.totalUpVotes ~= nil then
		voteData.total_up_votes = self.totalUpVotes
	end

	if self.total_down_votes ~= nil then
		voteData.total_down_votes = self.total_down_votes
	end

	if self.totalDownVotes ~= nil then
		voteData.total_down_votes = self.totalDownVotes
	end

	if self.user_vote ~= nil then
		voteData.user_vote = self.user_vote
	end

	if self.userVote ~= nil then
		voteData.user_vote = self.userVote
	end

	return voteData
end

VoteData.descriptor = {
	name = "VoteData",
	fullName = "roblox.apppageplatform.shared.v1beta1.VoteData",
}

v.VoteData = VoteData

typeRegistry.default:register(v.VoteData)

return { VoteData = v.VoteData }