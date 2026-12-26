local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local BuyRobuxBonusItemData = {}
BuyRobuxBonusItemData.__index = BuyRobuxBonusItemData

function BuyRobuxBonusItemData.new(data)
	return setmetatable({
		bonus_id = (data == nil or data.bonus_id == nil) and "" or data.bonus_id,
		product_identifier = (data == nil or data.product_identifier == nil) and "" or data.product_identifier,
		details = if data == nil or data.details == nil then nil else data.details,
	}, BuyRobuxBonusItemData)
end

function BuyRobuxBonusItemData:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.bonus_id ~= nil and self.bonus_id ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.bonus_id)
	end

	if self.product_identifier ~= nil and self.product_identifier ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.product_identifier)
	end

	if self.details ~= nil then
		if self.details.type == "game_pass" then
			local buf = self.details.value:encode()
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.details.type == "collectible_item" then
			local buf = self.details.value:encode()
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function BuyRobuxBonusItemData.decode(buf: buffer)
	local buyRobuxBonusItemData = BuyRobuxBonusItemData.new()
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
				buyRobuxBonusItemData.bonus_id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxBonusItemData.product_identifier = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxBonusItemData.details = { type = "game_pass", value = v.BuyRobuxGamePassBonusData.decode(buf2) }
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxBonusItemData.details = {
					type = "collectible_item",
					value = v.BuyRobuxCollectibleItemBonusData.decode(buf2),
				}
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

	return buyRobuxBonusItemData
end

function BuyRobuxBonusItemData:jsonEncode()
	local v2 = {}

	if self.bonus_id ~= nil and self.bonus_id ~= "" then
		v2.bonusId = self.bonus_id
	end

	if self.product_identifier ~= nil and self.product_identifier ~= "" then
		v2.productIdentifier = self.product_identifier
	end

	if self.details ~= nil then
		if self.details.type == "game_pass" then
			v2.gamePass = self.details.value:jsonEncode()
		elseif self.details.type == "collectible_item" then
			v2.collectibleItem = self.details.value:jsonEncode()
		end
	end

	return v2
end

function BuyRobuxBonusItemData:jsonDecode()
	local buyRobuxBonusItemData = BuyRobuxBonusItemData.new()

	if self.bonus_id ~= nil then
		buyRobuxBonusItemData.bonus_id = self.bonus_id
	end

	if self.bonusId ~= nil then
		buyRobuxBonusItemData.bonus_id = self.bonusId
	end

	if self.product_identifier ~= nil then
		buyRobuxBonusItemData.product_identifier = self.product_identifier
	end

	if self.productIdentifier ~= nil then
		buyRobuxBonusItemData.product_identifier = self.productIdentifier
	end

	if self.game_pass ~= nil then
		buyRobuxBonusItemData.details = {
			type = "game_pass",
			value = v.BuyRobuxGamePassBonusData.jsonDecode(self.game_pass),
		}
	end

	if self.gamePass ~= nil then
		buyRobuxBonusItemData.details = {
			type = "game_pass",
			value = v.BuyRobuxGamePassBonusData.jsonDecode(self.gamePass),
		}
	end

	if self.collectible_item ~= nil then
		buyRobuxBonusItemData.details = {
			type = "collectible_item",
			value = v.BuyRobuxCollectibleItemBonusData.jsonDecode(self.collectible_item),
		}
	end

	if self.collectibleItem ~= nil then
		buyRobuxBonusItemData.details = {
			type = "collectible_item",
			value = v.BuyRobuxCollectibleItemBonusData.jsonDecode(self.collectibleItem),
		}
	end

	return buyRobuxBonusItemData
end

BuyRobuxBonusItemData.descriptor = {
	name = "BuyRobuxBonusItemData",
	fullName = "roblox.apppageplatform.shared.v1beta1.BuyRobuxBonusItemData",
}

v.BuyRobuxBonusItemData = BuyRobuxBonusItemData

typeRegistry.default:register(v.BuyRobuxBonusItemData)

local BuyRobuxGamePassBonusData = {}
BuyRobuxGamePassBonusData.__index = BuyRobuxGamePassBonusData

function BuyRobuxGamePassBonusData.new(data)
	return setmetatable({
		root_place_id = (data == nil or data.root_place_id == nil) and "" or data.root_place_id,
		game_pass_display_name = (data == nil or data.game_pass_display_name == nil) and ""
			or data.game_pass_display_name,
		experience_display_name = (data == nil or data.experience_display_name == nil) and ""
			or data.experience_display_name,
	}, BuyRobuxGamePassBonusData)
end

function BuyRobuxGamePassBonusData:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.root_place_id ~= nil and self.root_place_id ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.root_place_id)
	end

	if self.game_pass_display_name ~= nil and self.game_pass_display_name ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.game_pass_display_name)
	end

	if self.experience_display_name ~= nil and self.experience_display_name ~= "" then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.experience_display_name)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function BuyRobuxGamePassBonusData.decode(buf: buffer)
	local buyRobuxGamePassBonusData = BuyRobuxGamePassBonusData.new()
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
				buyRobuxGamePassBonusData.root_place_id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxGamePassBonusData.game_pass_display_name = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxGamePassBonusData.experience_display_name = buffer.tostring(buf2)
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

	return buyRobuxGamePassBonusData
end

function BuyRobuxGamePassBonusData:jsonEncode()
	local v2 = {}

	if self.root_place_id ~= nil and self.root_place_id ~= "" then
		v2.rootPlaceId = self.root_place_id
	end

	if self.game_pass_display_name ~= nil and self.game_pass_display_name ~= "" then
		v2.gamePassDisplayName = self.game_pass_display_name
	end

	if self.experience_display_name ~= nil and self.experience_display_name ~= "" then
		v2.experienceDisplayName = self.experience_display_name
	end

	return v2
end

function BuyRobuxGamePassBonusData:jsonDecode()
	local buyRobuxGamePassBonusData = BuyRobuxGamePassBonusData.new()

	if self.root_place_id ~= nil then
		buyRobuxGamePassBonusData.root_place_id = self.root_place_id
	end

	if self.rootPlaceId ~= nil then
		buyRobuxGamePassBonusData.root_place_id = self.rootPlaceId
	end

	if self.game_pass_display_name ~= nil then
		buyRobuxGamePassBonusData.game_pass_display_name = self.game_pass_display_name
	end

	if self.gamePassDisplayName ~= nil then
		buyRobuxGamePassBonusData.game_pass_display_name = self.gamePassDisplayName
	end

	if self.experience_display_name ~= nil then
		buyRobuxGamePassBonusData.experience_display_name = self.experience_display_name
	end

	if self.experienceDisplayName ~= nil then
		buyRobuxGamePassBonusData.experience_display_name = self.experienceDisplayName
	end

	return buyRobuxGamePassBonusData
end

BuyRobuxGamePassBonusData.descriptor = {
	name = "BuyRobuxGamePassBonusData",
	fullName = "roblox.apppageplatform.shared.v1beta1.BuyRobuxGamePassBonusData",
}

v.BuyRobuxGamePassBonusData = BuyRobuxGamePassBonusData

typeRegistry.default:register(v.BuyRobuxGamePassBonusData)

local BuyRobuxCollectibleItemBonusData = {}
BuyRobuxCollectibleItemBonusData.__index = BuyRobuxCollectibleItemBonusData

function BuyRobuxCollectibleItemBonusData.new(data)
	return setmetatable({
		display_name = (data == nil or data.display_name == nil) and "" or data.display_name,
		image_2d_url = (data == nil or data.image_2d_url == nil) and "" or data.image_2d_url,
		background_image_2d_url =
			if data == nil or data.background_image_2d_url == nil then nil else data.background_image_2d_url,
		creator_display_name =
			if data == nil or data.creator_display_name == nil then nil else data.creator_display_name,
		creator_is_verified = data ~= nil and data.creator_is_verified ~= nil and data.creator_is_verified,
	}, BuyRobuxCollectibleItemBonusData)
end

function BuyRobuxCollectibleItemBonusData:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.display_name ~= nil and self.display_name ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.display_name)
	end

	if self.image_2d_url ~= nil and self.image_2d_url ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.image_2d_url)
	end

	if self.background_image_2d_url ~= nil then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.background_image_2d_url)
	end

	if self.creator_display_name ~= nil then
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.creator_display_name)
	end

	if self.creator_is_verified then
		source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, if self.creator_is_verified then 1 else 0)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function BuyRobuxCollectibleItemBonusData.decode(buf: buffer)
	local buyRobuxCollectibleItemBonusData = BuyRobuxCollectibleItemBonusData.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 5 then
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)
				buyRobuxCollectibleItemBonusData.creator_is_verified = varInt ~= 0
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxCollectibleItemBonusData.display_name = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxCollectibleItemBonusData.image_2d_url = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxCollectibleItemBonusData.background_image_2d_url = buffer.tostring(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxCollectibleItemBonusData.creator_display_name = buffer.tostring(buf2)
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

	return buyRobuxCollectibleItemBonusData
end

function BuyRobuxCollectibleItemBonusData:jsonEncode()
	local v2 = {}

	if self.display_name ~= nil and self.display_name ~= "" then
		v2.displayName = self.display_name
	end

	if self.image_2d_url ~= nil and self.image_2d_url ~= "" then
		v2.image2dUrl = self.image_2d_url
	end

	if self.background_image_2d_url ~= nil then
		v2.backgroundImage2dUrl = self.background_image_2d_url
	end

	if self.creator_display_name ~= nil then
		v2.creatorDisplayName = self.creator_display_name
	end

	if self.creator_is_verified then
		v2.creatorIsVerified = self.creator_is_verified
	end

	return v2
end

function BuyRobuxCollectibleItemBonusData:jsonDecode()
	local buyRobuxCollectibleItemBonusData = BuyRobuxCollectibleItemBonusData.new()

	if self.display_name ~= nil then
		buyRobuxCollectibleItemBonusData.display_name = self.display_name
	end

	if self.displayName ~= nil then
		buyRobuxCollectibleItemBonusData.display_name = self.displayName
	end

	if self.image_2d_url ~= nil then
		buyRobuxCollectibleItemBonusData.image_2d_url = self.image_2d_url
	end

	if self.image2dUrl ~= nil then
		buyRobuxCollectibleItemBonusData.image_2d_url = self.image2dUrl
	end

	if self.background_image_2d_url ~= nil then
		buyRobuxCollectibleItemBonusData.background_image_2d_url = self.background_image_2d_url
	end

	if self.backgroundImage2dUrl ~= nil then
		buyRobuxCollectibleItemBonusData.background_image_2d_url = self.backgroundImage2dUrl
	end

	if self.creator_display_name ~= nil then
		buyRobuxCollectibleItemBonusData.creator_display_name = self.creator_display_name
	end

	if self.creatorDisplayName ~= nil then
		buyRobuxCollectibleItemBonusData.creator_display_name = self.creatorDisplayName
	end

	if self.creator_is_verified ~= nil then
		buyRobuxCollectibleItemBonusData.creator_is_verified = self.creator_is_verified
	end

	if self.creatorIsVerified ~= nil then
		buyRobuxCollectibleItemBonusData.creator_is_verified = self.creatorIsVerified
	end

	return buyRobuxCollectibleItemBonusData
end

BuyRobuxCollectibleItemBonusData.descriptor = {
	name = "BuyRobuxCollectibleItemBonusData",
	fullName = "roblox.apppageplatform.shared.v1beta1.BuyRobuxCollectibleItemBonusData",
}

v.BuyRobuxCollectibleItemBonusData = BuyRobuxCollectibleItemBonusData

typeRegistry.default:register(v.BuyRobuxCollectibleItemBonusData)

return {
	BuyRobuxBonusItemData = v.BuyRobuxBonusItemData,
	BuyRobuxGamePassBonusData = v.BuyRobuxGamePassBonusData,
	BuyRobuxCollectibleItemBonusData = v.BuyRobuxCollectibleItemBonusData,
}