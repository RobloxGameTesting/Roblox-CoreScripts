local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = {}

local UserLibrarySavedStateData = {}
UserLibrarySavedStateData.__index = UserLibrarySavedStateData

function UserLibrarySavedStateData.new(p)
	return setmetatable({
		is_saved = p ~= nil and p.is_saved ~= nil and p.is_saved,
		collection_ids = if p == nil or p.collection_ids == nil then {} else p.collection_ids,
	}, UserLibrarySavedStateData)
end

function UserLibrarySavedStateData:encode(): buffer
	local source = buffer.create(0)
	local v = 0

	if self.is_saved then
		source, v = proto.writeTag(source, v, 1, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, if self.is_saved then 1 else 0)
	end

	if self.collection_ids ~= nil and #self.collection_ids > 0 then
		for _, collection_id in self.collection_ids do
			source, v = proto.writeTag(source, v, 2, proto.wireTypes.lengthDelimited)
			source, v = proto.writeString(source, v, collection_id)
		end
	end

	local buf = buffer.create(v)
	buffer.copy(buf, 0, source, 0, v)
	return buf
end

function UserLibrarySavedStateData.decode(buf: buffer)
	local userLibrarySavedStateData = UserLibrarySavedStateData.new()
	local v = 0

	while v < buffer.len(buf) do
		local tag, v2
		tag, v2, v = proto.readTag(buf, v)

		if v2 == proto.wireTypes.varint then
			if tag == 1 then
				local varInt
				varInt, v = proto.readVarInt(buf, v)
				userLibrarySavedStateData.is_saved = varInt ~= 0
			else
				local _, v3 = proto.readVarInt(buf, v)
				v = v3
			end
		elseif v2 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				table.insert(userLibrarySavedStateData.collection_ids, buffer.tostring(buf2))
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

	return userLibrarySavedStateData
end

function UserLibrarySavedStateData:jsonEncode()
	local v = {}

	if self.is_saved then
		v.isSaved = self.is_saved
	end

	if self.collection_ids ~= nil and #self.collection_ids > 0 then
		local collectionIds = {}
		for _, collection_id in self.collection_ids do
			table.insert(collectionIds, collection_id)
		end
		v.collectionIds = collectionIds
	end

	return v
end

function UserLibrarySavedStateData:jsonDecode()
	local userLibrarySavedStateData = UserLibrarySavedStateData.new()

	if self.is_saved ~= nil then
		userLibrarySavedStateData.is_saved = self.is_saved
	end

	if self.isSaved ~= nil then
		userLibrarySavedStateData.is_saved = self.isSaved
	end

	if self.collection_ids ~= nil then
		local collection_ids = {}
		for _, collection_id in self.collection_ids do
			table.insert(collection_ids, collection_id)
		end

		userLibrarySavedStateData.collection_ids = collection_ids
	end

	if self.collectionIds ~= nil then
		local collection_ids = {}
		for _, collectionId in self.collectionIds do
			table.insert(collection_ids, collectionId)
		end

		userLibrarySavedStateData.collection_ids = collection_ids
	end

	return userLibrarySavedStateData
end

UserLibrarySavedStateData.descriptor = {
	name = "UserLibrarySavedStateData",
	fullName = "roblox.apppageplatform.shared.v1beta1.UserLibrarySavedStateData",
}

v.UserLibrarySavedStateData = UserLibrarySavedStateData

typeRegistry.default:register(v.UserLibrarySavedStateData)

return { UserLibrarySavedStateData = v.UserLibrarySavedStateData }