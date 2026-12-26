local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = {}

local UniverseUserVoteData = {}
UniverseUserVoteData.__index = UniverseUserVoteData

function UniverseUserVoteData.new(data)
	return setmetatable({
		user_vote = if data == nil or data.user_vote == nil then nil else data.user_vote,
		can_vote = data ~= nil and data.can_vote ~= nil and data.can_vote,
		reason_for_not_voteable = (data == nil or data.reason_for_not_voteable == nil) and ""
			or data.reason_for_not_voteable,
	}, UniverseUserVoteData)
end

function UniverseUserVoteData:encode(): buffer
	local source = buffer.create(0)
	local v = 0

	if self.user_vote ~= nil then
		source, v = proto.writeTag(source, v, 1, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, if self.user_vote then 1 else 0)
	end

	if self.can_vote then
		source, v = proto.writeTag(source, v, 2, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, if self.can_vote then 1 else 0)
	end

	if self.reason_for_not_voteable ~= nil and self.reason_for_not_voteable ~= "" then
		source, v = proto.writeTag(source, v, 3, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.reason_for_not_voteable)
	end

	local buf = buffer.create(v)
	buffer.copy(buf, 0, source, 0, v)
	return buf
end

function UniverseUserVoteData.decode(buf: buffer)
	local universeUserVoteData = UniverseUserVoteData.new()
	local v = 0

	while v < buffer.len(buf) do
		local tag, v2
		tag, v2, v = proto.readTag(buf, v)

		if v2 == proto.wireTypes.varint then
			if tag == 1 then
				local varInt
				varInt, v = proto.readVarInt(buf, v)
				universeUserVoteData.user_vote = varInt ~= 0
			elseif tag == 2 then
				local varInt
				varInt, v = proto.readVarInt(buf, v)
				universeUserVoteData.can_vote = varInt ~= 0
			else
				local _, v3 = proto.readVarInt(buf, v)
				v = v3
			end
		elseif v2 == proto.wireTypes.lengthDelimited then
			if tag == 3 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				universeUserVoteData.reason_for_not_voteable = buffer.tostring(buf2)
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

	return universeUserVoteData
end

function UniverseUserVoteData:jsonEncode()
	local v = {}

	if self.user_vote ~= nil then
		v.userVote = self.user_vote
	end

	if self.can_vote then
		v.canVote = self.can_vote
	end

	if self.reason_for_not_voteable ~= nil and self.reason_for_not_voteable ~= "" then
		v.reasonForNotVoteable = self.reason_for_not_voteable
	end

	return v
end

function UniverseUserVoteData:jsonDecode()
	local universeUserVoteData = UniverseUserVoteData.new()

	if self.user_vote ~= nil then
		universeUserVoteData.user_vote = self.user_vote
	end

	if self.userVote ~= nil then
		universeUserVoteData.user_vote = self.userVote
	end

	if self.can_vote ~= nil then
		universeUserVoteData.can_vote = self.can_vote
	end

	if self.canVote ~= nil then
		universeUserVoteData.can_vote = self.canVote
	end

	if self.reason_for_not_voteable ~= nil then
		universeUserVoteData.reason_for_not_voteable = self.reason_for_not_voteable
	end

	if self.reasonForNotVoteable ~= nil then
		universeUserVoteData.reason_for_not_voteable = self.reasonForNotVoteable
	end

	return universeUserVoteData
end

UniverseUserVoteData.descriptor = {
	name = "UniverseUserVoteData",
	fullName = "roblox.apppageplatform.shared.v1beta1.UniverseUserVoteData",
}

v.UniverseUserVoteData = UniverseUserVoteData

typeRegistry.default:register(v.UniverseUserVoteData)

return { UniverseUserVoteData = v.UniverseUserVoteData }