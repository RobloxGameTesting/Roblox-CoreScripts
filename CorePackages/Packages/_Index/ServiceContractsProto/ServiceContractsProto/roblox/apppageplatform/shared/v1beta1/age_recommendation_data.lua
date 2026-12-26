local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local custom_options = require(script.Parent.custom_options)

local AgeRecommendationDescriptor = {}
AgeRecommendationDescriptor.__index = AgeRecommendationDescriptor

function AgeRecommendationDescriptor.new(data)
	return setmetatable({
		name = (data == nil or data.name == nil) and "" or data.name,
		display_name = (data == nil or data.display_name == nil) and "" or data.display_name,
		contains = data ~= nil and data.contains ~= nil and data.contains,
	}, AgeRecommendationDescriptor)
end

function AgeRecommendationDescriptor:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.name ~= nil and self.name ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.name)
	end

	if self.display_name ~= nil and self.display_name ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.display_name)
	end

	if self.contains then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, if self.contains then 1 else 0)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function AgeRecommendationDescriptor.decode(buf: buffer)
	local ageRecommendationDescriptor = AgeRecommendationDescriptor.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 3 then
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)
				ageRecommendationDescriptor.contains = varInt ~= 0
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				ageRecommendationDescriptor.name = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				ageRecommendationDescriptor.display_name = buffer.tostring(buf2)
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

	return ageRecommendationDescriptor
end

function AgeRecommendationDescriptor:jsonEncode()
	local v2 = {}

	if self.name ~= nil and self.name ~= "" then
		v2.name = self.name
	end

	if self.display_name ~= nil and self.display_name ~= "" then
		v2.displayName = self.display_name
	end

	if self.contains then
		v2.contains = self.contains
	end

	return v2
end

function AgeRecommendationDescriptor:jsonDecode()
	local ageRecommendationDescriptor = AgeRecommendationDescriptor.new()

	if self.name ~= nil then
		ageRecommendationDescriptor.name = self.name
	end

	if self.display_name ~= nil then
		ageRecommendationDescriptor.display_name = self.display_name
	end

	if self.displayName ~= nil then
		ageRecommendationDescriptor.display_name = self.displayName
	end

	if self.contains ~= nil then
		ageRecommendationDescriptor.contains = self.contains
	end

	return ageRecommendationDescriptor
end

AgeRecommendationDescriptor.descriptor = {
	name = "AgeRecommendationDescriptor",
	fullName = "roblox.apppageplatform.shared.v1beta1.AgeRecommendationDescriptor",
}

v.AgeRecommendationDescriptor = AgeRecommendationDescriptor

typeRegistry.default:register(v.AgeRecommendationDescriptor)

local AgeRecommendationData = {}
AgeRecommendationData.__index = AgeRecommendationData

function AgeRecommendationData.new(data)
	return setmetatable({
		display_name = (data == nil or data.display_name == nil) and "" or data.display_name,
		display_name_with_header_short = (data == nil or data.display_name_with_header_short == nil) and ""
			or data.display_name_with_header_short,
		igrs_rating = (data == nil or data.igrs_rating == nil) and "" or data.igrs_rating,
		igrs_rating_display_message = (data == nil or data.igrs_rating_display_message == nil) and ""
			or data.igrs_rating_display_message,
		descriptors = if data == nil or data.descriptors == nil then {} else data.descriptors,
		minimum_age_display = if data == nil or data.minimum_age_display == nil then nil else data.minimum_age_display,
	}, AgeRecommendationData)
end

function AgeRecommendationData:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.display_name ~= nil and self.display_name ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.display_name)
	end

	if self.display_name_with_header_short ~= nil and self.display_name_with_header_short ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.display_name_with_header_short)
	end

	if self.igrs_rating ~= nil and self.igrs_rating ~= "" then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.igrs_rating)
	end

	if self.igrs_rating_display_message ~= nil and self.igrs_rating_display_message ~= "" then
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.igrs_rating_display_message)
	end

	if self.descriptors ~= nil and #self.descriptors > 0 then
		for _, descriptor in self.descriptors do
			local buf = descriptor:encode()
			source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	if self.minimum_age_display ~= nil then
		source, v2 = proto.writeTag(source, v2, 6, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.minimum_age_display)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function AgeRecommendationData.decode(buf: buffer)
	local ageRecommendationData = AgeRecommendationData.new()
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
				ageRecommendationData.display_name = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				ageRecommendationData.display_name_with_header_short = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				ageRecommendationData.igrs_rating = buffer.tostring(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				ageRecommendationData.igrs_rating_display_message = buffer.tostring(buf2)
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				table.insert(ageRecommendationData.descriptors, v.AgeRecommendationDescriptor.decode(buf2))
			elseif tag == 6 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				ageRecommendationData.minimum_age_display = buffer.tostring(buf2)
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

	return ageRecommendationData
end

function AgeRecommendationData:jsonEncode()
	local v2 = {}

	if self.display_name ~= nil and self.display_name ~= "" then
		v2.displayName = self.display_name
	end

	if self.display_name_with_header_short ~= nil and self.display_name_with_header_short ~= "" then
		v2.displayNameWithHeaderShort = self.display_name_with_header_short
	end

	if self.igrs_rating ~= nil and self.igrs_rating ~= "" then
		v2.igrsRating = self.igrs_rating
	end

	if self.igrs_rating_display_message ~= nil and self.igrs_rating_display_message ~= "" then
		v2.igrsRatingDisplayMessage = self.igrs_rating_display_message
	end

	if self.descriptors ~= nil and #self.descriptors > 0 then
		local descriptors = {}
		for _, descriptor in self.descriptors do
			table.insert(descriptors, descriptor:jsonEncode())
		end
		v2.descriptors = descriptors
	end

	if self.minimum_age_display ~= nil then
		v2.minimumAgeDisplay = self.minimum_age_display
	end

	return v2
end

function AgeRecommendationData:jsonDecode()
	local ageRecommendationData = AgeRecommendationData.new()

	if self.display_name ~= nil then
		ageRecommendationData.display_name = self.display_name
	end

	if self.displayName ~= nil then
		ageRecommendationData.display_name = self.displayName
	end

	if self.display_name_with_header_short ~= nil then
		ageRecommendationData.display_name_with_header_short = self.display_name_with_header_short
	end

	if self.displayNameWithHeaderShort ~= nil then
		ageRecommendationData.display_name_with_header_short = self.displayNameWithHeaderShort
	end

	if self.igrs_rating ~= nil then
		ageRecommendationData.igrs_rating = self.igrs_rating
	end

	if self.igrsRating ~= nil then
		ageRecommendationData.igrs_rating = self.igrsRating
	end

	if self.igrs_rating_display_message ~= nil then
		ageRecommendationData.igrs_rating_display_message = self.igrs_rating_display_message
	end

	if self.igrsRatingDisplayMessage ~= nil then
		ageRecommendationData.igrs_rating_display_message = self.igrsRatingDisplayMessage
	end

	if self.descriptors ~= nil then
		local descriptors = {}
		for _, descriptor in self.descriptors do
			table.insert(descriptors, v.AgeRecommendationDescriptor.jsonDecode(descriptor))
		end

		ageRecommendationData.descriptors = descriptors
	end

	if self.minimum_age_display ~= nil then
		ageRecommendationData.minimum_age_display = self.minimum_age_display
	end

	if self.minimumAgeDisplay ~= nil then
		ageRecommendationData.minimum_age_display = self.minimumAgeDisplay
	end

	return ageRecommendationData
end

AgeRecommendationData.descriptor = {
	name = "AgeRecommendationData",
	fullName = "roblox.apppageplatform.shared.v1beta1.AgeRecommendationData",
}

v.AgeRecommendationData = AgeRecommendationData

typeRegistry.default:register(v.AgeRecommendationData)

return {
	AgeRecommendationDescriptor = v.AgeRecommendationDescriptor,
	AgeRecommendationData = v.AgeRecommendationData,
}