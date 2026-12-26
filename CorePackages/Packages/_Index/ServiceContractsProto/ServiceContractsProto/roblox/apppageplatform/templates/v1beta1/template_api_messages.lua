local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local client_capabilities = require(script.Parent.Parent.Parent.shared.v1beta1.client_capabilities)

local display_location = require(script.Parent.Parent.Parent.shared.v1beta1.display_location)

local template_entry = require(script.Parent.Parent.Parent.shared.v1beta1.template_entry)

local DisplayLocationTemplateMapping = {}
DisplayLocationTemplateMapping.__index = DisplayLocationTemplateMapping

function DisplayLocationTemplateMapping.new(p)
	return setmetatable({
		display_location = if p == nil or p.display_location == nil
			then assert(display_location.DisplayLocation.fromNumber(0), "Enum has no 0 default")
			else p.display_location,
		roblox_component_to_template_id =
			if p == nil or p.roblox_component_to_template_id == nil then {} else p.roblox_component_to_template_id,
	}, DisplayLocationTemplateMapping)
end

function DisplayLocationTemplateMapping:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if
		self.display_location ~= nil
		and (
			self.display_location ~= nil and self.display_location ~= 0
			or self.display_location ~= display_location.DisplayLocation.fromNumber(0)
		)
	then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(
			source,
			v2,
			display_location.DisplayLocation.toNumber(self.display_location)
		)
	end

	if self.roblox_component_to_template_id ~= nil and next(self.roblox_component_to_template_id) ~= nil then
		for k, v3 in self.roblox_component_to_template_id do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, v3)
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function DisplayLocationTemplateMapping.decode(buf: buffer)
	local displayLocationTemplateMapping = DisplayLocationTemplateMapping.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				displayLocationTemplateMapping.display_location = display_location.DisplayLocation.fromNumber(varIntI32)
					or varIntI32
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.DisplayLocationTemplateMapping_RobloxComponentToTemplateIdEntry.decode(buf2)

				displayLocationTemplateMapping.roblox_component_to_template_id[decoded.key or ""] = decoded.value or ""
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

	return displayLocationTemplateMapping
end

function DisplayLocationTemplateMapping:jsonEncode()
	local v2 = {}

	if
		self.display_location ~= nil
		and (
			self.display_location ~= nil and self.display_location ~= 0
			or self.display_location ~= display_location.DisplayLocation.fromNumber(0)
		)
	then
		if typeof(self.display_location) == "number" then
			v2.displayLocation = self.display_location
		else
			v2.displayLocation = display_location.DisplayLocation.toNumber(self.display_location)
		end
	end

	if self.roblox_component_to_template_id ~= nil and next(self.roblox_component_to_template_id) ~= nil then
		local robloxComponentToTemplateId = {}
		for k, v3 in self.roblox_component_to_template_id do
			robloxComponentToTemplateId[k] = v3
		end
		v2.robloxComponentToTemplateId = robloxComponentToTemplateId
	end

	return v2
end

function DisplayLocationTemplateMapping:jsonDecode()
	local displayLocationTemplateMapping = DisplayLocationTemplateMapping.new()

	if self.display_location ~= nil then
		if typeof(self.display_location) == "number" then
			displayLocationTemplateMapping.display_location = display_location.DisplayLocation.fromNumber(
				self.display_location
			) or self.display_location
		else
			displayLocationTemplateMapping.display_location = display_location.DisplayLocation.fromName(
				self.display_location
			) or self.display_location
		end
	end

	if self.displayLocation ~= nil then
		if typeof(self.displayLocation) == "number" then
			displayLocationTemplateMapping.display_location = display_location.DisplayLocation.fromNumber(
				self.displayLocation
			) or self.displayLocation
		else
			displayLocationTemplateMapping.display_location = display_location.DisplayLocation.fromName(
				self.displayLocation
			) or self.displayLocation
		end
	end

	if self.roblox_component_to_template_id ~= nil then
		local roblox_component_to_template_id = {}
		for k, v2 in self.roblox_component_to_template_id do
			roblox_component_to_template_id[k] = v2
		end

		displayLocationTemplateMapping.roblox_component_to_template_id = roblox_component_to_template_id
	end

	if self.robloxComponentToTemplateId ~= nil then
		local roblox_component_to_template_id = {}
		for k, v2 in self.robloxComponentToTemplateId do
			roblox_component_to_template_id[k] = v2
		end

		displayLocationTemplateMapping.roblox_component_to_template_id = roblox_component_to_template_id
	end

	return displayLocationTemplateMapping
end

DisplayLocationTemplateMapping.descriptor = {
	name = "DisplayLocationTemplateMapping",
	fullName = "roblox.apppageplatform.templates.v1beta1.DisplayLocationTemplateMapping",
}

v.DisplayLocationTemplateMapping = DisplayLocationTemplateMapping

typeRegistry.default:register(v.DisplayLocationTemplateMapping)

local DisplayLocationTemplateMapping_RobloxComponentToTemplateIdEntry = {}
DisplayLocationTemplateMapping_RobloxComponentToTemplateIdEntry.__index = DisplayLocationTemplateMapping_RobloxComponentToTemplateIdEntry

function DisplayLocationTemplateMapping_RobloxComponentToTemplateIdEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, DisplayLocationTemplateMapping_RobloxComponentToTemplateIdEntry)
end

function DisplayLocationTemplateMapping_RobloxComponentToTemplateIdEntry:encode(): buffer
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

function DisplayLocationTemplateMapping_RobloxComponentToTemplateIdEntry.decode(buf: buffer)
	local displayLocationTemplateMapping_RobloxComponentToTemplateIdEntry = DisplayLocationTemplateMapping_RobloxComponentToTemplateIdEntry.new()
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
				displayLocationTemplateMapping_RobloxComponentToTemplateIdEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				displayLocationTemplateMapping_RobloxComponentToTemplateIdEntry.value = buffer.tostring(buf2)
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

	return displayLocationTemplateMapping_RobloxComponentToTemplateIdEntry
end

function DisplayLocationTemplateMapping_RobloxComponentToTemplateIdEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function DisplayLocationTemplateMapping_RobloxComponentToTemplateIdEntry:jsonDecode()
	local displayLocationTemplateMapping_RobloxComponentToTemplateIdEntry = DisplayLocationTemplateMapping_RobloxComponentToTemplateIdEntry.new()

	if self.key ~= nil then
		displayLocationTemplateMapping_RobloxComponentToTemplateIdEntry.key = self.key
	end

	if self.value ~= nil then
		displayLocationTemplateMapping_RobloxComponentToTemplateIdEntry.value = self.value
	end

	return displayLocationTemplateMapping_RobloxComponentToTemplateIdEntry
end

DisplayLocationTemplateMapping_RobloxComponentToTemplateIdEntry.descriptor = {
	name = "DisplayLocationTemplateMapping_RobloxComponentToTemplateIdEntry",
	fullName = "roblox.apppageplatform.templates.v1beta1.RobloxComponentToTemplateIdEntry",
}

v.DisplayLocationTemplateMapping_RobloxComponentToTemplateIdEntry = DisplayLocationTemplateMapping_RobloxComponentToTemplateIdEntry

typeRegistry.default:register(v.DisplayLocationTemplateMapping_RobloxComponentToTemplateIdEntry)

local GetTemplatesRequest = {}
GetTemplatesRequest.__index = GetTemplatesRequest

function GetTemplatesRequest.new(data)
	return setmetatable({
		display_locations = if data == nil or data.display_locations == nil then {} else data.display_locations,
		client_capabilities = if data == nil or data.client_capabilities == nil then nil else data.client_capabilities,
		cached_component_mappings =
			if data == nil or data.cached_component_mappings == nil then {} else data.cached_component_mappings,
		locale = (data == nil or data.locale == nil) and "" or data.locale,
	}, GetTemplatesRequest)
end

function GetTemplatesRequest:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.display_locations ~= nil and #self.display_locations > 0 then
		for _, display_location2 in self.display_locations do
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)
			source, v2 = proto.writeVarInt(
				source,
				v2,
				display_location.DisplayLocation.toNumber(display_location2)
			)
		end
	end

	if self.client_capabilities ~= nil then
		local buf = self.client_capabilities:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.cached_component_mappings ~= nil and #self.cached_component_mappings > 0 then
		for _, cached_component_mapping in self.cached_component_mappings do
			local buf = cached_component_mapping:encode()
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	if self.locale ~= nil and self.locale ~= "" then
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.locale)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function GetTemplatesRequest.decode(buf: buffer)
	local getTemplatesRequest = GetTemplatesRequest.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				table.insert(
					getTemplatesRequest.display_locations,
					display_location.DisplayLocation.fromNumber(varIntI32) or varIntI32
				)
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getTemplatesRequest.client_capabilities = client_capabilities.ClientCapabilities.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				table.insert(
					getTemplatesRequest.cached_component_mappings,
					v.DisplayLocationTemplateMapping.decode(buf2)
				)
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getTemplatesRequest.locale = buffer.tostring(buf2)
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

	return getTemplatesRequest
end

function GetTemplatesRequest:jsonEncode()
	local v2 = {}

	if self.display_locations ~= nil and #self.display_locations > 0 then
		local displayLocations = {}
		for _, display_location2 in self.display_locations do
			table.insert(
				displayLocations,
				if typeof(display_location2) == "number" then display_location2 else display_location.DisplayLocation.toNumber(
					display_location2
				)
			)
		end

		v2.displayLocations = displayLocations
	end

	if self.client_capabilities ~= nil then
		v2.clientCapabilities = self.client_capabilities:jsonEncode()
	end

	if self.cached_component_mappings ~= nil and #self.cached_component_mappings > 0 then
		local cachedComponentMappings = {}
		for _, cached_component_mapping in self.cached_component_mappings do
			table.insert(cachedComponentMappings, cached_component_mapping:jsonEncode())
		end
		v2.cachedComponentMappings = cachedComponentMappings
	end

	if self.locale ~= nil and self.locale ~= "" then
		v2.locale = self.locale
	end

	return v2
end

function GetTemplatesRequest:jsonDecode()
	local getTemplatesRequest = GetTemplatesRequest.new()

	if self.display_locations ~= nil then
		local display_locations = {}
		for _, display_location2 in self.display_locations do
			table.insert(
				display_locations,
				if typeof(display_location2) == "number" then display_location.DisplayLocation.fromNumber(display_location2) or display_location2 else display_location.DisplayLocation.fromName(
					display_location2
				) or display_location2
			)
		end

		getTemplatesRequest.display_locations = display_locations
	end

	if self.displayLocations ~= nil then
		local display_locations = {}
		for _, displayLocation in self.displayLocations do
			table.insert(
				display_locations,
				if typeof(displayLocation) == "number" then display_location.DisplayLocation.fromNumber(displayLocation) or displayLocation else display_location.DisplayLocation.fromName(
					displayLocation
				) or displayLocation
			)
		end

		getTemplatesRequest.display_locations = display_locations
	end

	if self.client_capabilities ~= nil then
		getTemplatesRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.client_capabilities
		)
	end

	if self.clientCapabilities ~= nil then
		getTemplatesRequest.client_capabilities = client_capabilities.ClientCapabilities.jsonDecode(
			self.clientCapabilities
		)
	end

	if self.cached_component_mappings ~= nil then
		local cached_component_mappings = {}
		for _, cached_component_mapping in self.cached_component_mappings do
			table.insert(
				cached_component_mappings,
				v.DisplayLocationTemplateMapping.jsonDecode(cached_component_mapping)
			)
		end

		getTemplatesRequest.cached_component_mappings = cached_component_mappings
	end

	if self.cachedComponentMappings ~= nil then
		local cached_component_mappings = {}
		for _, cachedComponentMapping in self.cachedComponentMappings do
			table.insert(cached_component_mappings, v.DisplayLocationTemplateMapping.jsonDecode(cachedComponentMapping))
		end

		getTemplatesRequest.cached_component_mappings = cached_component_mappings
	end

	if self.locale ~= nil then
		getTemplatesRequest.locale = self.locale
	end

	return getTemplatesRequest
end

GetTemplatesRequest.descriptor = {
	name = "GetTemplatesRequest",
	fullName = "roblox.apppageplatform.templates.v1beta1.GetTemplatesRequest",
}

v.GetTemplatesRequest = GetTemplatesRequest

typeRegistry.default:register(v.GetTemplatesRequest)

local GetTemplatesResponse = {}
GetTemplatesResponse.__index = GetTemplatesResponse

function GetTemplatesResponse.new(data)
	return setmetatable({
		templates = if data == nil or data.templates == nil then {} else data.templates,
		component_mappings = if data == nil or data.component_mappings == nil then {} else data.component_mappings,
		valid_cached_component_mappings = if data == nil or data.valid_cached_component_mappings == nil
			then {}
			else data.valid_cached_component_mappings,
		localized_literals = if data == nil or data.localized_literals == nil then {} else data.localized_literals,
	}, GetTemplatesResponse)
end

function GetTemplatesResponse:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.templates ~= nil and next(self.templates) ~= nil then
		for k, template in self.templates do
			local buf = buffer.create(0)

			local v3, v4 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeString(v3, v4, k)
			local templateBuf = template:encode()
			v3, v4 = proto.writeTag(v3, v4, 2, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeBuffer(v3, v4, templateBuf, buffer.len(templateBuf))
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v3, v4)
		end
	end

	if self.component_mappings ~= nil and #self.component_mappings > 0 then
		for _, component_mapping in self.component_mappings do
			local buf = component_mapping:encode()
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	if self.valid_cached_component_mappings ~= nil and #self.valid_cached_component_mappings > 0 then
		for _, valid_cached_component_mapping in self.valid_cached_component_mappings do
			local buf = valid_cached_component_mapping:encode()
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	if self.localized_literals ~= nil and next(self.localized_literals) ~= nil then
		for k, localized_literal in self.localized_literals do
			local buf = buffer.create(0)

			local v3, v4 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeString(v3, v4, k)
			v3, v4 = proto.writeTag(v3, v4, 2, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeString(v3, v4, localized_literal)
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v3, v4)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function GetTemplatesResponse.decode(buf: buffer)
	local getTemplatesResponse = GetTemplatesResponse.new()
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

				local decoded = v.GetTemplatesResponse_TemplatesEntry.decode(buf2)

				local templateEntry = template_entry.TemplateEntry.new()

				getTemplatesResponse.templates[decoded.key or ""] = decoded.value or templateEntry
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				table.insert(getTemplatesResponse.component_mappings, v.DisplayLocationTemplateMapping.decode(buf2))
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				table.insert(
					getTemplatesResponse.valid_cached_component_mappings,
					v.DisplayLocationTemplateMapping.decode(buf2)
				)
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.GetTemplatesResponse_LocalizedLiteralsEntry.decode(buf2)

				getTemplatesResponse.localized_literals[decoded.key or ""] = decoded.value or ""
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

	return getTemplatesResponse
end

function GetTemplatesResponse:jsonEncode()
	local v2 = {}

	if self.templates ~= nil and next(self.templates) ~= nil then
		local templates = {}
		for k, template in self.templates do
			templates[k] = template:jsonEncode()
		end
		v2.templates = templates
	end

	if self.component_mappings ~= nil and #self.component_mappings > 0 then
		local componentMappings = {}
		for _, component_mapping in self.component_mappings do
			table.insert(componentMappings, component_mapping:jsonEncode())
		end
		v2.componentMappings = componentMappings
	end

	if self.valid_cached_component_mappings ~= nil and #self.valid_cached_component_mappings > 0 then
		local validCachedComponentMappings = {}
		for _, valid_cached_component_mapping in self.valid_cached_component_mappings do
			table.insert(validCachedComponentMappings, valid_cached_component_mapping:jsonEncode())
		end
		v2.validCachedComponentMappings = validCachedComponentMappings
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

function GetTemplatesResponse:jsonDecode()
	local getTemplatesResponse = GetTemplatesResponse.new()

	if self.templates ~= nil then
		local templates = {}
		for k, template in self.templates do
			templates[k] = template_entry.TemplateEntry.jsonDecode(template)
		end

		getTemplatesResponse.templates = templates
	end

	if self.component_mappings ~= nil then
		local component_mappings = {}
		for _, component_mapping in self.component_mappings do
			table.insert(component_mappings, v.DisplayLocationTemplateMapping.jsonDecode(component_mapping))
		end

		getTemplatesResponse.component_mappings = component_mappings
	end

	if self.componentMappings ~= nil then
		local component_mappings = {}
		for _, componentMapping in self.componentMappings do
			table.insert(component_mappings, v.DisplayLocationTemplateMapping.jsonDecode(componentMapping))
		end

		getTemplatesResponse.component_mappings = component_mappings
	end

	if self.valid_cached_component_mappings ~= nil then
		local valid_cached_component_mappings = {}
		for _, valid_cached_component_mapping in self.valid_cached_component_mappings do
			table.insert(
				valid_cached_component_mappings,
				v.DisplayLocationTemplateMapping.jsonDecode(valid_cached_component_mapping)
			)
		end

		getTemplatesResponse.valid_cached_component_mappings = valid_cached_component_mappings
	end

	if self.validCachedComponentMappings ~= nil then
		local valid_cached_component_mappings = {}
		for _, validCachedComponentMapping in self.validCachedComponentMappings do
			table.insert(
				valid_cached_component_mappings,
				v.DisplayLocationTemplateMapping.jsonDecode(validCachedComponentMapping)
			)
		end

		getTemplatesResponse.valid_cached_component_mappings = valid_cached_component_mappings
	end

	if self.localized_literals ~= nil then
		local localized_literals = {}
		for k, localized_literal in self.localized_literals do
			localized_literals[k] = localized_literal
		end

		getTemplatesResponse.localized_literals = localized_literals
	end

	if self.localizedLiterals ~= nil then
		local localized_literals = {}
		for k, localizedLiteral in self.localizedLiterals do
			localized_literals[k] = localizedLiteral
		end

		getTemplatesResponse.localized_literals = localized_literals
	end

	return getTemplatesResponse
end

GetTemplatesResponse.descriptor = {
	name = "GetTemplatesResponse",
	fullName = "roblox.apppageplatform.templates.v1beta1.GetTemplatesResponse",
}

v.GetTemplatesResponse = GetTemplatesResponse

typeRegistry.default:register(v.GetTemplatesResponse)

local GetTemplatesResponse_TemplatesEntry = {}
GetTemplatesResponse_TemplatesEntry.__index = GetTemplatesResponse_TemplatesEntry

function GetTemplatesResponse_TemplatesEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, GetTemplatesResponse_TemplatesEntry)
end

function GetTemplatesResponse_TemplatesEntry:encode(): buffer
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

function GetTemplatesResponse_TemplatesEntry.decode(buf: buffer)
	local getTemplatesResponse_TemplatesEntry = GetTemplatesResponse_TemplatesEntry.new()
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
				getTemplatesResponse_TemplatesEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getTemplatesResponse_TemplatesEntry.value = template_entry.TemplateEntry.decode(buf2)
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

	return getTemplatesResponse_TemplatesEntry
end

function GetTemplatesResponse_TemplatesEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function GetTemplatesResponse_TemplatesEntry:jsonDecode()
	local getTemplatesResponse_TemplatesEntry = GetTemplatesResponse_TemplatesEntry.new()

	if self.key ~= nil then
		getTemplatesResponse_TemplatesEntry.key = self.key
	end

	if self.value ~= nil then
		getTemplatesResponse_TemplatesEntry.value = template_entry.TemplateEntry.jsonDecode(self.value)
	end

	return getTemplatesResponse_TemplatesEntry
end

GetTemplatesResponse_TemplatesEntry.descriptor = {
	name = "GetTemplatesResponse_TemplatesEntry",
	fullName = "roblox.apppageplatform.templates.v1beta1.TemplatesEntry",
}

v.GetTemplatesResponse_TemplatesEntry = GetTemplatesResponse_TemplatesEntry

typeRegistry.default:register(v.GetTemplatesResponse_TemplatesEntry)

local GetTemplatesResponse_LocalizedLiteralsEntry = {}
GetTemplatesResponse_LocalizedLiteralsEntry.__index = GetTemplatesResponse_LocalizedLiteralsEntry

function GetTemplatesResponse_LocalizedLiteralsEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = (p == nil or p.value == nil) and "" or p.value,
	}, GetTemplatesResponse_LocalizedLiteralsEntry)
end

function GetTemplatesResponse_LocalizedLiteralsEntry:encode(): buffer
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

function GetTemplatesResponse_LocalizedLiteralsEntry.decode(buf: buffer)
	local getTemplatesResponse_LocalizedLiteralsEntry = GetTemplatesResponse_LocalizedLiteralsEntry.new()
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
				getTemplatesResponse_LocalizedLiteralsEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				getTemplatesResponse_LocalizedLiteralsEntry.value = buffer.tostring(buf2)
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

	return getTemplatesResponse_LocalizedLiteralsEntry
end

function GetTemplatesResponse_LocalizedLiteralsEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil and self.value ~= "" then
		v2.value = self.value
	end

	return v2
end

function GetTemplatesResponse_LocalizedLiteralsEntry:jsonDecode()
	local getTemplatesResponse_LocalizedLiteralsEntry = GetTemplatesResponse_LocalizedLiteralsEntry.new()

	if self.key ~= nil then
		getTemplatesResponse_LocalizedLiteralsEntry.key = self.key
	end

	if self.value ~= nil then
		getTemplatesResponse_LocalizedLiteralsEntry.value = self.value
	end

	return getTemplatesResponse_LocalizedLiteralsEntry
end

GetTemplatesResponse_LocalizedLiteralsEntry.descriptor = {
	name = "GetTemplatesResponse_LocalizedLiteralsEntry",
	fullName = "roblox.apppageplatform.templates.v1beta1.LocalizedLiteralsEntry",
}

v.GetTemplatesResponse_LocalizedLiteralsEntry = GetTemplatesResponse_LocalizedLiteralsEntry

typeRegistry.default:register(v.GetTemplatesResponse_LocalizedLiteralsEntry)

return {
	DisplayLocationTemplateMapping = v.DisplayLocationTemplateMapping,
	GetTemplatesRequest = v.GetTemplatesRequest,
	GetTemplatesResponse = v.GetTemplatesResponse,
}