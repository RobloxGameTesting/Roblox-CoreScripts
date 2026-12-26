local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local client_capabilities = require(script.Parent.Parent.Parent.shared.v1beta1.client_capabilities)

local hydration_content = require(script.Parent.Parent.Parent.shared.v1beta1.hydration_content)

local page_entry_content = require(script.Parent.Parent.Parent.shared.v1beta1.page_entry_content)

local template_entry = require(script.Parent.Parent.Parent.shared.v1beta1.template_entry)

local CustomPrompt = {}
CustomPrompt.__index = CustomPrompt

function CustomPrompt.new(p)
	return setmetatable({
		parameters = if p == nil or p.parameters == nil then {} else p.parameters,
		translations = if p == nil or p.translations == nil then {} else p.translations,
	}, CustomPrompt)
end

function CustomPrompt:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.parameters ~= nil and next(self.parameters) ~= nil then
		for k, parameter in self.parameters do
			local buf = buffer.create(0)

			local v3, v4 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeString(v3, v4, k)
			v3, v4 = proto.writeTag(v3, v4, 2, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeString(v3, v4, parameter)
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v3, v4)
		end
	end

	if self.translations ~= nil and next(self.translations) ~= nil then
		for k, translation in self.translations do
			local buf = buffer.create(0)

			local v3, v4 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeString(v3, v4, k)
			v3, v4 = proto.writeTag(v3, v4, 2, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeString(v3, v4, translation)
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v3, v4)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function CustomPrompt.decode(buf: buffer)
	local customPrompt = CustomPrompt.new()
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

				local decoded = v.CustomPrompt_ParametersEntry.decode(buf2)

				customPrompt.parameters[decoded.key or ""] = decoded.value or ""
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.CustomPrompt_TranslationsEntry.decode(buf2)

				customPrompt.translations[decoded.key or ""] = decoded.value or ""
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

	return customPrompt
end

function CustomPrompt:jsonEncode()
	local v2 = {}

	if self.parameters ~= nil and next(self.parameters) ~= nil then
		local parameters = {}
		for k, parameter in self.parameters do
			parameters[k] = parameter
		end
		v2.parameters = parameters
	end

	if self.translations ~= nil and next(self.translations) ~= nil then
		local translations = {}
		for k, translation in self.translations do
			translations[k] = translation
		end
		v2.translations = translations
	end

	return v2
end

function CustomPrompt:jsonDecode()
	local customPrompt = CustomPrompt.new()

	if self.parameters ~= nil then
		local parameters = {}
		for k, parameter in self.parameters do
			parameters[k] = parameter
		end

		customPrompt.parameters = parameters
	end

	if self.translations ~= nil then
		local translations = {}
		for k, translation in self.translations do
			translations[k] = translation
		end

		customPrompt.translations = translations
	end

	return customPrompt
end

CustomPrompt.descriptor = {
	name = "CustomPrompt",
	fullName = "roblox.apppageplatform.prompts.v1beta1.CustomPrompt",
}

v.CustomPrompt = CustomPrompt

typeRegistry.default:register(v.CustomPrompt)

local CustomPrompt_ParametersEntry = {}
CustomPrompt_ParametersEntry.__index = CustomPrompt_ParametersEntry

function CustomPrompt_ParametersEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, CustomPrompt_ParametersEntry)
end

function CustomPrompt_ParametersEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil and self.value ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.value)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function CustomPrompt_ParametersEntry.decode(buf: buffer)
	local customPrompt_ParametersEntry = CustomPrompt_ParametersEntry.new()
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
				customPrompt_ParametersEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				customPrompt_ParametersEntry.value = buffer.tostring(buf2)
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

	return customPrompt_ParametersEntry
end

function CustomPrompt_ParametersEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function CustomPrompt_ParametersEntry:jsonDecode()
	local customPrompt_ParametersEntry = CustomPrompt_ParametersEntry.new()

	if self.key ~= nil then
		customPrompt_ParametersEntry.key = self.key
	end

	if self.value ~= nil then
		customPrompt_ParametersEntry.value = self.value
	end

	return customPrompt_ParametersEntry
end

CustomPrompt_ParametersEntry.descriptor = {
	name = "CustomPrompt_ParametersEntry",
	fullName = "roblox.apppageplatform.prompts.v1beta1.ParametersEntry",
}

v.CustomPrompt_ParametersEntry = CustomPrompt_ParametersEntry

typeRegistry.default:register(v.CustomPrompt_ParametersEntry)

local CustomPrompt_TranslationsEntry = {}
CustomPrompt_TranslationsEntry.__index = CustomPrompt_TranslationsEntry

function CustomPrompt_TranslationsEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, CustomPrompt_TranslationsEntry)
end

function CustomPrompt_TranslationsEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil and self.value ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.value)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function CustomPrompt_TranslationsEntry.decode(buf: buffer)
	local customPrompt_TranslationsEntry = CustomPrompt_TranslationsEntry.new()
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
				customPrompt_TranslationsEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				customPrompt_TranslationsEntry.value = buffer.tostring(buf2)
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

	return customPrompt_TranslationsEntry
end

function CustomPrompt_TranslationsEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function CustomPrompt_TranslationsEntry:jsonDecode()
	local customPrompt_TranslationsEntry = CustomPrompt_TranslationsEntry.new()

	if self.key ~= nil then
		customPrompt_TranslationsEntry.key = self.key
	end

	if self.value ~= nil then
		customPrompt_TranslationsEntry.value = self.value
	end

	return customPrompt_TranslationsEntry
end

CustomPrompt_TranslationsEntry.descriptor = {
	name = "CustomPrompt_TranslationsEntry",
	fullName = "roblox.apppageplatform.prompts.v1beta1.TranslationsEntry",
}

v.CustomPrompt_TranslationsEntry = CustomPrompt_TranslationsEntry

typeRegistry.default:register(v.CustomPrompt_TranslationsEntry)

local GetEligiblePromptsRequest = {}
GetEligiblePromptsRequest.__index = GetEligiblePromptsRequest

function GetEligiblePromptsRequest.new(data)
	return setmetatable({
		entry_points = if data == nil or data.entry_points == nil then {} else data.entry_points,
		deeplink_detected = data ~= nil and data.deeplink_detected ~= nil and data.deeplink_detected,
		prompt_styles = if data == nil or data.prompt_styles == nil then {} else data.prompt_styles,
		client_attributes = if data == nil or data.client_attributes == nil then {} else data.client_attributes,
		client_capabilities = if data == nil or data.client_capabilities == nil then nil else data.client_capabilities,
	}, GetEligiblePromptsRequest)
end

function GetEligiblePromptsRequest:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.entry_points ~= nil and #self.entry_points > 0 then
		for _, entry_point in self.entry_points do
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, entry_point)
		end
	end

	if self.deeplink_detected then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, if self.deeplink_detected then 1 else 0)
	end

	if self.prompt_styles ~= nil and #self.prompt_styles > 0 then
		for _, prompt_style in self.prompt_styles do
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, prompt_style)
		end
	end

	if self.client_attributes ~= nil and next(self.client_attributes) ~= nil then
		for k, client_attribute in self.client_attributes do
			local buf = buffer.create(0)

			local v3, v4 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeString(v3, v4, k)
			v3, v4 = proto.writeTag(v3, v4, 2, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeString(v3, v4, client_attribute)
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v3, v4)
		end
	end

	if self.client_capabilities ~= nil then
		local buf = self.client_capabilities:encode()
		source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function GetEligiblePromptsRequest.decode(buf: buffer)
	local getEligiblePromptsRequest = GetEligiblePromptsRequest.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 2 then
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)
				getEligiblePromptsRequest.deeplink_detected = varInt ~= 0
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				table.insert(getEligiblePromptsRequest.entry_points, buffer.tostring(buf2))
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				table.insert(getEligiblePromptsRequest.prompt_styles, buffer.tostring(buf2))
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.GetEligiblePromptsRequest_ClientAttributesEntry.decode(buf2)

				getEligiblePromptsRequest.client_attributes[decoded.key or ""] = decoded.value or ""
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getEligiblePromptsRequest.client_capabilities = client_capabilities.ClientCapabilities.decode(buf2)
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

	return getEligiblePromptsRequest
end

function GetEligiblePromptsRequest:jsonEncode()
	local v2 = {}

	if self.entry_points ~= nil and #self.entry_points > 0 then
		local entryPoints = {}
		for _, entry_point in self.entry_points do
			table.insert(entryPoints, entry_point)
		end
		v2.entryPoints = entryPoints
	end

	if self.deeplink_detected then
		v2.deeplinkDetected = self.deeplink_detected
	end

	if self.prompt_styles ~= nil and #self.prompt_styles > 0 then
		local promptStyles = {}
		for _, prompt_style in self.prompt_styles do
			table.insert(promptStyles, prompt_style)
		end
		v2.promptStyles = promptStyles
	end

	if self.client_attributes ~= nil and next(self.client_attributes) ~= nil then
		local clientAttributes = {}
		for k, client_attribute in self.client_attributes do
			clientAttributes[k] = client_attribute
		end
		v2.clientAttributes = clientAttributes
	end

	if self.client_capabilities ~= nil then
		v2.clientCapabilities = self.client_capabilities:jsonEncode()
	end

	return v2
end

function GetEligiblePromptsRequest:jsonDecode()
	local getEligiblePromptsRequest = GetEligiblePromptsRequest.new()

	if self.entry_points ~= nil then
		local entry_points = {}
		for _, entry_point in self.entry_points do
			table.insert(entry_points, entry_point)
		end

		getEligiblePromptsRequest.entry_points = entry_points
	end

	if self.entryPoints ~= nil then
		local entry_points = {}
		for _, entryPoint in self.entryPoints do
			table.insert(entry_points, entryPoint)
		end

		getEligiblePromptsRequest.entry_points = entry_points
	end

	if self.deeplink_detected ~= nil then
		getEligiblePromptsRequest.deeplink_detected = self.deeplink_detected
	end

	if self.deeplinkDetected ~= nil then
		getEligiblePromptsRequest.deeplink_detected = self.deeplinkDetected
	end

	if self.prompt_styles ~= nil then
		local prompt_styles = {}
		for _, prompt_style in self.prompt_styles do
			table.insert(prompt_styles, prompt_style)
		end

		getEligiblePromptsRequest.prompt_styles = prompt_styles
	end

	if self.promptStyles ~= nil then
		local prompt_styles = {}
		for _, promptStyle in self.promptStyles do
			table.insert(prompt_styles, promptStyle)
		end

		getEligiblePromptsRequest.prompt_styles = prompt_styles
	end

	if self.client_attributes ~= nil then
		local client_attributes = {}
		for k, client_attribute in self.client_attributes do
			client_attributes[k] = client_attribute
		end

		getEligiblePromptsRequest.client_attributes = client_attributes
	end

	if self.clientAttributes ~= nil then
		local client_attributes = {}
		for k, clientAttribute in self.clientAttributes do
			client_attributes[k] = clientAttribute
		end

		getEligiblePromptsRequest.client_attributes = client_attributes
	end

	if self.client_capabilities ~= nil then
		getEligiblePromptsRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.client_capabilities
		)
	end

	if self.clientCapabilities ~= nil then
		getEligiblePromptsRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.clientCapabilities
		)
	end

	return getEligiblePromptsRequest
end

GetEligiblePromptsRequest.descriptor = {
	name = "GetEligiblePromptsRequest",
	fullName = "roblox.apppageplatform.prompts.v1beta1.GetEligiblePromptsRequest",
}

v.GetEligiblePromptsRequest = GetEligiblePromptsRequest

typeRegistry.default:register(v.GetEligiblePromptsRequest)

local GetEligiblePromptsRequest_ClientAttributesEntry = {}
GetEligiblePromptsRequest_ClientAttributesEntry.__index = GetEligiblePromptsRequest_ClientAttributesEntry

function GetEligiblePromptsRequest_ClientAttributesEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, GetEligiblePromptsRequest_ClientAttributesEntry)
end

function GetEligiblePromptsRequest_ClientAttributesEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil and self.value ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.value)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function GetEligiblePromptsRequest_ClientAttributesEntry.decode(buf: buffer)
	local getEligiblePromptsRequest_ClientAttributesEntry = GetEligiblePromptsRequest_ClientAttributesEntry.new()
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
				getEligiblePromptsRequest_ClientAttributesEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getEligiblePromptsRequest_ClientAttributesEntry.value = buffer.tostring(buf2)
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

	return getEligiblePromptsRequest_ClientAttributesEntry
end

function GetEligiblePromptsRequest_ClientAttributesEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function GetEligiblePromptsRequest_ClientAttributesEntry:jsonDecode()
	local getEligiblePromptsRequest_ClientAttributesEntry = GetEligiblePromptsRequest_ClientAttributesEntry.new()

	if self.key ~= nil then
		getEligiblePromptsRequest_ClientAttributesEntry.key = self.key
	end

	if self.value ~= nil then
		getEligiblePromptsRequest_ClientAttributesEntry.value = self.value
	end

	return getEligiblePromptsRequest_ClientAttributesEntry
end

GetEligiblePromptsRequest_ClientAttributesEntry.descriptor = {
	name = "GetEligiblePromptsRequest_ClientAttributesEntry",
	fullName = "roblox.apppageplatform.prompts.v1beta1.ClientAttributesEntry",
}

v.GetEligiblePromptsRequest_ClientAttributesEntry = GetEligiblePromptsRequest_ClientAttributesEntry

typeRegistry.default:register(v.GetEligiblePromptsRequest_ClientAttributesEntry)

local GetEligiblePromptsResponse = {}
GetEligiblePromptsResponse.__index = GetEligiblePromptsResponse

function GetEligiblePromptsResponse.new(data)
	return setmetatable({
		page_entries = if data == nil or data.page_entries == nil then {} else data.page_entries,
		hydration_data = if data == nil or data.hydration_data == nil then nil else data.hydration_data,
		templates = if data == nil or data.templates == nil then {} else data.templates,
		custom_prompts = if data == nil or data.custom_prompts == nil then {} else data.custom_prompts,
		localized_literals = if data == nil or data.localized_literals == nil then {} else data.localized_literals,
	}, GetEligiblePromptsResponse)
end

function GetEligiblePromptsResponse:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.page_entries ~= nil and #self.page_entries > 0 then
		for _, page_entry in self.page_entries do
			local buf = page_entry:encode()
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	if self.hydration_data ~= nil then
		local buf = self.hydration_data:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.templates ~= nil and next(self.templates) ~= nil then
		for k, template in self.templates do
			local buf = buffer.create(0)

			local v3, v4 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeString(v3, v4, k)
			local templateBuf = template:encode()
			v3, v4 = proto.writeTag(v3, v4, 2, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeBuffer(v3, v4, templateBuf, buffer.len(templateBuf))
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v3, v4)
		end
	end

	if self.custom_prompts ~= nil and next(self.custom_prompts) ~= nil then
		for k, custom_prompt in self.custom_prompts do
			local buf = buffer.create(0)

			local v3, v4 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeString(v3, v4, k)
			local customPromptBuf = custom_prompt:encode()
			v3, v4 = proto.writeTag(v3, v4, 2, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeBuffer(v3, v4, customPromptBuf, buffer.len(customPromptBuf))
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v3, v4)
		end
	end

	if self.localized_literals ~= nil and next(self.localized_literals) ~= nil then
		for k, localized_literal in self.localized_literals do
			local buf = buffer.create(0)

			local v3, v4 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeString(v3, v4, k)
			v3, v4 = proto.writeTag(v3, v4, 2, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeString(v3, v4, localized_literal)
			source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v3, v4)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function GetEligiblePromptsResponse.decode(buf: buffer)
	local getEligiblePromptsResponse = GetEligiblePromptsResponse.new()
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
				table.insert(
					getEligiblePromptsResponse.page_entries,
					page_entry_content.UniversalPageEntry.decode(buf2)
				)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getEligiblePromptsResponse.hydration_data = hydration_content.HydrationContent.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.GetEligiblePromptsResponse_TemplatesEntry.decode(buf2)

				local templateEntry = template_entry.TemplateEntry.new()

				getEligiblePromptsResponse.templates[decoded.key or ""] = decoded.value or templateEntry
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.GetEligiblePromptsResponse_CustomPromptsEntry.decode(buf2)

				local customPrompt = v.CustomPrompt.new()

				getEligiblePromptsResponse.custom_prompts[decoded.key or ""] = decoded.value or customPrompt
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.GetEligiblePromptsResponse_LocalizedLiteralsEntry.decode(buf2)

				getEligiblePromptsResponse.localized_literals[decoded.key or ""] = decoded.value or ""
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

	return getEligiblePromptsResponse
end

function GetEligiblePromptsResponse:jsonEncode()
	local v2 = {}

	if self.page_entries ~= nil and #self.page_entries > 0 then
		local pageEntries = {}
		for _, page_entry in self.page_entries do
			table.insert(pageEntries, page_entry:jsonEncode())
		end
		v2.pageEntries = pageEntries
	end

	if self.hydration_data ~= nil then
		v2.hydrationData = self.hydration_data:jsonEncode()
	end

	if self.templates ~= nil and next(self.templates) ~= nil then
		local templates = {}
		for k, template in self.templates do
			templates[k] = template:jsonEncode()
		end
		v2.templates = templates
	end

	if self.custom_prompts ~= nil and next(self.custom_prompts) ~= nil then
		local customPrompts = {}
		for k, custom_prompt in self.custom_prompts do
			customPrompts[k] = custom_prompt:jsonEncode()
		end
		v2.customPrompts = customPrompts
	end

	if self.localized_literals ~= nil and next(self.localized_literals) ~= nil then
		local localizedLiterals = {}
		for k, localized_literal in self.localized_literals do
			localizedLiterals[k] = localized_literal
		end
		v2.localizedLiterals = localizedLiterals
	end

	return v2
end

function GetEligiblePromptsResponse:jsonDecode()
	local getEligiblePromptsResponse = GetEligiblePromptsResponse.new()

	if self.page_entries ~= nil then
		local page_entries = {}
		for _, page_entry in self.page_entries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(page_entry)
			)
		end

		getEligiblePromptsResponse.page_entries = page_entries
	end

	if self.pageEntries ~= nil then
		local page_entries = {}
		for _, pageEntry in self.pageEntries do
			table.insert(
				page_entries,
				page_entry_content.UniversalPageEntry.jsonDecode(pageEntry)
			)
		end

		getEligiblePromptsResponse.page_entries = page_entries
	end

	if self.hydration_data ~= nil then
		getEligiblePromptsResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydration_data
		)
	end

	if self.hydrationData ~= nil then
		getEligiblePromptsResponse.hydration_data = hydration_content.HydrationContent.jsonDecode(
			self.hydrationData
		)
	end

	if self.templates ~= nil then
		local templates = {}
		for k, template in self.templates do
			templates[k] = template_entry.TemplateEntry.jsonDecode(template)
		end

		getEligiblePromptsResponse.templates = templates
	end

	if self.custom_prompts ~= nil then
		local custom_prompts = {}
		for k, custom_prompt in self.custom_prompts do
			custom_prompts[k] = v.CustomPrompt.jsonDecode(custom_prompt)
		end

		getEligiblePromptsResponse.custom_prompts = custom_prompts
	end

	if self.customPrompts ~= nil then
		local custom_prompts = {}
		for k, customPrompt in self.customPrompts do
			custom_prompts[k] = v.CustomPrompt.jsonDecode(customPrompt)
		end

		getEligiblePromptsResponse.custom_prompts = custom_prompts
	end

	if self.localized_literals ~= nil then
		local localized_literals = {}
		for k, localized_literal in self.localized_literals do
			localized_literals[k] = localized_literal
		end

		getEligiblePromptsResponse.localized_literals = localized_literals
	end

	if self.localizedLiterals ~= nil then
		local localized_literals = {}
		for k, localizedLiteral in self.localizedLiterals do
			localized_literals[k] = localizedLiteral
		end

		getEligiblePromptsResponse.localized_literals = localized_literals
	end

	return getEligiblePromptsResponse
end

GetEligiblePromptsResponse.descriptor = {
	name = "GetEligiblePromptsResponse",
	fullName = "roblox.apppageplatform.prompts.v1beta1.GetEligiblePromptsResponse",
}

v.GetEligiblePromptsResponse = GetEligiblePromptsResponse

typeRegistry.default:register(v.GetEligiblePromptsResponse)

local GetEligiblePromptsResponse_TemplatesEntry = {}
GetEligiblePromptsResponse_TemplatesEntry.__index = GetEligiblePromptsResponse_TemplatesEntry

function GetEligiblePromptsResponse_TemplatesEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, GetEligiblePromptsResponse_TemplatesEntry)
end

function GetEligiblePromptsResponse_TemplatesEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function GetEligiblePromptsResponse_TemplatesEntry.decode(buf: buffer)
	local getEligiblePromptsResponse_TemplatesEntry = GetEligiblePromptsResponse_TemplatesEntry.new()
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
				getEligiblePromptsResponse_TemplatesEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getEligiblePromptsResponse_TemplatesEntry.value = template_entry.TemplateEntry.decode(buf2)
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

	return getEligiblePromptsResponse_TemplatesEntry
end

function GetEligiblePromptsResponse_TemplatesEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function GetEligiblePromptsResponse_TemplatesEntry:jsonDecode()
	local getEligiblePromptsResponse_TemplatesEntry = GetEligiblePromptsResponse_TemplatesEntry.new()

	if self.key ~= nil then
		getEligiblePromptsResponse_TemplatesEntry.key = self.key
	end

	if self.value ~= nil then
		getEligiblePromptsResponse_TemplatesEntry.value = template_entry.TemplateEntry.jsonDecode(self.value)
	end

	return getEligiblePromptsResponse_TemplatesEntry
end

GetEligiblePromptsResponse_TemplatesEntry.descriptor = {
	name = "GetEligiblePromptsResponse_TemplatesEntry",
	fullName = "roblox.apppageplatform.prompts.v1beta1.TemplatesEntry",
}

v.GetEligiblePromptsResponse_TemplatesEntry = GetEligiblePromptsResponse_TemplatesEntry

typeRegistry.default:register(v.GetEligiblePromptsResponse_TemplatesEntry)

local GetEligiblePromptsResponse_CustomPromptsEntry = {}
GetEligiblePromptsResponse_CustomPromptsEntry.__index = GetEligiblePromptsResponse_CustomPromptsEntry

function GetEligiblePromptsResponse_CustomPromptsEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, GetEligiblePromptsResponse_CustomPromptsEntry)
end

function GetEligiblePromptsResponse_CustomPromptsEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function GetEligiblePromptsResponse_CustomPromptsEntry.decode(buf: buffer)
	local getEligiblePromptsResponse_CustomPromptsEntry = GetEligiblePromptsResponse_CustomPromptsEntry.new()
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
				getEligiblePromptsResponse_CustomPromptsEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getEligiblePromptsResponse_CustomPromptsEntry.value = v.CustomPrompt.decode(buf2)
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

	return getEligiblePromptsResponse_CustomPromptsEntry
end

function GetEligiblePromptsResponse_CustomPromptsEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function GetEligiblePromptsResponse_CustomPromptsEntry:jsonDecode()
	local getEligiblePromptsResponse_CustomPromptsEntry = GetEligiblePromptsResponse_CustomPromptsEntry.new()

	if self.key ~= nil then
		getEligiblePromptsResponse_CustomPromptsEntry.key = self.key
	end

	if self.value ~= nil then
		getEligiblePromptsResponse_CustomPromptsEntry.value = v.CustomPrompt.jsonDecode(self.value)
	end

	return getEligiblePromptsResponse_CustomPromptsEntry
end

GetEligiblePromptsResponse_CustomPromptsEntry.descriptor = {
	name = "GetEligiblePromptsResponse_CustomPromptsEntry",
	fullName = "roblox.apppageplatform.prompts.v1beta1.CustomPromptsEntry",
}

v.GetEligiblePromptsResponse_CustomPromptsEntry = GetEligiblePromptsResponse_CustomPromptsEntry

typeRegistry.default:register(v.GetEligiblePromptsResponse_CustomPromptsEntry)

local GetEligiblePromptsResponse_LocalizedLiteralsEntry = {}
GetEligiblePromptsResponse_LocalizedLiteralsEntry.__index = GetEligiblePromptsResponse_LocalizedLiteralsEntry

function GetEligiblePromptsResponse_LocalizedLiteralsEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, GetEligiblePromptsResponse_LocalizedLiteralsEntry)
end

function GetEligiblePromptsResponse_LocalizedLiteralsEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil and self.value ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.value)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function GetEligiblePromptsResponse_LocalizedLiteralsEntry.decode(buf: buffer)
	local getEligiblePromptsResponse_LocalizedLiteralsEntry = GetEligiblePromptsResponse_LocalizedLiteralsEntry.new()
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
				getEligiblePromptsResponse_LocalizedLiteralsEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getEligiblePromptsResponse_LocalizedLiteralsEntry.value = buffer.tostring(buf2)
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

	return getEligiblePromptsResponse_LocalizedLiteralsEntry
end

function GetEligiblePromptsResponse_LocalizedLiteralsEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function GetEligiblePromptsResponse_LocalizedLiteralsEntry:jsonDecode()
	local getEligiblePromptsResponse_LocalizedLiteralsEntry = GetEligiblePromptsResponse_LocalizedLiteralsEntry.new()

	if self.key ~= nil then
		getEligiblePromptsResponse_LocalizedLiteralsEntry.key = self.key
	end

	if self.value ~= nil then
		getEligiblePromptsResponse_LocalizedLiteralsEntry.value = self.value
	end

	return getEligiblePromptsResponse_LocalizedLiteralsEntry
end

GetEligiblePromptsResponse_LocalizedLiteralsEntry.descriptor = {
	name = "GetEligiblePromptsResponse_LocalizedLiteralsEntry",
	fullName = "roblox.apppageplatform.prompts.v1beta1.LocalizedLiteralsEntry",
}

v.GetEligiblePromptsResponse_LocalizedLiteralsEntry = GetEligiblePromptsResponse_LocalizedLiteralsEntry

typeRegistry.default:register(v.GetEligiblePromptsResponse_LocalizedLiteralsEntry)

return {
	CustomPrompt = v.CustomPrompt,
	GetEligiblePromptsRequest = v.GetEligiblePromptsRequest,
	GetEligiblePromptsResponse = v.GetEligiblePromptsResponse,
}