local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local FriendRecommendationData = {}
FriendRecommendationData.__index = FriendRecommendationData

function FriendRecommendationData.new(data)
	return setmetatable({
		recommendation_type = if data == nil or data.recommendation_type == nil
			then assert(v.FriendRecommendationData_RecommendationType.fromNumber(0), "Enum has no 0 default")
			else data.recommendation_type,
		context_type = if data == nil or data.context_type == nil then nil else data.context_type,
		mutual_friends_count =
			if data == nil or data.mutual_friends_count == nil then nil else data.mutual_friends_count,
		contact_name = if data == nil or data.contact_name == nil then nil else data.contact_name,
		avatar_thumbnail_url =
			if data == nil or data.avatar_thumbnail_url == nil then nil else data.avatar_thumbnail_url,
		headshot_thumbnail_url =
			if data == nil or data.headshot_thumbnail_url == nil then nil else data.headshot_thumbnail_url,
	}, FriendRecommendationData)
end

function FriendRecommendationData:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if
		self.recommendation_type ~= nil
		and (
			self.recommendation_type ~= nil and self.recommendation_type ~= 0
			or self.recommendation_type ~= v.FriendRecommendationData_RecommendationType.fromNumber(0)
		)
	then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(
			source,
			v2,
			v.FriendRecommendationData_RecommendationType.toNumber(self.recommendation_type)
		)
	end

	if self.context_type ~= nil then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.context_type)
	end

	if self.mutual_friends_count ~= nil then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.mutual_friends_count)
	end

	if self.contact_name ~= nil then
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.contact_name)
	end

	if self.avatar_thumbnail_url ~= nil then
		source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.avatar_thumbnail_url)
	end

	if self.headshot_thumbnail_url ~= nil then
		source, v2 = proto.writeTag(source, v2, 6, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.headshot_thumbnail_url)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function FriendRecommendationData.decode(buf: buffer)
	local friendRecommendationData = FriendRecommendationData.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				friendRecommendationData.recommendation_type = v.FriendRecommendationData_RecommendationType.fromNumber(varIntI32)
					or varIntI32
			elseif tag == 3 then
				local mutual_friends_count
				mutual_friends_count, v2 = proto.readVarIntI32(buf, v2)
				friendRecommendationData.mutual_friends_count = mutual_friends_count
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				friendRecommendationData.context_type = buffer.tostring(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				friendRecommendationData.contact_name = buffer.tostring(buf2)
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				friendRecommendationData.avatar_thumbnail_url = buffer.tostring(buf2)
			elseif tag == 6 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				friendRecommendationData.headshot_thumbnail_url = buffer.tostring(buf2)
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

	return friendRecommendationData
end

function FriendRecommendationData:jsonEncode()
	local v2 = {}

	if
		self.recommendation_type ~= nil
		and (
			self.recommendation_type ~= nil and self.recommendation_type ~= 0
			or self.recommendation_type ~= v.FriendRecommendationData_RecommendationType.fromNumber(0)
		)
	then
		if typeof(self.recommendation_type) == "number" then
			v2.recommendationType = self.recommendation_type
		else
			v2.recommendationType = v.FriendRecommendationData_RecommendationType.toNumber(self.recommendation_type)
		end
	end

	if self.context_type ~= nil then
		v2.contextType = self.context_type
	end

	if self.mutual_friends_count ~= nil then
		v2.mutualFriendsCount = self.mutual_friends_count
	end

	if self.contact_name ~= nil then
		v2.contactName = self.contact_name
	end

	if self.avatar_thumbnail_url ~= nil then
		v2.avatarThumbnailUrl = self.avatar_thumbnail_url
	end

	if self.headshot_thumbnail_url ~= nil then
		v2.headshotThumbnailUrl = self.headshot_thumbnail_url
	end

	return v2
end

function FriendRecommendationData:jsonDecode()
	local friendRecommendationData = FriendRecommendationData.new()

	if self.recommendation_type ~= nil then
		if typeof(self.recommendation_type) == "number" then
			friendRecommendationData.recommendation_type = v.FriendRecommendationData_RecommendationType.fromNumber(self.recommendation_type)
				or self.recommendation_type
		else
			friendRecommendationData.recommendation_type = v.FriendRecommendationData_RecommendationType.fromName(self.recommendation_type)
				or self.recommendation_type
		end
	end

	if self.recommendationType ~= nil then
		if typeof(self.recommendationType) == "number" then
			friendRecommendationData.recommendation_type = v.FriendRecommendationData_RecommendationType.fromNumber(self.recommendationType)
				or self.recommendationType
		else
			friendRecommendationData.recommendation_type = v.FriendRecommendationData_RecommendationType.fromName(self.recommendationType)
				or self.recommendationType
		end
	end

	if self.context_type ~= nil then
		friendRecommendationData.context_type = self.context_type
	end

	if self.contextType ~= nil then
		friendRecommendationData.context_type = self.contextType
	end

	if self.mutual_friends_count ~= nil then
		friendRecommendationData.mutual_friends_count = self.mutual_friends_count
	end

	if self.mutualFriendsCount ~= nil then
		friendRecommendationData.mutual_friends_count = self.mutualFriendsCount
	end

	if self.contact_name ~= nil then
		friendRecommendationData.contact_name = self.contact_name
	end

	if self.contactName ~= nil then
		friendRecommendationData.contact_name = self.contactName
	end

	if self.avatar_thumbnail_url ~= nil then
		friendRecommendationData.avatar_thumbnail_url = self.avatar_thumbnail_url
	end

	if self.avatarThumbnailUrl ~= nil then
		friendRecommendationData.avatar_thumbnail_url = self.avatarThumbnailUrl
	end

	if self.headshot_thumbnail_url ~= nil then
		friendRecommendationData.headshot_thumbnail_url = self.headshot_thumbnail_url
	end

	if self.headshotThumbnailUrl ~= nil then
		friendRecommendationData.headshot_thumbnail_url = self.headshotThumbnailUrl
	end

	return friendRecommendationData
end

FriendRecommendationData.descriptor = {
	name = "FriendRecommendationData",
	fullName = "roblox.apppageplatform.shared.v1beta1.FriendRecommendationData",
}

v.FriendRecommendationData = FriendRecommendationData

typeRegistry.default:register(v.FriendRecommendationData)

v.FriendRecommendationData_RecommendationType = {
	fromNumber = function(value: number): string?
		if value == 0 then
			return "RECOMMENDATION_TYPE_INVALID"
		elseif value == 1 then
			return "RECOMMENDATION_TYPE_USER"
		elseif value == 2 then
			return "RECOMMENDATION_TYPE_CONTACT"
		end
		return nil
	end,

	toNumber = function(recommendation_type)
		if recommendation_type == "RECOMMENDATION_TYPE_INVALID" then
			return 0
		elseif recommendation_type == "RECOMMENDATION_TYPE_USER" then
			return 1
		elseif recommendation_type == "RECOMMENDATION_TYPE_CONTACT" then
			return 2
		end
		return recommendation_type
	end,

	fromName = function(kind: string): string?
		if kind == "RECOMMENDATION_TYPE_INVALID" then
			return "RECOMMENDATION_TYPE_INVALID"
		elseif kind == "RECOMMENDATION_TYPE_USER" then
			return "RECOMMENDATION_TYPE_USER"
		elseif kind == "RECOMMENDATION_TYPE_CONTACT" then
			return "RECOMMENDATION_TYPE_CONTACT"
		end
		return nil
	end,
}

return {
	FriendRecommendationData = v.FriendRecommendationData,
	FriendRecommendationData_RecommendationType = v.FriendRecommendationData_RecommendationType,
}