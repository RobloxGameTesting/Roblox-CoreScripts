local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local BuyRobuxOneTimeProductData = {}
BuyRobuxOneTimeProductData.__index = BuyRobuxOneTimeProductData

function BuyRobuxOneTimeProductData.new(data)
	return setmetatable({
		product_id = (data == nil or data.product_id == nil) and "" or data.product_id,
		provider_product_id = (data == nil or data.provider_product_id == nil) and "" or data.provider_product_id,
		robux_amount = if data == nil or data.robux_amount == nil then 0 else data.robux_amount,
		non_promotional_platform_robux_amount = if data == nil or data.non_promotional_platform_robux_amount == nil
			then nil
			else data.non_promotional_platform_robux_amount,
		display_price = (data == nil or data.display_price == nil) and "" or data.display_price,
		display_name = (data == nil or data.display_name == nil) and "" or data.display_name,
		inline_badge = if data == nil or data.inline_badge == nil then nil else data.inline_badge,
		is_call_to_action = data ~= nil and data.is_call_to_action ~= nil and data.is_call_to_action,
		bonus_robux = if data == nil or data.bonus_robux == nil then nil else data.bonus_robux,
	}, BuyRobuxOneTimeProductData)
end

function BuyRobuxOneTimeProductData:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.product_id ~= nil and self.product_id ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.product_id)
	end

	if self.provider_product_id ~= nil and self.provider_product_id ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.provider_product_id)
	end

	if self.robux_amount ~= nil and self.robux_amount ~= 0 then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.robux_amount)
	end

	if self.non_promotional_platform_robux_amount ~= nil then
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.non_promotional_platform_robux_amount)
	end

	if self.display_price ~= nil and self.display_price ~= "" then
		source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.display_price)
	end

	if self.display_name ~= nil and self.display_name ~= "" then
		source, v2 = proto.writeTag(source, v2, 6, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.display_name)
	end

	if self.inline_badge ~= nil then
		local buf = self.inline_badge:encode()
		source, v2 = proto.writeTag(source, v2, 7, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.is_call_to_action then
		source, v2 = proto.writeTag(source, v2, 8, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, if self.is_call_to_action then 1 else 0)
	end

	if self.bonus_robux ~= nil then
		local buf = self.bonus_robux:encode()
		source, v2 = proto.writeTag(source, v2, 9, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function BuyRobuxOneTimeProductData.decode(buf: buffer)
	local buyRobuxOneTimeProductData = BuyRobuxOneTimeProductData.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 3 then
				local robux_amount
				robux_amount, v2 = proto.readVarIntI64(buf, v2)
				buyRobuxOneTimeProductData.robux_amount = robux_amount
			elseif tag == 4 then
				local non_promotional_platform_robux_amount
				non_promotional_platform_robux_amount, v2 = proto.readVarIntI64(buf, v2)
				buyRobuxOneTimeProductData.non_promotional_platform_robux_amount = non_promotional_platform_robux_amount
			elseif tag == 8 then
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)
				buyRobuxOneTimeProductData.is_call_to_action = varInt ~= 0
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxOneTimeProductData.product_id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxOneTimeProductData.provider_product_id = buffer.tostring(buf2)
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxOneTimeProductData.display_price = buffer.tostring(buf2)
			elseif tag == 6 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxOneTimeProductData.display_name = buffer.tostring(buf2)
			elseif tag == 7 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxOneTimeProductData.inline_badge = v.BuyRobuxInlineBadgeData.decode(buf2)
			elseif tag == 9 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxOneTimeProductData.bonus_robux = v.BuyRobuxBonusRobuxData.decode(buf2)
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

	return buyRobuxOneTimeProductData
end

function BuyRobuxOneTimeProductData:jsonEncode()
	local v2 = {}

	if self.product_id ~= nil and self.product_id ~= "" then
		v2.productId = self.product_id
	end

	if self.provider_product_id ~= nil and self.provider_product_id ~= "" then
		v2.providerProductId = self.provider_product_id
	end

	if self.robux_amount ~= nil and self.robux_amount ~= 0 then
		v2.robuxAmount = self.robux_amount
	end

	if self.non_promotional_platform_robux_amount ~= nil then
		v2.nonPromotionalPlatformRobuxAmount = self.non_promotional_platform_robux_amount
	end

	if self.display_price ~= nil and self.display_price ~= "" then
		v2.displayPrice = self.display_price
	end

	if self.display_name ~= nil and self.display_name ~= "" then
		v2.displayName = self.display_name
	end

	if self.inline_badge ~= nil then
		v2.inlineBadge = self.inline_badge:jsonEncode()
	end

	if self.is_call_to_action then
		v2.isCallToAction = self.is_call_to_action
	end

	if self.bonus_robux ~= nil then
		v2.bonusRobux = self.bonus_robux:jsonEncode()
	end

	return v2
end

function BuyRobuxOneTimeProductData:jsonDecode()
	local buyRobuxOneTimeProductData = BuyRobuxOneTimeProductData.new()

	if self.product_id ~= nil then
		buyRobuxOneTimeProductData.product_id = self.product_id
	end

	if self.productId ~= nil then
		buyRobuxOneTimeProductData.product_id = self.productId
	end

	if self.provider_product_id ~= nil then
		buyRobuxOneTimeProductData.provider_product_id = self.provider_product_id
	end

	if self.providerProductId ~= nil then
		buyRobuxOneTimeProductData.provider_product_id = self.providerProductId
	end

	if self.robux_amount ~= nil then
		buyRobuxOneTimeProductData.robux_amount = self.robux_amount
	end

	if self.robuxAmount ~= nil then
		buyRobuxOneTimeProductData.robux_amount = self.robuxAmount
	end

	if self.non_promotional_platform_robux_amount ~= nil then
		buyRobuxOneTimeProductData.non_promotional_platform_robux_amount = self.non_promotional_platform_robux_amount
	end

	if self.nonPromotionalPlatformRobuxAmount ~= nil then
		buyRobuxOneTimeProductData.non_promotional_platform_robux_amount = self.nonPromotionalPlatformRobuxAmount
	end

	if self.display_price ~= nil then
		buyRobuxOneTimeProductData.display_price = self.display_price
	end

	if self.displayPrice ~= nil then
		buyRobuxOneTimeProductData.display_price = self.displayPrice
	end

	if self.display_name ~= nil then
		buyRobuxOneTimeProductData.display_name = self.display_name
	end

	if self.displayName ~= nil then
		buyRobuxOneTimeProductData.display_name = self.displayName
	end

	if self.inline_badge ~= nil then
		buyRobuxOneTimeProductData.inline_badge = v.BuyRobuxInlineBadgeData.jsonDecode(self.inline_badge)
	end

	if self.inlineBadge ~= nil then
		buyRobuxOneTimeProductData.inline_badge = v.BuyRobuxInlineBadgeData.jsonDecode(self.inlineBadge)
	end

	if self.is_call_to_action ~= nil then
		buyRobuxOneTimeProductData.is_call_to_action = self.is_call_to_action
	end

	if self.isCallToAction ~= nil then
		buyRobuxOneTimeProductData.is_call_to_action = self.isCallToAction
	end

	if self.bonus_robux ~= nil then
		buyRobuxOneTimeProductData.bonus_robux = v.BuyRobuxBonusRobuxData.jsonDecode(self.bonus_robux)
	end

	if self.bonusRobux ~= nil then
		buyRobuxOneTimeProductData.bonus_robux = v.BuyRobuxBonusRobuxData.jsonDecode(self.bonusRobux)
	end

	return buyRobuxOneTimeProductData
end

BuyRobuxOneTimeProductData.descriptor = {
	name = "BuyRobuxOneTimeProductData",
	fullName = "roblox.apppageplatform.shared.v1beta1.BuyRobuxOneTimeProductData",
}

v.BuyRobuxOneTimeProductData = BuyRobuxOneTimeProductData

typeRegistry.default:register(v.BuyRobuxOneTimeProductData)

local BuyRobuxIconData = {}
BuyRobuxIconData.__index = BuyRobuxIconData

function BuyRobuxIconData.new(p)
	return setmetatable({
		name = (p == nil or p.name == nil) and "" or p.name,
		variant = (p == nil or p.variant == nil) and "" or p.variant,
	}, BuyRobuxIconData)
end

function BuyRobuxIconData:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.name ~= nil and self.name ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.name)
	end

	if self.variant ~= nil and self.variant ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.variant)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function BuyRobuxIconData.decode(buf: buffer)
	local buyRobuxIconData = BuyRobuxIconData.new()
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
				buyRobuxIconData.name = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxIconData.variant = buffer.tostring(buf2)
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

	return buyRobuxIconData
end

function BuyRobuxIconData:jsonEncode()
	local v2 = {}

	if self.name ~= nil and self.name ~= "" then
		v2.name = self.name
	end

	if self.variant ~= nil and self.variant ~= "" then
		v2.variant = self.variant
	end

	return v2
end

function BuyRobuxIconData:jsonDecode()
	local buyRobuxIconData = BuyRobuxIconData.new()

	if self.name ~= nil then
		buyRobuxIconData.name = self.name
	end

	if self.variant ~= nil then
		buyRobuxIconData.variant = self.variant
	end

	return buyRobuxIconData
end

BuyRobuxIconData.descriptor = {
	name = "BuyRobuxIconData",
	fullName = "roblox.apppageplatform.shared.v1beta1.BuyRobuxIconData",
}

v.BuyRobuxIconData = BuyRobuxIconData

typeRegistry.default:register(v.BuyRobuxIconData)

local BuyRobuxInlineBadgeData = {}
BuyRobuxInlineBadgeData.__index = BuyRobuxInlineBadgeData

function BuyRobuxInlineBadgeData.new(p)
	return setmetatable({
		icon = if p == nil or p.icon == nil then nil else p.icon,
		text = (p == nil or p.text == nil) and "" or p.text,
	}, BuyRobuxInlineBadgeData)
end

function BuyRobuxInlineBadgeData:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.icon ~= nil then
		local buf = self.icon:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.text ~= nil and self.text ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.text)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function BuyRobuxInlineBadgeData.decode(buf: buffer)
	local buyRobuxInlineBadgeData = BuyRobuxInlineBadgeData.new()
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
				buyRobuxInlineBadgeData.icon = v.BuyRobuxIconData.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxInlineBadgeData.text = buffer.tostring(buf2)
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

	return buyRobuxInlineBadgeData
end

function BuyRobuxInlineBadgeData:jsonEncode()
	local v2 = {}

	if self.icon ~= nil then
		v2.icon = self.icon:jsonEncode()
	end

	if self.text ~= nil and self.text ~= "" then
		v2.text = self.text
	end

	return v2
end

function BuyRobuxInlineBadgeData:jsonDecode()
	local buyRobuxInlineBadgeData = BuyRobuxInlineBadgeData.new()

	if self.icon ~= nil then
		buyRobuxInlineBadgeData.icon = v.BuyRobuxIconData.jsonDecode(self.icon)
	end

	if self.text ~= nil then
		buyRobuxInlineBadgeData.text = self.text
	end

	return buyRobuxInlineBadgeData
end

BuyRobuxInlineBadgeData.descriptor = {
	name = "BuyRobuxInlineBadgeData",
	fullName = "roblox.apppageplatform.shared.v1beta1.BuyRobuxInlineBadgeData",
}

v.BuyRobuxInlineBadgeData = BuyRobuxInlineBadgeData

typeRegistry.default:register(v.BuyRobuxInlineBadgeData)

local BuyRobuxBonusRobuxData = {}
BuyRobuxBonusRobuxData.__index = BuyRobuxBonusRobuxData

function BuyRobuxBonusRobuxData.new(data)
	return setmetatable({
		amount = if data == nil or data.amount == nil then 0 else data.amount,
		icon = if data == nil or data.icon == nil then nil else data.icon,
		text = (data == nil or data.text == nil) and "" or data.text,
	}, BuyRobuxBonusRobuxData)
end

function BuyRobuxBonusRobuxData:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.amount ~= nil and self.amount ~= 0 then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.amount)
	end

	if self.icon ~= nil then
		local buf = self.icon:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.text ~= nil and self.text ~= "" then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.text)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function BuyRobuxBonusRobuxData.decode(buf: buffer)
	local buyRobuxBonusRobuxData = BuyRobuxBonusRobuxData.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local amount
				amount, v2 = proto.readVarIntI64(buf, v2)
				buyRobuxBonusRobuxData.amount = amount
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxBonusRobuxData.icon = v.BuyRobuxIconData.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxBonusRobuxData.text = buffer.tostring(buf2)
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

	return buyRobuxBonusRobuxData
end

function BuyRobuxBonusRobuxData:jsonEncode()
	local v2 = {}

	if self.amount ~= nil and self.amount ~= 0 then
		v2.amount = self.amount
	end

	if self.icon ~= nil then
		v2.icon = self.icon:jsonEncode()
	end

	if self.text ~= nil and self.text ~= "" then
		v2.text = self.text
	end

	return v2
end

function BuyRobuxBonusRobuxData:jsonDecode()
	local buyRobuxBonusRobuxData = BuyRobuxBonusRobuxData.new()

	if self.amount ~= nil then
		buyRobuxBonusRobuxData.amount = self.amount
	end

	if self.icon ~= nil then
		buyRobuxBonusRobuxData.icon = v.BuyRobuxIconData.jsonDecode(self.icon)
	end

	if self.text ~= nil then
		buyRobuxBonusRobuxData.text = self.text
	end

	return buyRobuxBonusRobuxData
end

BuyRobuxBonusRobuxData.descriptor = {
	name = "BuyRobuxBonusRobuxData",
	fullName = "roblox.apppageplatform.shared.v1beta1.BuyRobuxBonusRobuxData",
}

v.BuyRobuxBonusRobuxData = BuyRobuxBonusRobuxData

typeRegistry.default:register(v.BuyRobuxBonusRobuxData)

local BuyRobuxSubscriptionProductData = {}
BuyRobuxSubscriptionProductData.__index = BuyRobuxSubscriptionProductData

function BuyRobuxSubscriptionProductData.new(data)
	return setmetatable({
		product_id = (data == nil or data.product_id == nil) and "" or data.product_id,
		is_free_trial = data ~= nil and data.is_free_trial ~= nil and data.is_free_trial,
		display_price = (data == nil or data.display_price == nil) and "" or data.display_price,
		benefits = if data == nil or data.benefits == nil then {} else data.benefits,
		robux_amount = if data == nil or data.robux_amount == nil then 0 else data.robux_amount,
		strikethrough_display_price =
			if data == nil or data.strikethrough_display_price == nil then nil else data.strikethrough_display_price,
		is_redirect = data ~= nil and data.is_redirect ~= nil and data.is_redirect,
		button_text = (data == nil or data.button_text == nil) and "" or data.button_text,
		title = (data == nil or data.title == nil) and "" or data.title,
		billing_period_selection =
			if data == nil or data.billing_period_selection == nil then nil else data.billing_period_selection,
	}, BuyRobuxSubscriptionProductData)
end

function BuyRobuxSubscriptionProductData:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.product_id ~= nil and self.product_id ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.product_id)
	end

	if self.is_free_trial then
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, if self.is_free_trial then 1 else 0)
	end

	if self.display_price ~= nil and self.display_price ~= "" then
		source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.display_price)
	end

	if self.benefits ~= nil and #self.benefits > 0 then
		for _, benefit in self.benefits do
			local buf = benefit:encode()
			source, v2 = proto.writeTag(source, v2, 6, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	if self.robux_amount ~= nil and self.robux_amount ~= 0 then
		source, v2 = proto.writeTag(source, v2, 7, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.robux_amount)
	end

	if self.strikethrough_display_price ~= nil then
		source, v2 = proto.writeTag(source, v2, 8, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.strikethrough_display_price)
	end

	if self.is_redirect then
		source, v2 = proto.writeTag(source, v2, 9, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, if self.is_redirect then 1 else 0)
	end

	if self.button_text ~= nil and self.button_text ~= "" then
		source, v2 = proto.writeTag(source, v2, 11, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.button_text)
	end

	if self.title ~= nil and self.title ~= "" then
		source, v2 = proto.writeTag(source, v2, 12, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.title)
	end

	if self.billing_period_selection ~= nil then
		local buf = self.billing_period_selection:encode()
		source, v2 = proto.writeTag(source, v2, 13, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function BuyRobuxSubscriptionProductData.decode(buf: buffer)
	local buyRobuxSubscriptionProductData = BuyRobuxSubscriptionProductData.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 4 then
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)
				buyRobuxSubscriptionProductData.is_free_trial = varInt ~= 0
			elseif tag == 7 then
				local robux_amount
				robux_amount, v2 = proto.readVarIntI64(buf, v2)
				buyRobuxSubscriptionProductData.robux_amount = robux_amount
			elseif tag == 9 then
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)
				buyRobuxSubscriptionProductData.is_redirect = varInt ~= 0
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxSubscriptionProductData.product_id = buffer.tostring(buf2)
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxSubscriptionProductData.display_price = buffer.tostring(buf2)
			elseif tag == 6 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				table.insert(buyRobuxSubscriptionProductData.benefits, v.BuyRobuxSubscriptionBenefitData.decode(buf2))
			elseif tag == 8 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxSubscriptionProductData.strikethrough_display_price = buffer.tostring(buf2)
			elseif tag == 11 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxSubscriptionProductData.button_text = buffer.tostring(buf2)
			elseif tag == 12 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxSubscriptionProductData.title = buffer.tostring(buf2)
			elseif tag == 13 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxSubscriptionProductData.billing_period_selection = v.BuyRobuxSubscriptionBillingPeriodSelectionData.decode(buf2)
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

	return buyRobuxSubscriptionProductData
end

function BuyRobuxSubscriptionProductData:jsonEncode()
	local v2 = {}

	if self.product_id ~= nil and self.product_id ~= "" then
		v2.productId = self.product_id
	end

	if self.is_free_trial then
		v2.isFreeTrial = self.is_free_trial
	end

	if self.display_price ~= nil and self.display_price ~= "" then
		v2.displayPrice = self.display_price
	end

	if self.benefits ~= nil and #self.benefits > 0 then
		local benefits = {}
		for _, benefit in self.benefits do
			table.insert(benefits, benefit:jsonEncode())
		end
		v2.benefits = benefits
	end

	if self.robux_amount ~= nil and self.robux_amount ~= 0 then
		v2.robuxAmount = self.robux_amount
	end

	if self.strikethrough_display_price ~= nil then
		v2.strikethroughDisplayPrice = self.strikethrough_display_price
	end

	if self.is_redirect then
		v2.isRedirect = self.is_redirect
	end

	if self.button_text ~= nil and self.button_text ~= "" then
		v2.buttonText = self.button_text
	end

	if self.title ~= nil and self.title ~= "" then
		v2.title = self.title
	end

	if self.billing_period_selection ~= nil then
		v2.billingPeriodSelection = self.billing_period_selection:jsonEncode()
	end

	return v2
end

function BuyRobuxSubscriptionProductData:jsonDecode()
	local buyRobuxSubscriptionProductData = BuyRobuxSubscriptionProductData.new()

	if self.product_id ~= nil then
		buyRobuxSubscriptionProductData.product_id = self.product_id
	end

	if self.productId ~= nil then
		buyRobuxSubscriptionProductData.product_id = self.productId
	end

	if self.is_free_trial ~= nil then
		buyRobuxSubscriptionProductData.is_free_trial = self.is_free_trial
	end

	if self.isFreeTrial ~= nil then
		buyRobuxSubscriptionProductData.is_free_trial = self.isFreeTrial
	end

	if self.display_price ~= nil then
		buyRobuxSubscriptionProductData.display_price = self.display_price
	end

	if self.displayPrice ~= nil then
		buyRobuxSubscriptionProductData.display_price = self.displayPrice
	end

	if self.benefits ~= nil then
		local benefits = {}
		for _, benefit in self.benefits do
			table.insert(benefits, v.BuyRobuxSubscriptionBenefitData.jsonDecode(benefit))
		end

		buyRobuxSubscriptionProductData.benefits = benefits
	end

	if self.robux_amount ~= nil then
		buyRobuxSubscriptionProductData.robux_amount = self.robux_amount
	end

	if self.robuxAmount ~= nil then
		buyRobuxSubscriptionProductData.robux_amount = self.robuxAmount
	end

	if self.strikethrough_display_price ~= nil then
		buyRobuxSubscriptionProductData.strikethrough_display_price = self.strikethrough_display_price
	end

	if self.strikethroughDisplayPrice ~= nil then
		buyRobuxSubscriptionProductData.strikethrough_display_price = self.strikethroughDisplayPrice
	end

	if self.is_redirect ~= nil then
		buyRobuxSubscriptionProductData.is_redirect = self.is_redirect
	end

	if self.isRedirect ~= nil then
		buyRobuxSubscriptionProductData.is_redirect = self.isRedirect
	end

	if self.button_text ~= nil then
		buyRobuxSubscriptionProductData.button_text = self.button_text
	end

	if self.buttonText ~= nil then
		buyRobuxSubscriptionProductData.button_text = self.buttonText
	end

	if self.title ~= nil then
		buyRobuxSubscriptionProductData.title = self.title
	end

	if self.billing_period_selection ~= nil then
		buyRobuxSubscriptionProductData.billing_period_selection = v.BuyRobuxSubscriptionBillingPeriodSelectionData.jsonDecode(self.billing_period_selection)
	end

	if self.billingPeriodSelection ~= nil then
		buyRobuxSubscriptionProductData.billing_period_selection = v.BuyRobuxSubscriptionBillingPeriodSelectionData.jsonDecode(self.billingPeriodSelection)
	end

	return buyRobuxSubscriptionProductData
end

BuyRobuxSubscriptionProductData.descriptor = {
	name = "BuyRobuxSubscriptionProductData",
	fullName = "roblox.apppageplatform.shared.v1beta1.BuyRobuxSubscriptionProductData",
}

v.BuyRobuxSubscriptionProductData = BuyRobuxSubscriptionProductData

typeRegistry.default:register(v.BuyRobuxSubscriptionProductData)

local BuyRobuxSubscriptionBillingPeriodSelectionData = {}
BuyRobuxSubscriptionBillingPeriodSelectionData.__index = BuyRobuxSubscriptionBillingPeriodSelectionData

function BuyRobuxSubscriptionBillingPeriodSelectionData.new(data)
	return setmetatable({
		title = (data == nil or data.title == nil) and "" or data.title,
		description = (data == nil or data.description == nil) and "" or data.description,
		best_value_text = (data == nil or data.best_value_text == nil) and "" or data.best_value_text,
		options = if data == nil or data.options == nil then {} else data.options,
		terms_url_path = (data == nil or data.terms_url_path == nil) and "" or data.terms_url_path,
	}, BuyRobuxSubscriptionBillingPeriodSelectionData)
end

function BuyRobuxSubscriptionBillingPeriodSelectionData:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.title ~= nil and self.title ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.title)
	end

	if self.description ~= nil and self.description ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.description)
	end

	if self.best_value_text ~= nil and self.best_value_text ~= "" then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.best_value_text)
	end

	if self.options ~= nil and #self.options > 0 then
		for _, option in self.options do
			local buf = option:encode()
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	if self.terms_url_path ~= nil and self.terms_url_path ~= "" then
		source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.terms_url_path)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function BuyRobuxSubscriptionBillingPeriodSelectionData.decode(buf: buffer)
	local buyRobuxSubscriptionBillingPeriodSelectionData = BuyRobuxSubscriptionBillingPeriodSelectionData.new()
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
				buyRobuxSubscriptionBillingPeriodSelectionData.title = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxSubscriptionBillingPeriodSelectionData.description = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxSubscriptionBillingPeriodSelectionData.best_value_text = buffer.tostring(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				table.insert(
					buyRobuxSubscriptionBillingPeriodSelectionData.options,
					v.BuyRobuxSubscriptionBillingPeriodOptionData.decode(buf2)
				)
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxSubscriptionBillingPeriodSelectionData.terms_url_path = buffer.tostring(buf2)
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

	return buyRobuxSubscriptionBillingPeriodSelectionData
end

function BuyRobuxSubscriptionBillingPeriodSelectionData:jsonEncode()
	local v2 = {}

	if self.title ~= nil and self.title ~= "" then
		v2.title = self.title
	end

	if self.description ~= nil and self.description ~= "" then
		v2.description = self.description
	end

	if self.best_value_text ~= nil and self.best_value_text ~= "" then
		v2.bestValueText = self.best_value_text
	end

	if self.options ~= nil and #self.options > 0 then
		local options = {}
		for _, option in self.options do
			table.insert(options, option:jsonEncode())
		end
		v2.options = options
	end

	if self.terms_url_path ~= nil and self.terms_url_path ~= "" then
		v2.termsUrlPath = self.terms_url_path
	end

	return v2
end

function BuyRobuxSubscriptionBillingPeriodSelectionData:jsonDecode()
	local buyRobuxSubscriptionBillingPeriodSelectionData = BuyRobuxSubscriptionBillingPeriodSelectionData.new()

	if self.title ~= nil then
		buyRobuxSubscriptionBillingPeriodSelectionData.title = self.title
	end

	if self.description ~= nil then
		buyRobuxSubscriptionBillingPeriodSelectionData.description = self.description
	end

	if self.best_value_text ~= nil then
		buyRobuxSubscriptionBillingPeriodSelectionData.best_value_text = self.best_value_text
	end

	if self.bestValueText ~= nil then
		buyRobuxSubscriptionBillingPeriodSelectionData.best_value_text = self.bestValueText
	end

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.BuyRobuxSubscriptionBillingPeriodOptionData.jsonDecode(option))
		end

		buyRobuxSubscriptionBillingPeriodSelectionData.options = options
	end

	if self.terms_url_path ~= nil then
		buyRobuxSubscriptionBillingPeriodSelectionData.terms_url_path = self.terms_url_path
	end

	if self.termsUrlPath ~= nil then
		buyRobuxSubscriptionBillingPeriodSelectionData.terms_url_path = self.termsUrlPath
	end

	return buyRobuxSubscriptionBillingPeriodSelectionData
end

BuyRobuxSubscriptionBillingPeriodSelectionData.descriptor = {
	name = "BuyRobuxSubscriptionBillingPeriodSelectionData",
	fullName = "roblox.apppageplatform.shared.v1beta1.BuyRobuxSubscriptionBillingPeriodSelectionData",
}

v.BuyRobuxSubscriptionBillingPeriodSelectionData = BuyRobuxSubscriptionBillingPeriodSelectionData

typeRegistry.default:register(v.BuyRobuxSubscriptionBillingPeriodSelectionData)

local BuyRobuxSubscriptionBillingPeriodOptionData = {}
BuyRobuxSubscriptionBillingPeriodOptionData.__index = BuyRobuxSubscriptionBillingPeriodOptionData

function BuyRobuxSubscriptionBillingPeriodOptionData.new(data)
	return setmetatable({
		product_id = (data == nil or data.product_id == nil) and "" or data.product_id,
		months = if data == nil or data.months == nil then 0 else data.months,
		title = (data == nil or data.title == nil) and "" or data.title,
		description = if data == nil or data.description == nil then nil else data.description,
		display_price = (data == nil or data.display_price == nil) and "" or data.display_price,
		strikethrough_display_price =
			if data == nil or data.strikethrough_display_price == nil then nil else data.strikethrough_display_price,
		is_best_value = data ~= nil and data.is_best_value ~= nil and data.is_best_value,
		is_free_trial = data ~= nil and data.is_free_trial ~= nil and data.is_free_trial,
		button_text = (data == nil or data.button_text == nil) and "" or data.button_text,
		legal_text = (data == nil or data.legal_text == nil) and "" or data.legal_text,
	}, BuyRobuxSubscriptionBillingPeriodOptionData)
end

function BuyRobuxSubscriptionBillingPeriodOptionData:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.product_id ~= nil and self.product_id ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.product_id)
	end

	if self.months ~= nil and self.months ~= 0 then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.months)
	end

	if self.title ~= nil and self.title ~= "" then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.title)
	end

	if self.description ~= nil then
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.description)
	end

	if self.display_price ~= nil and self.display_price ~= "" then
		source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.display_price)
	end

	if self.strikethrough_display_price ~= nil then
		source, v2 = proto.writeTag(source, v2, 6, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.strikethrough_display_price)
	end

	if self.is_best_value then
		source, v2 = proto.writeTag(source, v2, 7, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, if self.is_best_value then 1 else 0)
	end

	if self.is_free_trial then
		source, v2 = proto.writeTag(source, v2, 8, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, if self.is_free_trial then 1 else 0)
	end

	if self.button_text ~= nil and self.button_text ~= "" then
		source, v2 = proto.writeTag(source, v2, 9, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.button_text)
	end

	if self.legal_text ~= nil and self.legal_text ~= "" then
		source, v2 = proto.writeTag(source, v2, 10, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.legal_text)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function BuyRobuxSubscriptionBillingPeriodOptionData.decode(buf: buffer)
	local buyRobuxSubscriptionBillingPeriodOptionData = BuyRobuxSubscriptionBillingPeriodOptionData.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 2 then
				local months
				months, v2 = proto.readVarIntI32(buf, v2)
				buyRobuxSubscriptionBillingPeriodOptionData.months = months
			elseif tag == 7 then
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)
				buyRobuxSubscriptionBillingPeriodOptionData.is_best_value = varInt ~= 0
			elseif tag == 8 then
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)
				buyRobuxSubscriptionBillingPeriodOptionData.is_free_trial = varInt ~= 0
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxSubscriptionBillingPeriodOptionData.product_id = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxSubscriptionBillingPeriodOptionData.title = buffer.tostring(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxSubscriptionBillingPeriodOptionData.description = buffer.tostring(buf2)
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxSubscriptionBillingPeriodOptionData.display_price = buffer.tostring(buf2)
			elseif tag == 6 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxSubscriptionBillingPeriodOptionData.strikethrough_display_price = buffer.tostring(buf2)
			elseif tag == 9 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxSubscriptionBillingPeriodOptionData.button_text = buffer.tostring(buf2)
			elseif tag == 10 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxSubscriptionBillingPeriodOptionData.legal_text = buffer.tostring(buf2)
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

	return buyRobuxSubscriptionBillingPeriodOptionData
end

function BuyRobuxSubscriptionBillingPeriodOptionData:jsonEncode()
	local v2 = {}

	if self.product_id ~= nil and self.product_id ~= "" then
		v2.productId = self.product_id
	end

	if self.months ~= nil and self.months ~= 0 then
		v2.months = self.months
	end

	if self.title ~= nil and self.title ~= "" then
		v2.title = self.title
	end

	if self.description ~= nil then
		v2.description = self.description
	end

	if self.display_price ~= nil and self.display_price ~= "" then
		v2.displayPrice = self.display_price
	end

	if self.strikethrough_display_price ~= nil then
		v2.strikethroughDisplayPrice = self.strikethrough_display_price
	end

	if self.is_best_value then
		v2.isBestValue = self.is_best_value
	end

	if self.is_free_trial then
		v2.isFreeTrial = self.is_free_trial
	end

	if self.button_text ~= nil and self.button_text ~= "" then
		v2.buttonText = self.button_text
	end

	if self.legal_text ~= nil and self.legal_text ~= "" then
		v2.legalText = self.legal_text
	end

	return v2
end

function BuyRobuxSubscriptionBillingPeriodOptionData:jsonDecode()
	local buyRobuxSubscriptionBillingPeriodOptionData = BuyRobuxSubscriptionBillingPeriodOptionData.new()

	if self.product_id ~= nil then
		buyRobuxSubscriptionBillingPeriodOptionData.product_id = self.product_id
	end

	if self.productId ~= nil then
		buyRobuxSubscriptionBillingPeriodOptionData.product_id = self.productId
	end

	if self.months ~= nil then
		buyRobuxSubscriptionBillingPeriodOptionData.months = self.months
	end

	if self.title ~= nil then
		buyRobuxSubscriptionBillingPeriodOptionData.title = self.title
	end

	if self.description ~= nil then
		buyRobuxSubscriptionBillingPeriodOptionData.description = self.description
	end

	if self.display_price ~= nil then
		buyRobuxSubscriptionBillingPeriodOptionData.display_price = self.display_price
	end

	if self.displayPrice ~= nil then
		buyRobuxSubscriptionBillingPeriodOptionData.display_price = self.displayPrice
	end

	if self.strikethrough_display_price ~= nil then
		buyRobuxSubscriptionBillingPeriodOptionData.strikethrough_display_price = self.strikethrough_display_price
	end

	if self.strikethroughDisplayPrice ~= nil then
		buyRobuxSubscriptionBillingPeriodOptionData.strikethrough_display_price = self.strikethroughDisplayPrice
	end

	if self.is_best_value ~= nil then
		buyRobuxSubscriptionBillingPeriodOptionData.is_best_value = self.is_best_value
	end

	if self.isBestValue ~= nil then
		buyRobuxSubscriptionBillingPeriodOptionData.is_best_value = self.isBestValue
	end

	if self.is_free_trial ~= nil then
		buyRobuxSubscriptionBillingPeriodOptionData.is_free_trial = self.is_free_trial
	end

	if self.isFreeTrial ~= nil then
		buyRobuxSubscriptionBillingPeriodOptionData.is_free_trial = self.isFreeTrial
	end

	if self.button_text ~= nil then
		buyRobuxSubscriptionBillingPeriodOptionData.button_text = self.button_text
	end

	if self.buttonText ~= nil then
		buyRobuxSubscriptionBillingPeriodOptionData.button_text = self.buttonText
	end

	if self.legal_text ~= nil then
		buyRobuxSubscriptionBillingPeriodOptionData.legal_text = self.legal_text
	end

	if self.legalText ~= nil then
		buyRobuxSubscriptionBillingPeriodOptionData.legal_text = self.legalText
	end

	return buyRobuxSubscriptionBillingPeriodOptionData
end

BuyRobuxSubscriptionBillingPeriodOptionData.descriptor = {
	name = "BuyRobuxSubscriptionBillingPeriodOptionData",
	fullName = "roblox.apppageplatform.shared.v1beta1.BuyRobuxSubscriptionBillingPeriodOptionData",
}

v.BuyRobuxSubscriptionBillingPeriodOptionData = BuyRobuxSubscriptionBillingPeriodOptionData

typeRegistry.default:register(v.BuyRobuxSubscriptionBillingPeriodOptionData)

local BuyRobuxSubscriptionBenefitData = {}
BuyRobuxSubscriptionBenefitData.__index = BuyRobuxSubscriptionBenefitData

function BuyRobuxSubscriptionBenefitData.new(p)
	return setmetatable({
		icon = if p == nil or p.icon == nil then nil else p.icon,
		text = (p == nil or p.text == nil) and "" or p.text,
	}, BuyRobuxSubscriptionBenefitData)
end

function BuyRobuxSubscriptionBenefitData:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.icon ~= nil then
		local buf = self.icon:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.text ~= nil and self.text ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.text)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function BuyRobuxSubscriptionBenefitData.decode(buf: buffer)
	local buyRobuxSubscriptionBenefitData = BuyRobuxSubscriptionBenefitData.new()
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
				buyRobuxSubscriptionBenefitData.icon = v.BuyRobuxIconData.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				buyRobuxSubscriptionBenefitData.text = buffer.tostring(buf2)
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

	return buyRobuxSubscriptionBenefitData
end

function BuyRobuxSubscriptionBenefitData:jsonEncode()
	local v2 = {}

	if self.icon ~= nil then
		v2.icon = self.icon:jsonEncode()
	end

	if self.text ~= nil and self.text ~= "" then
		v2.text = self.text
	end

	return v2
end

function BuyRobuxSubscriptionBenefitData:jsonDecode()
	local buyRobuxSubscriptionBenefitData = BuyRobuxSubscriptionBenefitData.new()

	if self.icon ~= nil then
		buyRobuxSubscriptionBenefitData.icon = v.BuyRobuxIconData.jsonDecode(self.icon)
	end

	if self.text ~= nil then
		buyRobuxSubscriptionBenefitData.text = self.text
	end

	return buyRobuxSubscriptionBenefitData
end

BuyRobuxSubscriptionBenefitData.descriptor = {
	name = "BuyRobuxSubscriptionBenefitData",
	fullName = "roblox.apppageplatform.shared.v1beta1.BuyRobuxSubscriptionBenefitData",
}

v.BuyRobuxSubscriptionBenefitData = BuyRobuxSubscriptionBenefitData

typeRegistry.default:register(v.BuyRobuxSubscriptionBenefitData)

return {
	BuyRobuxOneTimeProductData = v.BuyRobuxOneTimeProductData,
	BuyRobuxIconData = v.BuyRobuxIconData,
	BuyRobuxInlineBadgeData = v.BuyRobuxInlineBadgeData,
	BuyRobuxBonusRobuxData = v.BuyRobuxBonusRobuxData,
	BuyRobuxSubscriptionProductData = v.BuyRobuxSubscriptionProductData,
	BuyRobuxSubscriptionBillingPeriodSelectionData = v.BuyRobuxSubscriptionBillingPeriodSelectionData,
	BuyRobuxSubscriptionBillingPeriodOptionData = v.BuyRobuxSubscriptionBillingPeriodOptionData,
	BuyRobuxSubscriptionBenefitData = v.BuyRobuxSubscriptionBenefitData,
}