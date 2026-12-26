local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local actions = require(script.Parent.actions)
local capability = require(script.Parent.capability)
local ui_component_type = require(script.Parent.ui_component_type)

local ClientCapabilities = {}
ClientCapabilities.__index = ClientCapabilities

function ClientCapabilities.new(data)
	return setmetatable({
		enabled_capabilities = if data == nil or data.enabled_capabilities == nil then {} else data.enabled_capabilities,
		proto_version = (data == nil or data.proto_version == nil) and "" or data.proto_version,
		platform = if data == nil or data.platform == nil
			then assert(v.Platform.fromNumber(0), "Enum has no 0 default")
			else data.platform,
		registered_ui_component_types =
			if data == nil or data.registered_ui_component_types == nil then {} else data.registered_ui_component_types,
		registered_action_types =
			if data == nil or data.registered_action_types == nil then {} else data.registered_action_types,
		runtime_flag_values = if data == nil or data.runtime_flag_values == nil then {} else data.runtime_flag_values,
	}, ClientCapabilities)
end

function ClientCapabilities:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.enabled_capabilities ~= nil and #self.enabled_capabilities > 0 then
		for _, enabled_capability in self.enabled_capabilities do
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)
			source, v2 = proto.writeVarInt(
				source,
				v2,
				capability.Capability.toNumber(enabled_capability)
			)
		end
	end

	if self.proto_version ~= nil and self.proto_version ~= "" then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.proto_version)
	end

	if
		self.platform ~= nil
		and (self.platform ~= nil and self.platform ~= 0 or self.platform ~= v.Platform.fromNumber(0))
	then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, v.Platform.toNumber(self.platform))
	end

	if self.registered_ui_component_types ~= nil and #self.registered_ui_component_types > 0 then
		for _, registered_ui_component_type in self.registered_ui_component_types do
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.varint)
			source, v2 = proto.writeVarInt(
				source,
				v2,
				ui_component_type.UiComponentType.toNumber(registered_ui_component_type)
			)
		end
	end

	if self.registered_action_types ~= nil and #self.registered_action_types > 0 then
		for _, registered_action_type in self.registered_action_types do
			source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.varint)
			source, v2 = proto.writeVarInt(
				source,
				v2,
				actions.ActionType.toNumber(registered_action_type)
			)
		end
	end

	if self.runtime_flag_values ~= nil and next(self.runtime_flag_values) ~= nil then
		for k, runtime_flag_value in self.runtime_flag_values do
			local buf = buffer.create(0)

			local v3, v4 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeString(v3, v4, k)
			v3, v4 = proto.writeTag(v3, v4, 2, proto.wireTypes.varint)
			v3, v4 = proto.writeVarInt(v3, v4, if runtime_flag_value then 1 else 0)
			source, v2 = proto.writeTag(source, v2, 7, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v3, v4)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ClientCapabilities.decode(buf: buffer)
	local clientCapabilities = ClientCapabilities.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				table.insert(
					clientCapabilities.enabled_capabilities,
					capability.Capability.fromNumber(varIntI32) or varIntI32
				)
			elseif tag == 3 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				clientCapabilities.platform = v.Platform.fromNumber(varIntI32) or varIntI32
			elseif tag == 4 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				table.insert(
					clientCapabilities.registered_ui_component_types,
					ui_component_type.UiComponentType.fromNumber(varIntI32) or varIntI32
				)
			elseif tag == 5 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				table.insert(
					clientCapabilities.registered_action_types,
					actions.ActionType.fromNumber(varIntI32) or varIntI32
				)
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				clientCapabilities.proto_version = buffer.tostring(buf2)
			elseif tag == 7 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.ClientCapabilities_RuntimeFlagValuesEntry.decode(buf2)

				clientCapabilities.runtime_flag_values[decoded.key or ""] = decoded.value or false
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

	return clientCapabilities
end

function ClientCapabilities:jsonEncode()
	local v2 = {}

	if self.enabled_capabilities ~= nil and #self.enabled_capabilities > 0 then
		local enabledCapabilities = {}
		for _, enabled_capability in self.enabled_capabilities do
			table.insert(
				enabledCapabilities,
				if typeof(enabled_capability) == "number" then enabled_capability else capability.Capability.toNumber(enabled_capability)
			)
		end

		v2.enabledCapabilities = enabledCapabilities
	end

	if self.proto_version ~= nil and self.proto_version ~= "" then
		v2.protoVersion = self.proto_version
	end

	if
		self.platform ~= nil
		and (self.platform ~= nil and self.platform ~= 0 or self.platform ~= v.Platform.fromNumber(0))
	then
		if typeof(self.platform) == "number" then
			v2.platform = self.platform
		else
			v2.platform = v.Platform.toNumber(self.platform)
		end
	end

	if self.registered_ui_component_types ~= nil and #self.registered_ui_component_types > 0 then
		local registeredUiComponentTypes = {}
		for _, registered_ui_component_type in self.registered_ui_component_types do
			table.insert(
				registeredUiComponentTypes,
				if typeof(registered_ui_component_type) == "number" then registered_ui_component_type else ui_component_type.UiComponentType.toNumber(
					registered_ui_component_type
				)
			)
		end

		v2.registeredUiComponentTypes = registeredUiComponentTypes
	end

	if self.registered_action_types ~= nil and #self.registered_action_types > 0 then
		local registeredActionTypes = {}
		for _, registered_action_type in self.registered_action_types do
			table.insert(
				registeredActionTypes,
				if typeof(registered_action_type) == "number" then registered_action_type else actions.ActionType.toNumber(registered_action_type)
			)
		end

		v2.registeredActionTypes = registeredActionTypes
	end

	if self.runtime_flag_values ~= nil and next(self.runtime_flag_values) ~= nil then
		local runtimeFlagValues = {}
		for k, runtime_flag_value in self.runtime_flag_values do
			runtimeFlagValues[k] = runtime_flag_value
		end
		v2.runtimeFlagValues = runtimeFlagValues
	end

	return v2
end

function ClientCapabilities:jsonDecode()
	local clientCapabilities = ClientCapabilities.new()

	if self.enabled_capabilities ~= nil then
		local enabled_capabilities = {}
		for _, enabled_capability in self.enabled_capabilities do
			table.insert(
				enabled_capabilities,
				if typeof(enabled_capability) == "number" then capability.Capability.fromNumber(enabled_capability) or enabled_capability else capability.Capability.fromName(enabled_capability) or enabled_capability
			)
		end

		clientCapabilities.enabled_capabilities = enabled_capabilities
	end

	if self.enabledCapabilities ~= nil then
		local enabled_capabilities = {}
		for _, enabledCapability in self.enabledCapabilities do
			table.insert(
				enabled_capabilities,
				if typeof(enabledCapability) == "number" then capability.Capability.fromNumber(enabledCapability) or enabledCapability else capability.Capability.fromName(enabledCapability) or enabledCapability
			)
		end

		clientCapabilities.enabled_capabilities = enabled_capabilities
	end

	if self.proto_version ~= nil then
		clientCapabilities.proto_version = self.proto_version
	end

	if self.protoVersion ~= nil then
		clientCapabilities.proto_version = self.protoVersion
	end

	if self.platform ~= nil then
		if typeof(self.platform) == "number" then
			clientCapabilities.platform = v.Platform.fromNumber(self.platform) or self.platform
		else
			clientCapabilities.platform = v.Platform.fromName(self.platform) or self.platform
		end
	end

	if self.registered_ui_component_types ~= nil then
		local registered_ui_component_types = {}
		for _, registered_ui_component_type in self.registered_ui_component_types do
			table.insert(
				registered_ui_component_types,
				if typeof(registered_ui_component_type) == "number" then ui_component_type.UiComponentType.fromNumber(registered_ui_component_type) or registered_ui_component_type else ui_component_type.UiComponentType.fromName(
					registered_ui_component_type
				) or registered_ui_component_type
			)
		end

		clientCapabilities.registered_ui_component_types = registered_ui_component_types
	end

	if self.registeredUiComponentTypes ~= nil then
		local registered_ui_component_types = {}
		for _, registeredUiComponentType in self.registeredUiComponentTypes do
			table.insert(
				registered_ui_component_types,
				if typeof(registeredUiComponentType) == "number" then ui_component_type.UiComponentType.fromNumber(registeredUiComponentType) or registeredUiComponentType else ui_component_type.UiComponentType.fromName(
					registeredUiComponentType
				) or registeredUiComponentType
			)
		end

		clientCapabilities.registered_ui_component_types = registered_ui_component_types
	end

	if self.registered_action_types ~= nil then
		local registered_action_types = {}
		for _, registered_action_type in self.registered_action_types do
			table.insert(
				registered_action_types,
				if typeof(registered_action_type) == "number" then actions.ActionType.fromNumber(registered_action_type) or registered_action_type else actions.ActionType.fromName(registered_action_type) or registered_action_type
			)
		end

		clientCapabilities.registered_action_types = registered_action_types
	end

	if self.registeredActionTypes ~= nil then
		local registered_action_types = {}
		for _, registeredActionType in self.registeredActionTypes do
			table.insert(
				registered_action_types,
				if typeof(registeredActionType) == "number" then actions.ActionType.fromNumber(registeredActionType) or registeredActionType else actions.ActionType.fromName(registeredActionType) or registeredActionType
			)
		end

		clientCapabilities.registered_action_types = registered_action_types
	end

	if self.runtime_flag_values ~= nil then
		local runtime_flag_values = {}
		for k, runtime_flag_value in self.runtime_flag_values do
			runtime_flag_values[k] = runtime_flag_value
		end

		clientCapabilities.runtime_flag_values = runtime_flag_values
	end

	if self.runtimeFlagValues ~= nil then
		local runtime_flag_values = {}
		for k, runtimeFlagValue in self.runtimeFlagValues do
			runtime_flag_values[k] = runtimeFlagValue
		end

		clientCapabilities.runtime_flag_values = runtime_flag_values
	end

	return clientCapabilities
end

ClientCapabilities.descriptor = {
	name = "ClientCapabilities",
	fullName = "roblox.apppageplatform.shared.v1beta1.ClientCapabilities",
}

v.ClientCapabilities = ClientCapabilities

typeRegistry.default:register(v.ClientCapabilities)

local ClientCapabilities_RuntimeFlagValuesEntry = {}
ClientCapabilities_RuntimeFlagValuesEntry.__index = ClientCapabilities_RuntimeFlagValuesEntry

function ClientCapabilities_RuntimeFlagValuesEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = p ~= nil and p.value ~= nil and p.value,
	}, ClientCapabilities_RuntimeFlagValuesEntry)
end

function ClientCapabilities_RuntimeFlagValuesEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, if self.value then 1 else 0)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ClientCapabilities_RuntimeFlagValuesEntry.decode(buf: buffer)
	local clientCapabilities_RuntimeFlagValuesEntry = ClientCapabilities_RuntimeFlagValuesEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 2 then
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)
				clientCapabilities_RuntimeFlagValuesEntry.value = varInt ~= 0
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				clientCapabilities_RuntimeFlagValuesEntry.key = buffer.tostring(buf2)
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

	return clientCapabilities_RuntimeFlagValuesEntry
end

function ClientCapabilities_RuntimeFlagValuesEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value then
		v2.value = self.value
	end

	return v2
end

function ClientCapabilities_RuntimeFlagValuesEntry:jsonDecode()
	local clientCapabilities_RuntimeFlagValuesEntry = ClientCapabilities_RuntimeFlagValuesEntry.new()

	if self.key ~= nil then
		clientCapabilities_RuntimeFlagValuesEntry.key = self.key
	end

	if self.value ~= nil then
		clientCapabilities_RuntimeFlagValuesEntry.value = self.value
	end

	return clientCapabilities_RuntimeFlagValuesEntry
end

ClientCapabilities_RuntimeFlagValuesEntry.descriptor = {
	name = "ClientCapabilities_RuntimeFlagValuesEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.RuntimeFlagValuesEntry",
}

v.ClientCapabilities_RuntimeFlagValuesEntry = ClientCapabilities_RuntimeFlagValuesEntry

typeRegistry.default:register(v.ClientCapabilities_RuntimeFlagValuesEntry)

v.Platform = {
	fromNumber = function(value: number): string?
		if value == 0 then
			return "PLATFORM_INVALID"
		elseif value == 1 then
			return "PLATFORM_WEB"
		elseif value == 2 then
			return "PLATFORM_APP"
		end
		return nil
	end,

	toNumber = function(platform)
		if platform == "PLATFORM_INVALID" then
			return 0
		elseif platform == "PLATFORM_WEB" then
			return 1
		elseif platform == "PLATFORM_APP" then
			return 2
		end
		return platform
	end,

	fromName = function(platform: string): string?
		if platform == "PLATFORM_INVALID" then
			return "PLATFORM_INVALID"
		elseif platform == "PLATFORM_WEB" then
			return "PLATFORM_WEB"
		elseif platform == "PLATFORM_APP" then
			return "PLATFORM_APP"
		end
		return nil
	end,
}

return {
	ClientCapabilities = v.ClientCapabilities,
	Platform = v.Platform,
}