local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local BuyRobuxPendingTransferData = {}
BuyRobuxPendingTransferData.__index = BuyRobuxPendingTransferData

function BuyRobuxPendingTransferData.new(data)
	return setmetatable({
		transfer_request_id = (data == nil or data.transfer_request_id == nil) and "" or data.transfer_request_id,
		net_transfer_robux_amount =
			if data == nil or data.net_transfer_robux_amount == nil then 0 else data.net_transfer_robux_amount,
		created_timestamp_ms = if data == nil or data.created_timestamp_ms == nil then 0 else data.created_timestamp_ms,
		sender = if data == nil or data.sender == nil then nil else data.sender,
	}, BuyRobuxPendingTransferData)
end

function BuyRobuxPendingTransferData:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.transfer_request_id ~= nil and self.transfer_request_id ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.transfer_request_id)
	end

	if self.net_transfer_robux_amount ~= nil and self.net_transfer_robux_amount ~= 0 then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.net_transfer_robux_amount)
	end

	if self.created_timestamp_ms ~= nil and self.created_timestamp_ms ~= 0 then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.created_timestamp_ms)
	end

	if self.sender ~= nil then
		local buf = self.sender:encode()
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function BuyRobuxPendingTransferData.decode(buf: buffer)
	local buyRobuxPendingTransferData = BuyRobuxPendingTransferData.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 2 then
				local net_transfer_robux_amount
				net_transfer_robux_amount, v2 = proto.readVarIntI64(buf, v2)
				buyRobuxPendingTransferData.net_transfer_robux_amount = net_transfer_robux_amount
			elseif tag == 3 then
				local created_timestamp_ms
				created_timestamp_ms, v2 = proto.readVarIntI64(buf, v2)
				buyRobuxPendingTransferData.created_timestamp_ms = created_timestamp_ms
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxPendingTransferData.transfer_request_id = buffer.tostring(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxPendingTransferData.sender = v.BuyRobuxTransferSenderData.decode(buf2)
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

	return buyRobuxPendingTransferData
end

function BuyRobuxPendingTransferData:jsonEncode()
	local v2 = {}

	if self.transfer_request_id ~= nil and self.transfer_request_id ~= "" then
		v2.transferRequestId = self.transfer_request_id
	end

	if self.net_transfer_robux_amount ~= nil and self.net_transfer_robux_amount ~= 0 then
		v2.netTransferRobuxAmount = self.net_transfer_robux_amount
	end

	if self.created_timestamp_ms ~= nil and self.created_timestamp_ms ~= 0 then
		v2.createdTimestampMs = self.created_timestamp_ms
	end

	if self.sender ~= nil then
		v2.sender = self.sender:jsonEncode()
	end

	return v2
end

function BuyRobuxPendingTransferData:jsonDecode()
	local buyRobuxPendingTransferData = BuyRobuxPendingTransferData.new()

	if self.transfer_request_id ~= nil then
		buyRobuxPendingTransferData.transfer_request_id = self.transfer_request_id
	end

	if self.transferRequestId ~= nil then
		buyRobuxPendingTransferData.transfer_request_id = self.transferRequestId
	end

	if self.net_transfer_robux_amount ~= nil then
		buyRobuxPendingTransferData.net_transfer_robux_amount = self.net_transfer_robux_amount
	end

	if self.netTransferRobuxAmount ~= nil then
		buyRobuxPendingTransferData.net_transfer_robux_amount = self.netTransferRobuxAmount
	end

	if self.created_timestamp_ms ~= nil then
		buyRobuxPendingTransferData.created_timestamp_ms = self.created_timestamp_ms
	end

	if self.createdTimestampMs ~= nil then
		buyRobuxPendingTransferData.created_timestamp_ms = self.createdTimestampMs
	end

	if self.sender ~= nil then
		buyRobuxPendingTransferData.sender = v.BuyRobuxTransferSenderData.jsonDecode(self.sender)
	end

	return buyRobuxPendingTransferData
end

BuyRobuxPendingTransferData.descriptor = {
	name = "BuyRobuxPendingTransferData",
	fullName = "roblox.apppageplatform.shared.v1beta1.BuyRobuxPendingTransferData",
}

v.BuyRobuxPendingTransferData = BuyRobuxPendingTransferData

typeRegistry.default:register(v.BuyRobuxPendingTransferData)

local BuyRobuxTransferSenderData = {}
BuyRobuxTransferSenderData.__index = BuyRobuxTransferSenderData

function BuyRobuxTransferSenderData.new(data)
	return setmetatable({
		user_id = (data == nil or data.user_id == nil) and "" or data.user_id,
		display_name = (data == nil or data.display_name == nil) and "" or data.display_name,
		thumbnail_url = (data == nil or data.thumbnail_url == nil) and "" or data.thumbnail_url,
	}, BuyRobuxTransferSenderData)
end

function BuyRobuxTransferSenderData:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.user_id ~= nil and self.user_id ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.user_id)
	end

	if self.display_name ~= nil and self.display_name ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.display_name)
	end

	if self.thumbnail_url ~= nil and self.thumbnail_url ~= "" then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.thumbnail_url)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function BuyRobuxTransferSenderData.decode(buf: buffer)
	local buyRobuxTransferSenderData = BuyRobuxTransferSenderData.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxTransferSenderData.user_id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxTransferSenderData.display_name = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxTransferSenderData.thumbnail_url = buffer.tostring(buf2)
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

	return buyRobuxTransferSenderData
end

function BuyRobuxTransferSenderData:jsonEncode()
	local v2 = {}

	if self.user_id ~= nil and self.user_id ~= "" then
		v2.userId = self.user_id
	end

	if self.display_name ~= nil and self.display_name ~= "" then
		v2.displayName = self.display_name
	end

	if self.thumbnail_url ~= nil and self.thumbnail_url ~= "" then
		v2.thumbnailUrl = self.thumbnail_url
	end

	return v2
end

function BuyRobuxTransferSenderData:jsonDecode()
	local buyRobuxTransferSenderData = BuyRobuxTransferSenderData.new()

	if self.user_id ~= nil then
		buyRobuxTransferSenderData.user_id = self.user_id
	end

	if self.userId ~= nil then
		buyRobuxTransferSenderData.user_id = self.userId
	end

	if self.display_name ~= nil then
		buyRobuxTransferSenderData.display_name = self.display_name
	end

	if self.displayName ~= nil then
		buyRobuxTransferSenderData.display_name = self.displayName
	end

	if self.thumbnail_url ~= nil then
		buyRobuxTransferSenderData.thumbnail_url = self.thumbnail_url
	end

	if self.thumbnailUrl ~= nil then
		buyRobuxTransferSenderData.thumbnail_url = self.thumbnailUrl
	end

	return buyRobuxTransferSenderData
end

BuyRobuxTransferSenderData.descriptor = {
	name = "BuyRobuxTransferSenderData",
	fullName = "roblox.apppageplatform.shared.v1beta1.BuyRobuxTransferSenderData",
}

v.BuyRobuxTransferSenderData = BuyRobuxTransferSenderData

typeRegistry.default:register(v.BuyRobuxTransferSenderData)

return {
	BuyRobuxPendingTransferData = v.BuyRobuxPendingTransferData,
	BuyRobuxTransferSenderData = v.BuyRobuxTransferSenderData,
}