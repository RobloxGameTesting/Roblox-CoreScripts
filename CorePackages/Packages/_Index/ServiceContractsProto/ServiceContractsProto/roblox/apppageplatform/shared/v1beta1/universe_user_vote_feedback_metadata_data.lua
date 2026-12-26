local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local custom_options = require(script.Parent.custom_options)

local UniverseUserVoteFeedbackMetadataData = {}
UniverseUserVoteFeedbackMetadataData.__index = UniverseUserVoteFeedbackMetadataData

function UniverseUserVoteFeedbackMetadataData.new(data)
	return setmetatable({
		capabilities = if data == nil or data.capabilities == nil then nil else data.capabilities,
		categories = if data == nil or data.categories == nil then {} else data.categories,
		comment = if data == nil or data.comment == nil then nil else data.comment,
		metadata = if data == nil or data.metadata == nil then nil else data.metadata,
	}, UniverseUserVoteFeedbackMetadataData)
end

function UniverseUserVoteFeedbackMetadataData:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.capabilities ~= nil then
		local buf = self.capabilities:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.categories ~= nil and #self.categories > 0 then
		for _, category in self.categories do
			local buf = category:encode()
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	if self.comment ~= nil then
		local buf = self.comment:encode()
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.metadata ~= nil then
		local buf = self.metadata:encode()
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function UniverseUserVoteFeedbackMetadataData.decode(buf: buffer)
	local universeUserVoteFeedbackMetadataData = UniverseUserVoteFeedbackMetadataData.new()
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
				universeUserVoteFeedbackMetadataData.capabilities = v.UniverseUserVoteFeedbackMetadataData_Capabilities.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				table.insert(
					universeUserVoteFeedbackMetadataData.categories,
					v.UniverseUserVoteFeedbackMetadataData_Category.decode(buf2)
				)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				universeUserVoteFeedbackMetadataData.comment = v.UniverseUserVoteFeedbackMetadataData_Comment.decode(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				universeUserVoteFeedbackMetadataData.metadata = v.UniverseUserVoteFeedbackMetadataData_Metadata.decode(buf2)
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

	return universeUserVoteFeedbackMetadataData
end

function UniverseUserVoteFeedbackMetadataData:jsonEncode()
	local v2 = {}

	if self.capabilities ~= nil then
		v2.capabilities = self.capabilities:jsonEncode()
	end

	if self.categories ~= nil and #self.categories > 0 then
		local categories = {}
		for _, category in self.categories do
			table.insert(categories, category:jsonEncode())
		end
		v2.categories = categories
	end

	if self.comment ~= nil then
		v2.comment = self.comment:jsonEncode()
	end

	if self.metadata ~= nil then
		v2.metadata = self.metadata:jsonEncode()
	end

	return v2
end

function UniverseUserVoteFeedbackMetadataData:jsonDecode()
	local universeUserVoteFeedbackMetadataData = UniverseUserVoteFeedbackMetadataData.new()

	if self.capabilities ~= nil then
		universeUserVoteFeedbackMetadataData.capabilities = v.UniverseUserVoteFeedbackMetadataData_Capabilities.jsonDecode(self.capabilities)
	end

	if self.categories ~= nil then
		local categories = {}
		for _, category in self.categories do
			table.insert(categories, v.UniverseUserVoteFeedbackMetadataData_Category.jsonDecode(category))
		end

		universeUserVoteFeedbackMetadataData.categories = categories
	end

	if self.comment ~= nil then
		universeUserVoteFeedbackMetadataData.comment = v.UniverseUserVoteFeedbackMetadataData_Comment.jsonDecode(self.comment)
	end

	if self.metadata ~= nil then
		universeUserVoteFeedbackMetadataData.metadata = v.UniverseUserVoteFeedbackMetadataData_Metadata.jsonDecode(self.metadata)
	end

	return universeUserVoteFeedbackMetadataData
end

UniverseUserVoteFeedbackMetadataData.descriptor = {
	name = "UniverseUserVoteFeedbackMetadataData",
	fullName = "roblox.apppageplatform.shared.v1beta1.UniverseUserVoteFeedbackMetadataData",
}

v.UniverseUserVoteFeedbackMetadataData = UniverseUserVoteFeedbackMetadataData

typeRegistry.default:register(v.UniverseUserVoteFeedbackMetadataData)

local UniverseUserVoteFeedbackMetadataData_Capabilities = {}
UniverseUserVoteFeedbackMetadataData_Capabilities.__index = UniverseUserVoteFeedbackMetadataData_Capabilities

function UniverseUserVoteFeedbackMetadataData_Capabilities.new(data)
	return setmetatable({
		can_submit_review = data ~= nil and data.can_submit_review ~= nil and data.can_submit_review,
		can_submit_comment = data ~= nil and data.can_submit_comment ~= nil and data.can_submit_comment,
		can_submit_category_options =
			if data == nil or data.can_submit_category_options == nil then nil else data.can_submit_category_options,
	}, UniverseUserVoteFeedbackMetadataData_Capabilities)
end

function UniverseUserVoteFeedbackMetadataData_Capabilities:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.can_submit_review then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, if self.can_submit_review then 1 else 0)
	end

	if self.can_submit_comment then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, if self.can_submit_comment then 1 else 0)
	end

	if self.can_submit_category_options ~= nil then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, if self.can_submit_category_options then 1 else 0)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function UniverseUserVoteFeedbackMetadataData_Capabilities.decode(buf: buffer)
	local universeUserVoteFeedbackMetadataData_Capabilities = UniverseUserVoteFeedbackMetadataData_Capabilities.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)
				universeUserVoteFeedbackMetadataData_Capabilities.can_submit_review = varInt ~= 0
			elseif tag == 2 then
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)
				universeUserVoteFeedbackMetadataData_Capabilities.can_submit_comment = varInt ~= 0
			elseif tag == 3 then
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)
				universeUserVoteFeedbackMetadataData_Capabilities.can_submit_category_options = varInt ~= 0
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			local varInt
			varInt, v2 = proto.readVarInt(buf, v2)

			v2 += varInt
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

	return universeUserVoteFeedbackMetadataData_Capabilities
end

function UniverseUserVoteFeedbackMetadataData_Capabilities:jsonEncode()
	local v2 = {}

	if self.can_submit_review then
		v2.canSubmitReview = self.can_submit_review
	end

	if self.can_submit_comment then
		v2.canSubmitComment = self.can_submit_comment
	end

	if self.can_submit_category_options ~= nil then
		v2.canSubmitCategoryOptions = self.can_submit_category_options
	end

	return v2
end

function UniverseUserVoteFeedbackMetadataData_Capabilities:jsonDecode()
	local universeUserVoteFeedbackMetadataData_Capabilities = UniverseUserVoteFeedbackMetadataData_Capabilities.new()

	if self.can_submit_review ~= nil then
		universeUserVoteFeedbackMetadataData_Capabilities.can_submit_review = self.can_submit_review
	end

	if self.canSubmitReview ~= nil then
		universeUserVoteFeedbackMetadataData_Capabilities.can_submit_review = self.canSubmitReview
	end

	if self.can_submit_comment ~= nil then
		universeUserVoteFeedbackMetadataData_Capabilities.can_submit_comment = self.can_submit_comment
	end

	if self.canSubmitComment ~= nil then
		universeUserVoteFeedbackMetadataData_Capabilities.can_submit_comment = self.canSubmitComment
	end

	if self.can_submit_category_options ~= nil then
		universeUserVoteFeedbackMetadataData_Capabilities.can_submit_category_options = self.can_submit_category_options
	end

	if self.canSubmitCategoryOptions ~= nil then
		universeUserVoteFeedbackMetadataData_Capabilities.can_submit_category_options = self.canSubmitCategoryOptions
	end

	return universeUserVoteFeedbackMetadataData_Capabilities
end

UniverseUserVoteFeedbackMetadataData_Capabilities.descriptor = {
	name = "UniverseUserVoteFeedbackMetadataData_Capabilities",
	fullName = "roblox.apppageplatform.shared.v1beta1.Capabilities",
}

v.UniverseUserVoteFeedbackMetadataData_Capabilities = UniverseUserVoteFeedbackMetadataData_Capabilities

typeRegistry.default:register(v.UniverseUserVoteFeedbackMetadataData_Capabilities)

local UniverseUserVoteFeedbackMetadataData_Category = {}
UniverseUserVoteFeedbackMetadataData_Category.__index = UniverseUserVoteFeedbackMetadataData_Category

function UniverseUserVoteFeedbackMetadataData_Category.new(data)
	return setmetatable({
		type = (data == nil or data.type == nil) and "" or data.type,
		label = (data == nil or data.label == nil) and "" or data.label,
		allows_multiple_selections = data ~= nil
			and data.allows_multiple_selections ~= nil
			and data.allows_multiple_selections,
		options = if data == nil or data.options == nil then {} else data.options,
	}, UniverseUserVoteFeedbackMetadataData_Category)
end

function UniverseUserVoteFeedbackMetadataData_Category:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.type ~= nil and self.type ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.type)
	end

	if self.label ~= nil and self.label ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.label)
	end

	if self.allows_multiple_selections then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, if self.allows_multiple_selections then 1 else 0)
	end

	if self.options ~= nil and #self.options > 0 then
		for _, option in self.options do
			local buf = option:encode()
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function UniverseUserVoteFeedbackMetadataData_Category.decode(buf: buffer)
	local universeUserVoteFeedbackMetadataData_Category = UniverseUserVoteFeedbackMetadataData_Category.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 3 then
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)
				universeUserVoteFeedbackMetadataData_Category.allows_multiple_selections = varInt ~= 0
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				universeUserVoteFeedbackMetadataData_Category.type = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				universeUserVoteFeedbackMetadataData_Category.label = buffer.tostring(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				table.insert(
					universeUserVoteFeedbackMetadataData_Category.options,
					v.UniverseUserVoteFeedbackMetadataData_Category_Option.decode(buf2)
				)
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

	return universeUserVoteFeedbackMetadataData_Category
end

function UniverseUserVoteFeedbackMetadataData_Category:jsonEncode()
	local v2 = {}

	if self.type ~= nil and self.type ~= "" then
		v2.type = self.type
	end

	if self.label ~= nil and self.label ~= "" then
		v2.label = self.label
	end

	if self.allows_multiple_selections then
		v2.allowsMultipleSelections = self.allows_multiple_selections
	end

	if self.options ~= nil and #self.options > 0 then
		local options = {}
		for _, option in self.options do
			table.insert(options, option:jsonEncode())
		end
		v2.options = options
	end

	return v2
end

function UniverseUserVoteFeedbackMetadataData_Category:jsonDecode()
	local universeUserVoteFeedbackMetadataData_Category = UniverseUserVoteFeedbackMetadataData_Category.new()

	if self.type ~= nil then
		universeUserVoteFeedbackMetadataData_Category.type = self.type
	end

	if self.label ~= nil then
		universeUserVoteFeedbackMetadataData_Category.label = self.label
	end

	if self.allows_multiple_selections ~= nil then
		universeUserVoteFeedbackMetadataData_Category.allows_multiple_selections = self.allows_multiple_selections
	end

	if self.allowsMultipleSelections ~= nil then
		universeUserVoteFeedbackMetadataData_Category.allows_multiple_selections = self.allowsMultipleSelections
	end

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.UniverseUserVoteFeedbackMetadataData_Category_Option.jsonDecode(option))
		end

		universeUserVoteFeedbackMetadataData_Category.options = options
	end

	return universeUserVoteFeedbackMetadataData_Category
end

UniverseUserVoteFeedbackMetadataData_Category.descriptor = {
	name = "UniverseUserVoteFeedbackMetadataData_Category",
	fullName = "roblox.apppageplatform.shared.v1beta1.Category",
}

v.UniverseUserVoteFeedbackMetadataData_Category = UniverseUserVoteFeedbackMetadataData_Category

typeRegistry.default:register(v.UniverseUserVoteFeedbackMetadataData_Category)

local UniverseUserVoteFeedbackMetadataData_Category_Option = {}
UniverseUserVoteFeedbackMetadataData_Category_Option.__index = UniverseUserVoteFeedbackMetadataData_Category_Option

function UniverseUserVoteFeedbackMetadataData_Category_Option.new(p)
	return setmetatable({
		id = (p == nil or p.id == nil) and "" or p.id,
		label = (p == nil or p.label == nil) and "" or p.label,
	}, UniverseUserVoteFeedbackMetadataData_Category_Option)
end

function UniverseUserVoteFeedbackMetadataData_Category_Option:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.id ~= nil and self.id ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.id)
	end

	if self.label ~= nil and self.label ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.label)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function UniverseUserVoteFeedbackMetadataData_Category_Option.decode(buf: buffer)
	local universeUserVoteFeedbackMetadataData_Category_Option = UniverseUserVoteFeedbackMetadataData_Category_Option.new()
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
				universeUserVoteFeedbackMetadataData_Category_Option.id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				universeUserVoteFeedbackMetadataData_Category_Option.label = buffer.tostring(buf2)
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

	return universeUserVoteFeedbackMetadataData_Category_Option
end

function UniverseUserVoteFeedbackMetadataData_Category_Option:jsonEncode()
	local v2 = {}

	if self.id ~= nil and self.id ~= "" then
		v2.id = self.id
	end

	if self.label ~= nil and self.label ~= "" then
		v2.label = self.label
	end

	return v2
end

function UniverseUserVoteFeedbackMetadataData_Category_Option:jsonDecode()
	local universeUserVoteFeedbackMetadataData_Category_Option = UniverseUserVoteFeedbackMetadataData_Category_Option.new()

	if self.id ~= nil then
		universeUserVoteFeedbackMetadataData_Category_Option.id = self.id
	end

	if self.label ~= nil then
		universeUserVoteFeedbackMetadataData_Category_Option.label = self.label
	end

	return universeUserVoteFeedbackMetadataData_Category_Option
end

UniverseUserVoteFeedbackMetadataData_Category_Option.descriptor = {
	name = "UniverseUserVoteFeedbackMetadataData_Category_Option",
	fullName = "roblox.apppageplatform.shared.v1beta1.Option",
}

v.UniverseUserVoteFeedbackMetadataData_Category_Option = UniverseUserVoteFeedbackMetadataData_Category_Option

typeRegistry.default:register(v.UniverseUserVoteFeedbackMetadataData_Category_Option)

local UniverseUserVoteFeedbackMetadataData_Comment = {}
UniverseUserVoteFeedbackMetadataData_Comment.__index = UniverseUserVoteFeedbackMetadataData_Comment

function UniverseUserVoteFeedbackMetadataData_Comment.new(data)
	return setmetatable({
		label = (data == nil or data.label == nil) and "" or data.label,
		placeholder_text = (data == nil or data.placeholder_text == nil) and "" or data.placeholder_text,
		minimum_length = if data == nil or data.minimum_length == nil then 0 else data.minimum_length,
		maximum_length = if data == nil or data.maximum_length == nil then 0 else data.maximum_length,
	}, UniverseUserVoteFeedbackMetadataData_Comment)
end

function UniverseUserVoteFeedbackMetadataData_Comment:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.label ~= nil and self.label ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.label)
	end

	if self.placeholder_text ~= nil and self.placeholder_text ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.placeholder_text)
	end

	if self.minimum_length ~= nil and self.minimum_length ~= 0 then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.minimum_length)
	end

	if self.maximum_length ~= nil and self.maximum_length ~= 0 then
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.maximum_length)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function UniverseUserVoteFeedbackMetadataData_Comment.decode(buf: buffer)
	local universeUserVoteFeedbackMetadataData_Comment = UniverseUserVoteFeedbackMetadataData_Comment.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 3 then
				local minimum_length
				minimum_length, v2 = proto.readVarIntI32(buf, v2)
				universeUserVoteFeedbackMetadataData_Comment.minimum_length = minimum_length
			elseif tag == 4 then
				local maximum_length
				maximum_length, v2 = proto.readVarIntI32(buf, v2)
				universeUserVoteFeedbackMetadataData_Comment.maximum_length = maximum_length
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				universeUserVoteFeedbackMetadataData_Comment.label = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				universeUserVoteFeedbackMetadataData_Comment.placeholder_text = buffer.tostring(buf2)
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

	return universeUserVoteFeedbackMetadataData_Comment
end

function UniverseUserVoteFeedbackMetadataData_Comment:jsonEncode()
	local v2 = {}

	if self.label ~= nil and self.label ~= "" then
		v2.label = self.label
	end

	if self.placeholder_text ~= nil and self.placeholder_text ~= "" then
		v2.placeholderText = self.placeholder_text
	end

	if self.minimum_length ~= nil and self.minimum_length ~= 0 then
		v2.minimumLength = self.minimum_length
	end

	if self.maximum_length ~= nil and self.maximum_length ~= 0 then
		v2.maximumLength = self.maximum_length
	end

	return v2
end

function UniverseUserVoteFeedbackMetadataData_Comment:jsonDecode()
	local universeUserVoteFeedbackMetadataData_Comment = UniverseUserVoteFeedbackMetadataData_Comment.new()

	if self.label ~= nil then
		universeUserVoteFeedbackMetadataData_Comment.label = self.label
	end

	if self.placeholder_text ~= nil then
		universeUserVoteFeedbackMetadataData_Comment.placeholder_text = self.placeholder_text
	end

	if self.placeholderText ~= nil then
		universeUserVoteFeedbackMetadataData_Comment.placeholder_text = self.placeholderText
	end

	if self.minimum_length ~= nil then
		universeUserVoteFeedbackMetadataData_Comment.minimum_length = self.minimum_length
	end

	if self.minimumLength ~= nil then
		universeUserVoteFeedbackMetadataData_Comment.minimum_length = self.minimumLength
	end

	if self.maximum_length ~= nil then
		universeUserVoteFeedbackMetadataData_Comment.maximum_length = self.maximum_length
	end

	if self.maximumLength ~= nil then
		universeUserVoteFeedbackMetadataData_Comment.maximum_length = self.maximumLength
	end

	return universeUserVoteFeedbackMetadataData_Comment
end

UniverseUserVoteFeedbackMetadataData_Comment.descriptor = {
	name = "UniverseUserVoteFeedbackMetadataData_Comment",
	fullName = "roblox.apppageplatform.shared.v1beta1.Comment",
}

v.UniverseUserVoteFeedbackMetadataData_Comment = UniverseUserVoteFeedbackMetadataData_Comment

typeRegistry.default:register(v.UniverseUserVoteFeedbackMetadataData_Comment)

local UniverseUserVoteFeedbackMetadataData_Metadata = {}
UniverseUserVoteFeedbackMetadataData_Metadata.__index = UniverseUserVoteFeedbackMetadataData_Metadata

function UniverseUserVoteFeedbackMetadataData_Metadata.new(data)
	return setmetatable({
		disclaimer_label = (data == nil or data.disclaimer_label == nil) and "" or data.disclaimer_label,
		submit_button_label = (data == nil or data.submit_button_label == nil) and "" or data.submit_button_label,
		form_title_label = (data == nil or data.form_title_label == nil) and "" or data.form_title_label,
	}, UniverseUserVoteFeedbackMetadataData_Metadata)
end

function UniverseUserVoteFeedbackMetadataData_Metadata:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.disclaimer_label ~= nil and self.disclaimer_label ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.disclaimer_label)
	end

	if self.submit_button_label ~= nil and self.submit_button_label ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.submit_button_label)
	end

	if self.form_title_label ~= nil and self.form_title_label ~= "" then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.form_title_label)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function UniverseUserVoteFeedbackMetadataData_Metadata.decode(buf: buffer)
	local universeUserVoteFeedbackMetadataData_Metadata = UniverseUserVoteFeedbackMetadataData_Metadata.new()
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
				universeUserVoteFeedbackMetadataData_Metadata.disclaimer_label = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				universeUserVoteFeedbackMetadataData_Metadata.submit_button_label = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				universeUserVoteFeedbackMetadataData_Metadata.form_title_label = buffer.tostring(buf2)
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

	return universeUserVoteFeedbackMetadataData_Metadata
end

function UniverseUserVoteFeedbackMetadataData_Metadata:jsonEncode()
	local v2 = {}

	if self.disclaimer_label ~= nil and self.disclaimer_label ~= "" then
		v2.disclaimerLabel = self.disclaimer_label
	end

	if self.submit_button_label ~= nil and self.submit_button_label ~= "" then
		v2.submitButtonLabel = self.submit_button_label
	end

	if self.form_title_label ~= nil and self.form_title_label ~= "" then
		v2.formTitleLabel = self.form_title_label
	end

	return v2
end

function UniverseUserVoteFeedbackMetadataData_Metadata:jsonDecode()
	local universeUserVoteFeedbackMetadataData_Metadata = UniverseUserVoteFeedbackMetadataData_Metadata.new()

	if self.disclaimer_label ~= nil then
		universeUserVoteFeedbackMetadataData_Metadata.disclaimer_label = self.disclaimer_label
	end

	if self.disclaimerLabel ~= nil then
		universeUserVoteFeedbackMetadataData_Metadata.disclaimer_label = self.disclaimerLabel
	end

	if self.submit_button_label ~= nil then
		universeUserVoteFeedbackMetadataData_Metadata.submit_button_label = self.submit_button_label
	end

	if self.submitButtonLabel ~= nil then
		universeUserVoteFeedbackMetadataData_Metadata.submit_button_label = self.submitButtonLabel
	end

	if self.form_title_label ~= nil then
		universeUserVoteFeedbackMetadataData_Metadata.form_title_label = self.form_title_label
	end

	if self.formTitleLabel ~= nil then
		universeUserVoteFeedbackMetadataData_Metadata.form_title_label = self.formTitleLabel
	end

	return universeUserVoteFeedbackMetadataData_Metadata
end

UniverseUserVoteFeedbackMetadataData_Metadata.descriptor = {
	name = "UniverseUserVoteFeedbackMetadataData_Metadata",
	fullName = "roblox.apppageplatform.shared.v1beta1.Metadata",
}

v.UniverseUserVoteFeedbackMetadataData_Metadata = UniverseUserVoteFeedbackMetadataData_Metadata

typeRegistry.default:register(v.UniverseUserVoteFeedbackMetadataData_Metadata)

return {
	UniverseUserVoteFeedbackMetadataData = v.UniverseUserVoteFeedbackMetadataData,
	UniverseUserVoteFeedbackMetadataData_Capabilities = v.UniverseUserVoteFeedbackMetadataData_Capabilities,
	UniverseUserVoteFeedbackMetadataData_Category = v.UniverseUserVoteFeedbackMetadataData_Category,
	UniverseUserVoteFeedbackMetadataData_Category_Option = v.UniverseUserVoteFeedbackMetadataData_Category_Option,
	UniverseUserVoteFeedbackMetadataData_Comment = v.UniverseUserVoteFeedbackMetadataData_Comment,
	UniverseUserVoteFeedbackMetadataData_Metadata = v.UniverseUserVoteFeedbackMetadataData_Metadata,
}