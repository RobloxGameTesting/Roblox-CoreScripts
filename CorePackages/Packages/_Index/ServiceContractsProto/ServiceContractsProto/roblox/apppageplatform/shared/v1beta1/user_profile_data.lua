local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = {}

local UserProfileData = {}
UserProfileData.__index = UserProfileData

function UserProfileData.new(data)
	return setmetatable({
		user_id = if data == nil or data.user_id == nil then nil else data.user_id,
		username = if data == nil or data.username == nil then nil else data.username,
		display_name = if data == nil or data.display_name == nil then nil else data.display_name,
		is_verified = if data == nil or data.is_verified == nil then nil else data.is_verified,
		previous_usernames = if data == nil or data.previous_usernames == nil then {} else data.previous_usernames,
	}, UserProfileData)
end

function UserProfileData:encode(): buffer
	local source = buffer.create(0)
	local v = 0

	if self.user_id ~= nil then
		source, v = proto.writeTag(source, v, 1, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.user_id)
	end

	if self.username ~= nil then
		source, v = proto.writeTag(source, v, 2, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.username)
	end

	if self.display_name ~= nil then
		source, v = proto.writeTag(source, v, 3, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.display_name)
	end

	if self.is_verified ~= nil then
		source, v = proto.writeTag(source, v, 4, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, if self.is_verified then 1 else 0)
	end

	if self.previous_usernames ~= nil and #self.previous_usernames > 0 then
		for _, previous_username in self.previous_usernames do
			source, v = proto.writeTag(source, v, 5, proto.wireTypes.lengthDelimited)
			source, v = proto.writeString(source, v, previous_username)
		end
	end

	local buf = buffer.create(v)
	buffer.copy(buf, 0, source, 0, v)
	return buf
end

function UserProfileData.decode(buf: buffer)
	local userProfileData = UserProfileData.new()
	local v = 0

	while v < buffer.len(buf) do
		local tag, v2
		tag, v2, v = proto.readTag(buf, v)

		if v2 == proto.wireTypes.varint then
			if tag == 1 then
				local user_id
				user_id, v = proto.readVarIntI64(buf, v)
				userProfileData.user_id = user_id
			elseif tag == 4 then
				local varInt
				varInt, v = proto.readVarInt(buf, v)
				userProfileData.is_verified = varInt ~= 0
			else
				local _, v3 = proto.readVarInt(buf, v)
				v = v3
			end
		elseif v2 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				userProfileData.username = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				userProfileData.display_name = buffer.tostring(buf2)
			elseif tag == 5 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				table.insert(userProfileData.previous_usernames, buffer.tostring(buf2))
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

	return userProfileData
end

function UserProfileData:jsonEncode()
	local v = {}

	if self.user_id ~= nil then
		v.userId = self.user_id
	end

	if self.username ~= nil then
		v.username = self.username
	end

	if self.display_name ~= nil then
		v.displayName = self.display_name
	end

	if self.is_verified ~= nil then
		v.isVerified = self.is_verified
	end

	if self.previous_usernames ~= nil and #self.previous_usernames > 0 then
		local previousUsernames = {}
		for _, previous_username in self.previous_usernames do
			table.insert(previousUsernames, previous_username)
		end
		v.previousUsernames = previousUsernames
	end

	return v
end

function UserProfileData:jsonDecode()
	local userProfileData = UserProfileData.new()

	if self.user_id ~= nil then
		userProfileData.user_id = self.user_id
	end

	if self.userId ~= nil then
		userProfileData.user_id = self.userId
	end

	if self.username ~= nil then
		userProfileData.username = self.username
	end

	if self.display_name ~= nil then
		userProfileData.display_name = self.display_name
	end

	if self.displayName ~= nil then
		userProfileData.display_name = self.displayName
	end

	if self.is_verified ~= nil then
		userProfileData.is_verified = self.is_verified
	end

	if self.isVerified ~= nil then
		userProfileData.is_verified = self.isVerified
	end

	if self.previous_usernames ~= nil then
		local previous_usernames = {}
		for _, previous_username in self.previous_usernames do
			table.insert(previous_usernames, previous_username)
		end

		userProfileData.previous_usernames = previous_usernames
	end

	if self.previousUsernames ~= nil then
		local previous_usernames = {}
		for _, previousUsername in self.previousUsernames do
			table.insert(previous_usernames, previousUsername)
		end

		userProfileData.previous_usernames = previous_usernames
	end

	return userProfileData
end

UserProfileData.descriptor = {
	name = "UserProfileData",
	fullName = "roblox.apppageplatform.shared.v1beta1.UserProfileData",
}

v.UserProfileData = UserProfileData

typeRegistry.default:register(v.UserProfileData)

return { UserProfileData = v.UserProfileData }