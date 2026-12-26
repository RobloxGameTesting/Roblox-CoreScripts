local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local CustomFormData = {}
CustomFormData.__index = CustomFormData

function CustomFormData.new(data)
	return setmetatable({
		form_definition = if data == nil or data.form_definition == nil then nil else data.form_definition,
		viewer_response = if data == nil or data.viewer_response == nil then nil else data.viewer_response,
		results = if data == nil or data.results == nil then nil else data.results,
		is_editable = if data == nil or data.is_editable == nil then nil else data.is_editable,
		disabled_message = if data == nil or data.disabled_message == nil then nil else data.disabled_message,
	}, CustomFormData)
end

function CustomFormData:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.form_definition ~= nil then
		local buf = self.form_definition:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.viewer_response ~= nil then
		local buf = self.viewer_response:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.results ~= nil then
		local buf = self.results:encode()
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.is_editable ~= nil then
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, if self.is_editable then 1 else 0)
	end

	if self.disabled_message ~= nil then
		source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.disabled_message)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function CustomFormData.decode(buf: buffer)
	local customFormData = CustomFormData.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 4 then
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)
				customFormData.is_editable = varInt ~= 0
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				customFormData.form_definition = v.CustomFormDefinitionData.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				customFormData.viewer_response = v.CustomFormResponseData.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				customFormData.results = v.CustomFormResultsData.decode(buf2)
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				customFormData.disabled_message = buffer.tostring(buf2)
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

	return customFormData
end

function CustomFormData:jsonEncode()
	local v2 = {}

	if self.form_definition ~= nil then
		v2.formDefinition = self.form_definition:jsonEncode()
	end

	if self.viewer_response ~= nil then
		v2.viewerResponse = self.viewer_response:jsonEncode()
	end

	if self.results ~= nil then
		v2.results = self.results:jsonEncode()
	end

	if self.is_editable ~= nil then
		v2.isEditable = self.is_editable
	end

	if self.disabled_message ~= nil then
		v2.disabledMessage = self.disabled_message
	end

	return v2
end

function CustomFormData:jsonDecode()
	local customFormData = CustomFormData.new()

	if self.form_definition ~= nil then
		customFormData.form_definition = v.CustomFormDefinitionData.jsonDecode(self.form_definition)
	end

	if self.formDefinition ~= nil then
		customFormData.form_definition = v.CustomFormDefinitionData.jsonDecode(self.formDefinition)
	end

	if self.viewer_response ~= nil then
		customFormData.viewer_response = v.CustomFormResponseData.jsonDecode(self.viewer_response)
	end

	if self.viewerResponse ~= nil then
		customFormData.viewer_response = v.CustomFormResponseData.jsonDecode(self.viewerResponse)
	end

	if self.results ~= nil then
		customFormData.results = v.CustomFormResultsData.jsonDecode(self.results)
	end

	if self.is_editable ~= nil then
		customFormData.is_editable = self.is_editable
	end

	if self.isEditable ~= nil then
		customFormData.is_editable = self.isEditable
	end

	if self.disabled_message ~= nil then
		customFormData.disabled_message = self.disabled_message
	end

	if self.disabledMessage ~= nil then
		customFormData.disabled_message = self.disabledMessage
	end

	return customFormData
end

CustomFormData.descriptor = {
	name = "CustomFormData",
	fullName = "roblox.apppageplatform.shared.v1beta1.CustomFormData",
}

v.CustomFormData = CustomFormData

typeRegistry.default:register(v.CustomFormData)

local CustomFormDefinitionData = {}
CustomFormDefinitionData.__index = CustomFormDefinitionData

function CustomFormDefinitionData.new(data)
	return setmetatable({
		form_id = (data == nil or data.form_id == nil) and "" or data.form_id,
		title = if data == nil or data.title == nil then nil else data.title,
		description = if data == nil or data.description == nil then nil else data.description,
		sections = if data == nil or data.sections == nil then {} else data.sections,
	}, CustomFormDefinitionData)
end

function CustomFormDefinitionData:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.form_id ~= nil and self.form_id ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.form_id)
	end

	if self.title ~= nil then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.title)
	end

	if self.description ~= nil then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.description)
	end

	if self.sections ~= nil and #self.sections > 0 then
		for _, section in self.sections do
			local buf = section:encode()
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function CustomFormDefinitionData.decode(buf: buffer)
	local customFormDefinitionData = CustomFormDefinitionData.new()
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
				customFormDefinitionData.form_id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				customFormDefinitionData.title = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				customFormDefinitionData.description = buffer.tostring(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				table.insert(customFormDefinitionData.sections, v.CustomFormSectionData.decode(buf2))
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

	return customFormDefinitionData
end

function CustomFormDefinitionData:jsonEncode()
	local v2 = {}

	if self.form_id ~= nil and self.form_id ~= "" then
		v2.formId = self.form_id
	end

	if self.title ~= nil then
		v2.title = self.title
	end

	if self.description ~= nil then
		v2.description = self.description
	end

	if self.sections ~= nil and #self.sections > 0 then
		local sections = {}
		for _, section in self.sections do
			table.insert(sections, section:jsonEncode())
		end
		v2.sections = sections
	end

	return v2
end

function CustomFormDefinitionData:jsonDecode()
	local customFormDefinitionData = CustomFormDefinitionData.new()

	if self.form_id ~= nil then
		customFormDefinitionData.form_id = self.form_id
	end

	if self.formId ~= nil then
		customFormDefinitionData.form_id = self.formId
	end

	if self.title ~= nil then
		customFormDefinitionData.title = self.title
	end

	if self.description ~= nil then
		customFormDefinitionData.description = self.description
	end

	if self.sections ~= nil then
		local sections = {}
		for _, section in self.sections do
			table.insert(sections, v.CustomFormSectionData.jsonDecode(section))
		end

		customFormDefinitionData.sections = sections
	end

	return customFormDefinitionData
end

CustomFormDefinitionData.descriptor = {
	name = "CustomFormDefinitionData",
	fullName = "roblox.apppageplatform.shared.v1beta1.CustomFormDefinitionData",
}

v.CustomFormDefinitionData = CustomFormDefinitionData

typeRegistry.default:register(v.CustomFormDefinitionData)

local CustomFormSectionData = {}
CustomFormSectionData.__index = CustomFormSectionData

function CustomFormSectionData.new(data)
	return setmetatable({
		id = (data == nil or data.id == nil) and "" or data.id,
		header = if data == nil or data.header == nil then nil else data.header,
		fields = if data == nil or data.fields == nil then {} else data.fields,
	}, CustomFormSectionData)
end

function CustomFormSectionData:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.id ~= nil and self.id ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.id)
	end

	if self.header ~= nil then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.header)
	end

	if self.fields ~= nil and #self.fields > 0 then
		for _, field in self.fields do
			local buf = field:encode()
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function CustomFormSectionData.decode(buf: buffer)
	local customFormSectionData = CustomFormSectionData.new()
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
				customFormSectionData.id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				customFormSectionData.header = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				table.insert(customFormSectionData.fields, v.CustomFormFieldData.decode(buf2))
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

	return customFormSectionData
end

function CustomFormSectionData:jsonEncode()
	local v2 = {}

	if self.id ~= nil and self.id ~= "" then
		v2.id = self.id
	end

	if self.header ~= nil then
		v2.header = self.header
	end

	if self.fields ~= nil and #self.fields > 0 then
		local fields = {}
		for _, field in self.fields do
			table.insert(fields, field:jsonEncode())
		end
		v2.fields = fields
	end

	return v2
end

function CustomFormSectionData:jsonDecode()
	local customFormSectionData = CustomFormSectionData.new()

	if self.id ~= nil then
		customFormSectionData.id = self.id
	end

	if self.header ~= nil then
		customFormSectionData.header = self.header
	end

	if self.fields ~= nil then
		local fields = {}
		for _, field in self.fields do
			table.insert(fields, v.CustomFormFieldData.jsonDecode(field))
		end

		customFormSectionData.fields = fields
	end

	return customFormSectionData
end

CustomFormSectionData.descriptor = {
	name = "CustomFormSectionData",
	fullName = "roblox.apppageplatform.shared.v1beta1.CustomFormSectionData",
}

v.CustomFormSectionData = CustomFormSectionData

typeRegistry.default:register(v.CustomFormSectionData)

local CustomFormFieldData = {}
CustomFormFieldData.__index = CustomFormFieldData

function CustomFormFieldData.new(data)
	return setmetatable({
		field_id = (data == nil or data.field_id == nil) and "" or data.field_id,
		field_type = if data == nil or data.field_type == nil
			then assert(v.CustomFormFieldType.fromNumber(0), "Enum has no 0 default")
			else data.field_type,
		label = if data == nil or data.label == nil then nil else data.label,
		options = if data == nil or data.options == nil then {} else data.options,
	}, CustomFormFieldData)
end

function CustomFormFieldData:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.field_id ~= nil and self.field_id ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.field_id)
	end

	if
		self.field_type ~= nil
		and (
			self.field_type ~= nil and self.field_type ~= 0
			or self.field_type ~= v.CustomFormFieldType.fromNumber(0)
		)
	then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.varint)

		source, v2 = proto.writeVarInt(source, v2, v.CustomFormFieldType.toNumber(self.field_type))
	end

	if self.label ~= nil then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.label)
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

function CustomFormFieldData.decode(buf: buffer)
	local customFormFieldData = CustomFormFieldData.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 2 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				customFormFieldData.field_type = v.CustomFormFieldType.fromNumber(varIntI32) or varIntI32
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				customFormFieldData.field_id = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				customFormFieldData.label = buffer.tostring(buf2)
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				table.insert(customFormFieldData.options, v.CustomFormOptionData.decode(buf2))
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

	return customFormFieldData
end

function CustomFormFieldData:jsonEncode()
	local v2 = {}

	if self.field_id ~= nil and self.field_id ~= "" then
		v2.fieldId = self.field_id
	end

	if
		self.field_type ~= nil
		and (
			self.field_type ~= nil and self.field_type ~= 0
			or self.field_type ~= v.CustomFormFieldType.fromNumber(0)
		)
	then
		if typeof(self.field_type) == "number" then
			v2.fieldType = self.field_type
		else
			v2.fieldType = v.CustomFormFieldType.toNumber(self.field_type)
		end
	end

	if self.label ~= nil then
		v2.label = self.label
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

function CustomFormFieldData:jsonDecode()
	local customFormFieldData = CustomFormFieldData.new()

	if self.field_id ~= nil then
		customFormFieldData.field_id = self.field_id
	end

	if self.fieldId ~= nil then
		customFormFieldData.field_id = self.fieldId
	end

	if self.field_type ~= nil then
		if typeof(self.field_type) == "number" then
			customFormFieldData.field_type = v.CustomFormFieldType.fromNumber(self.field_type) or self.field_type
		else
			customFormFieldData.field_type = v.CustomFormFieldType.fromName(self.field_type) or self.field_type
		end
	end

	if self.fieldType ~= nil then
		if typeof(self.fieldType) == "number" then
			customFormFieldData.field_type = v.CustomFormFieldType.fromNumber(self.fieldType) or self.fieldType
		else
			customFormFieldData.field_type = v.CustomFormFieldType.fromName(self.fieldType) or self.fieldType
		end
	end

	if self.label ~= nil then
		customFormFieldData.label = self.label
	end

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.CustomFormOptionData.jsonDecode(option))
		end

		customFormFieldData.options = options
	end

	return customFormFieldData
end

CustomFormFieldData.descriptor = {
	name = "CustomFormFieldData",
	fullName = "roblox.apppageplatform.shared.v1beta1.CustomFormFieldData",
}

v.CustomFormFieldData = CustomFormFieldData

typeRegistry.default:register(v.CustomFormFieldData)

local CustomFormOptionData = {}
CustomFormOptionData.__index = CustomFormOptionData

function CustomFormOptionData.new(p)
	return setmetatable({
		option_id = (p == nil or p.option_id == nil) and "" or p.option_id,
		label = (p == nil or p.label == nil) and "" or p.label,
	}, CustomFormOptionData)
end

function CustomFormOptionData:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.option_id ~= nil and self.option_id ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.option_id)
	end

	if self.label ~= nil and self.label ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.label)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function CustomFormOptionData.decode(buf: buffer)
	local customFormOptionData = CustomFormOptionData.new()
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
				customFormOptionData.option_id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				customFormOptionData.label = buffer.tostring(buf2)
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

	return customFormOptionData
end

function CustomFormOptionData:jsonEncode()
	local v2 = {}

	if self.option_id ~= nil and self.option_id ~= "" then
		v2.optionId = self.option_id
	end

	if self.label ~= nil and self.label ~= "" then
		v2.label = self.label
	end

	return v2
end

function CustomFormOptionData:jsonDecode()
	local customFormOptionData = CustomFormOptionData.new()

	if self.option_id ~= nil then
		customFormOptionData.option_id = self.option_id
	end

	if self.optionId ~= nil then
		customFormOptionData.option_id = self.optionId
	end

	if self.label ~= nil then
		customFormOptionData.label = self.label
	end

	return customFormOptionData
end

CustomFormOptionData.descriptor = {
	name = "CustomFormOptionData",
	fullName = "roblox.apppageplatform.shared.v1beta1.CustomFormOptionData",
}

v.CustomFormOptionData = CustomFormOptionData

typeRegistry.default:register(v.CustomFormOptionData)

local CustomFormResponseData = {}
CustomFormResponseData.__index = CustomFormResponseData

function CustomFormResponseData.new(p)
	return setmetatable({
		answers = if p == nil or p.answers == nil then {} else p.answers,
	}, CustomFormResponseData)
end

function CustomFormResponseData:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.answers ~= nil and #self.answers > 0 then
		for _, answer in self.answers do
			local buf = answer:encode()
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function CustomFormResponseData.decode(buf: buffer)
	local customFormResponseData = CustomFormResponseData.new()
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
				table.insert(customFormResponseData.answers, v.CustomFormAnswerData.decode(buf2))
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

	return customFormResponseData
end

function CustomFormResponseData:jsonEncode()
	local v2 = {}

	if self.answers ~= nil and #self.answers > 0 then
		local answers = {}
		for _, answer in self.answers do
			table.insert(answers, answer:jsonEncode())
		end
		v2.answers = answers
	end

	return v2
end

function CustomFormResponseData:jsonDecode()
	local customFormResponseData = CustomFormResponseData.new()

	if self.answers ~= nil then
		local answers = {}
		for _, answer in self.answers do
			table.insert(answers, v.CustomFormAnswerData.jsonDecode(answer))
		end

		customFormResponseData.answers = answers
	end

	return customFormResponseData
end

CustomFormResponseData.descriptor = {
	name = "CustomFormResponseData",
	fullName = "roblox.apppageplatform.shared.v1beta1.CustomFormResponseData",
}

v.CustomFormResponseData = CustomFormResponseData

typeRegistry.default:register(v.CustomFormResponseData)

local CustomFormAnswerData = {}
CustomFormAnswerData.__index = CustomFormAnswerData

function CustomFormAnswerData.new(p)
	return setmetatable({
		field_id = (p == nil or p.field_id == nil) and "" or p.field_id,
		option_ids = if p == nil or p.option_ids == nil then {} else p.option_ids,
	}, CustomFormAnswerData)
end

function CustomFormAnswerData:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.field_id ~= nil and self.field_id ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.field_id)
	end

	if self.option_ids ~= nil and #self.option_ids > 0 then
		for _, option_id in self.option_ids do
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, option_id)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function CustomFormAnswerData.decode(buf: buffer)
	local customFormAnswerData = CustomFormAnswerData.new()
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
				customFormAnswerData.field_id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				table.insert(customFormAnswerData.option_ids, buffer.tostring(buf2))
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

	return customFormAnswerData
end

function CustomFormAnswerData:jsonEncode()
	local v2 = {}

	if self.field_id ~= nil and self.field_id ~= "" then
		v2.fieldId = self.field_id
	end

	if self.option_ids ~= nil and #self.option_ids > 0 then
		local optionIds = {}
		for _, option_id in self.option_ids do
			table.insert(optionIds, option_id)
		end
		v2.optionIds = optionIds
	end

	return v2
end

function CustomFormAnswerData:jsonDecode()
	local customFormAnswerData = CustomFormAnswerData.new()

	if self.field_id ~= nil then
		customFormAnswerData.field_id = self.field_id
	end

	if self.fieldId ~= nil then
		customFormAnswerData.field_id = self.fieldId
	end

	if self.option_ids ~= nil then
		local option_ids = {}
		for _, option_id in self.option_ids do
			table.insert(option_ids, option_id)
		end

		customFormAnswerData.option_ids = option_ids
	end

	if self.optionIds ~= nil then
		local option_ids = {}
		for _, optionId in self.optionIds do
			table.insert(option_ids, optionId)
		end

		customFormAnswerData.option_ids = option_ids
	end

	return customFormAnswerData
end

CustomFormAnswerData.descriptor = {
	name = "CustomFormAnswerData",
	fullName = "roblox.apppageplatform.shared.v1beta1.CustomFormAnswerData",
}

v.CustomFormAnswerData = CustomFormAnswerData

typeRegistry.default:register(v.CustomFormAnswerData)

local CustomFormResultsData = {}
CustomFormResultsData.__index = CustomFormResultsData

function CustomFormResultsData.new(p)
	return setmetatable({
		total_responses = if p == nil or p.total_responses == nil then 0 else p.total_responses,
		field_results = if p == nil or p.field_results == nil then {} else p.field_results,
	}, CustomFormResultsData)
end

function CustomFormResultsData:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.total_responses ~= nil and self.total_responses ~= 0 then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.total_responses)
	end

	if self.field_results ~= nil and #self.field_results > 0 then
		for _, field_result in self.field_results do
			local buf = field_result:encode()
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function CustomFormResultsData.decode(buf: buffer)
	local customFormResultsData = CustomFormResultsData.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local total_responses
				total_responses, v2 = proto.readVarIntI64(buf, v2)
				customFormResultsData.total_responses = total_responses
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				table.insert(customFormResultsData.field_results, v.CustomFormFieldResultData.decode(buf2))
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

	return customFormResultsData
end

function CustomFormResultsData:jsonEncode()
	local v2 = {}

	if self.total_responses ~= nil and self.total_responses ~= 0 then
		v2.totalResponses = self.total_responses
	end

	if self.field_results ~= nil and #self.field_results > 0 then
		local fieldResults = {}
		for _, field_result in self.field_results do
			table.insert(fieldResults, field_result:jsonEncode())
		end
		v2.fieldResults = fieldResults
	end

	return v2
end

function CustomFormResultsData:jsonDecode()
	local customFormResultsData = CustomFormResultsData.new()

	if self.total_responses ~= nil then
		customFormResultsData.total_responses = self.total_responses
	end

	if self.totalResponses ~= nil then
		customFormResultsData.total_responses = self.totalResponses
	end

	if self.field_results ~= nil then
		local field_results = {}
		for _, field_result in self.field_results do
			table.insert(field_results, v.CustomFormFieldResultData.jsonDecode(field_result))
		end

		customFormResultsData.field_results = field_results
	end

	if self.fieldResults ~= nil then
		local field_results = {}
		for _, fieldResult in self.fieldResults do
			table.insert(field_results, v.CustomFormFieldResultData.jsonDecode(fieldResult))
		end

		customFormResultsData.field_results = field_results
	end

	return customFormResultsData
end

CustomFormResultsData.descriptor = {
	name = "CustomFormResultsData",
	fullName = "roblox.apppageplatform.shared.v1beta1.CustomFormResultsData",
}

v.CustomFormResultsData = CustomFormResultsData

typeRegistry.default:register(v.CustomFormResultsData)

local CustomFormFieldResultData = {}
CustomFormFieldResultData.__index = CustomFormFieldResultData

function CustomFormFieldResultData.new(p)
	return setmetatable({
		field_id = (p == nil or p.field_id == nil) and "" or p.field_id,
		option_results = if p == nil or p.option_results == nil then {} else p.option_results,
	}, CustomFormFieldResultData)
end

function CustomFormFieldResultData:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.field_id ~= nil and self.field_id ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.field_id)
	end

	if self.option_results ~= nil and #self.option_results > 0 then
		for _, option_result in self.option_results do
			local buf = option_result:encode()
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function CustomFormFieldResultData.decode(buf: buffer)
	local customFormFieldResultData = CustomFormFieldResultData.new()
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
				customFormFieldResultData.field_id = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				table.insert(customFormFieldResultData.option_results, v.CustomFormOptionResultData.decode(buf2))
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

	return customFormFieldResultData
end

function CustomFormFieldResultData:jsonEncode()
	local v2 = {}

	if self.field_id ~= nil and self.field_id ~= "" then
		v2.fieldId = self.field_id
	end

	if self.option_results ~= nil and #self.option_results > 0 then
		local optionResults = {}
		for _, option_result in self.option_results do
			table.insert(optionResults, option_result:jsonEncode())
		end
		v2.optionResults = optionResults
	end

	return v2
end

function CustomFormFieldResultData:jsonDecode()
	local customFormFieldResultData = CustomFormFieldResultData.new()

	if self.field_id ~= nil then
		customFormFieldResultData.field_id = self.field_id
	end

	if self.fieldId ~= nil then
		customFormFieldResultData.field_id = self.fieldId
	end

	if self.option_results ~= nil then
		local option_results = {}
		for _, option_result in self.option_results do
			table.insert(option_results, v.CustomFormOptionResultData.jsonDecode(option_result))
		end

		customFormFieldResultData.option_results = option_results
	end

	if self.optionResults ~= nil then
		local option_results = {}
		for _, optionResult in self.optionResults do
			table.insert(option_results, v.CustomFormOptionResultData.jsonDecode(optionResult))
		end

		customFormFieldResultData.option_results = option_results
	end

	return customFormFieldResultData
end

CustomFormFieldResultData.descriptor = {
	name = "CustomFormFieldResultData",
	fullName = "roblox.apppageplatform.shared.v1beta1.CustomFormFieldResultData",
}

v.CustomFormFieldResultData = CustomFormFieldResultData

typeRegistry.default:register(v.CustomFormFieldResultData)

local CustomFormOptionResultData = {}
CustomFormOptionResultData.__index = CustomFormOptionResultData

function CustomFormOptionResultData.new(data)
	return setmetatable({
		option_id = (data == nil or data.option_id == nil) and "" or data.option_id,
		vote_count = if data == nil or data.vote_count == nil then 0 else data.vote_count,
		percentage = if data == nil or data.percentage == nil then 0 else data.percentage,
	}, CustomFormOptionResultData)
end

function CustomFormOptionResultData:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.option_id ~= nil and self.option_id ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.option_id)
	end

	if self.vote_count ~= nil and self.vote_count ~= 0 then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.vote_count)
	end

	if self.percentage ~= nil and self.percentage ~= 0 then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.percentage)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function CustomFormOptionResultData.decode(buf: buffer)
	local customFormOptionResultData = CustomFormOptionResultData.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 2 then
				local vote_count
				vote_count, v2 = proto.readVarIntI64(buf, v2)
				customFormOptionResultData.vote_count = vote_count
			elseif tag == 3 then
				local percentage
				percentage, v2 = proto.readVarIntI32(buf, v2)
				customFormOptionResultData.percentage = percentage
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				customFormOptionResultData.option_id = buffer.tostring(buf2)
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

	return customFormOptionResultData
end

function CustomFormOptionResultData:jsonEncode()
	local v2 = {}

	if self.option_id ~= nil and self.option_id ~= "" then
		v2.optionId = self.option_id
	end

	if self.vote_count ~= nil and self.vote_count ~= 0 then
		v2.voteCount = self.vote_count
	end

	if self.percentage ~= nil and self.percentage ~= 0 then
		v2.percentage = self.percentage
	end

	return v2
end

function CustomFormOptionResultData:jsonDecode()
	local customFormOptionResultData = CustomFormOptionResultData.new()

	if self.option_id ~= nil then
		customFormOptionResultData.option_id = self.option_id
	end

	if self.optionId ~= nil then
		customFormOptionResultData.option_id = self.optionId
	end

	if self.vote_count ~= nil then
		customFormOptionResultData.vote_count = self.vote_count
	end

	if self.voteCount ~= nil then
		customFormOptionResultData.vote_count = self.voteCount
	end

	if self.percentage ~= nil then
		customFormOptionResultData.percentage = self.percentage
	end

	return customFormOptionResultData
end

CustomFormOptionResultData.descriptor = {
	name = "CustomFormOptionResultData",
	fullName = "roblox.apppageplatform.shared.v1beta1.CustomFormOptionResultData",
}

v.CustomFormOptionResultData = CustomFormOptionResultData

typeRegistry.default:register(v.CustomFormOptionResultData)

v.CustomFormFieldType = {
	fromNumber = function(value: number): string?
		if value == 0 then
			return "CUSTOM_FORM_FIELD_TYPE_INVALID"
		elseif value == 1 then
			return "CUSTOM_FORM_FIELD_TYPE_RADIO"
		elseif value == 2 then
			return "CUSTOM_FORM_FIELD_TYPE_CHECKBOX"
		end
		return nil
	end,

	toNumber = function(field_type)
		if field_type == "CUSTOM_FORM_FIELD_TYPE_INVALID" then
			return 0
		elseif field_type == "CUSTOM_FORM_FIELD_TYPE_RADIO" then
			return 1
		elseif field_type == "CUSTOM_FORM_FIELD_TYPE_CHECKBOX" then
			return 2
		end
		return field_type
	end,

	fromName = function(kind: string): string?
		if kind == "CUSTOM_FORM_FIELD_TYPE_INVALID" then
			return "CUSTOM_FORM_FIELD_TYPE_INVALID"
		elseif kind == "CUSTOM_FORM_FIELD_TYPE_RADIO" then
			return "CUSTOM_FORM_FIELD_TYPE_RADIO"
		elseif kind == "CUSTOM_FORM_FIELD_TYPE_CHECKBOX" then
			return "CUSTOM_FORM_FIELD_TYPE_CHECKBOX"
		end
		return nil
	end,
}

return {
	CustomFormData = v.CustomFormData,
	CustomFormDefinitionData = v.CustomFormDefinitionData,
	CustomFormSectionData = v.CustomFormSectionData,
	CustomFormFieldData = v.CustomFormFieldData,
	CustomFormOptionData = v.CustomFormOptionData,
	CustomFormResponseData = v.CustomFormResponseData,
	CustomFormAnswerData = v.CustomFormAnswerData,
	CustomFormResultsData = v.CustomFormResultsData,
	CustomFormFieldResultData = v.CustomFormFieldResultData,
	CustomFormOptionResultData = v.CustomFormOptionResultData,
	CustomFormFieldType = v.CustomFormFieldType,
}