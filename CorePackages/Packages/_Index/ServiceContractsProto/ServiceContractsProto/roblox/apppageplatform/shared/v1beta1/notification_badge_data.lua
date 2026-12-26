local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = {}

local NotificationBadgeData = {}
NotificationBadgeData.__index = NotificationBadgeData

function NotificationBadgeData.new(p)
	return setmetatable({
		count = if p == nil or p.count == nil then 0 else p.count,
		is_visible = p ~= nil and p.is_visible ~= nil and p.is_visible,
	}, NotificationBadgeData)
end

function NotificationBadgeData:encode(): buffer
	local source = buffer.create(0)
	local v = 0

	if self.count ~= nil and self.count ~= 0 then
		source, v = proto.writeTag(source, v, 1, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.count)
	end

	if self.is_visible then
		source, v = proto.writeTag(source, v, 2, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, if self.is_visible then 1 else 0)
	end

	local buf = buffer.create(v)
	buffer.copy(buf, 0, source, 0, v)
	return buf
end

function NotificationBadgeData.decode(buf: buffer)
	local notificationBadgeData = NotificationBadgeData.new()
	local v = 0

	while v < buffer.len(buf) do
		local tag, v2
		tag, v2, v = proto.readTag(buf, v)

		if v2 == proto.wireTypes.varint then
			if tag == 1 then
				local count
				count, v = proto.readVarIntI32(buf, v)
				notificationBadgeData.count = count
			elseif tag == 2 then
				local varInt
				varInt, v = proto.readVarInt(buf, v)
				notificationBadgeData.is_visible = varInt ~= 0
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

	return notificationBadgeData
end

function NotificationBadgeData:jsonEncode()
	local v = {}

	if self.count ~= nil and self.count ~= 0 then
		v.count = self.count
	end

	if self.is_visible then
		v.isVisible = self.is_visible
	end

	return v
end

function NotificationBadgeData:jsonDecode()
	local notificationBadgeData = NotificationBadgeData.new()

	if self.count ~= nil then
		notificationBadgeData.count = self.count
	end

	if self.is_visible ~= nil then
		notificationBadgeData.is_visible = self.is_visible
	end

	if self.isVisible ~= nil then
		notificationBadgeData.is_visible = self.isVisible
	end

	return notificationBadgeData
end

NotificationBadgeData.descriptor = {
	name = "NotificationBadgeData",
	fullName = "roblox.apppageplatform.shared.v1beta1.NotificationBadgeData",
}

v.NotificationBadgeData = NotificationBadgeData

typeRegistry.default:register(v.NotificationBadgeData)

return { NotificationBadgeData = v.NotificationBadgeData }