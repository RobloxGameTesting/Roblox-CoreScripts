local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local hydration_data_spec = require(script.Parent.hydration_data_spec)
local ui_component_type = require(script.Parent.ui_component_type)
local analytics_data = require(script.Parent.analytics_data)
local prop_types = require(script.Parent.prop_types)

local AccessibilityProps = {}
AccessibilityProps.__index = AccessibilityProps

function AccessibilityProps.new(p)
	return setmetatable({
		hidden = if p == nil or p.hidden == nil then nil else p.hidden,
		label = if p == nil or p.label == nil then nil else p.label,
	}, AccessibilityProps)
end

function AccessibilityProps:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.hidden ~= nil then
		local buf = self.hidden:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.label ~= nil then
		local buf = self.label:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function AccessibilityProps.decode(buf: buffer)
	local accessibilityProps = AccessibilityProps.new()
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
				accessibilityProps.hidden = prop_types.BoolProp.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				accessibilityProps.label = prop_types.StringProp.decode(buf2)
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

	return accessibilityProps
end

function AccessibilityProps:jsonEncode()
	local v2 = {}

	if self.hidden ~= nil then
		v2.hidden = self.hidden:jsonEncode()
	end

	if self.label ~= nil then
		v2.label = self.label:jsonEncode()
	end

	return v2
end

function AccessibilityProps:jsonDecode()
	local accessibilityProps = AccessibilityProps.new()

	if self.hidden ~= nil then
		accessibilityProps.hidden = prop_types.BoolProp.jsonDecode(self.hidden)
	end

	if self.label ~= nil then
		accessibilityProps.label = prop_types.StringProp.jsonDecode(self.label)
	end

	return accessibilityProps
end

AccessibilityProps.descriptor = {
	name = "AccessibilityProps",
	fullName = "roblox.apppageplatform.shared.v1beta1.AccessibilityProps",
}

v.AccessibilityProps = AccessibilityProps

typeRegistry.default:register(v.AccessibilityProps)

local ComponentShared = {}
ComponentShared.__index = ComponentShared

function ComponentShared.new(object)
	return setmetatable({
		component_type = if object == nil or object.component_type == nil
			then assert(ui_component_type.UiComponentType.fromNumber(0), "Enum has no 0 default")
			else object.component_type,
		data = if object == nil or object.data == nil then {} else object.data,
		analytics_data = if object == nil or object.analytics_data == nil then {} else object.analytics_data,
		is_component_filtered =
			if object == nil or object.is_component_filtered == nil then nil else object.is_component_filtered,
		accessibility = if object == nil or object.accessibility == nil then nil else object.accessibility,
	}, ComponentShared)
end

function ComponentShared:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if
		self.component_type ~= nil
		and (
			self.component_type ~= nil and self.component_type ~= 0
			or self.component_type ~= ui_component_type.UiComponentType.fromNumber(0)
		)
	then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(
			source,
			v2,
			ui_component_type.UiComponentType.toNumber(self.component_type)
		)
	end

	if self.data ~= nil and #self.data > 0 then
		for _, v3 in self.data do
			local buf = v3:encode()
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	if self.analytics_data ~= nil and next(self.analytics_data) ~= nil then
		for k, v3 in self.analytics_data do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			local buf2 = v3:encode()
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeBuffer(v4, v5, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.is_component_filtered ~= nil then
		local buf = self.is_component_filtered:encode()
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.accessibility ~= nil then
		local buf = self.accessibility:encode()
		source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ComponentShared.decode(buf: buffer)
	local componentShared = ComponentShared.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				componentShared.component_type = ui_component_type.UiComponentType.fromNumber(varIntI32) or varIntI32
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				table.insert(
					componentShared.data,
					hydration_data_spec.HydrationDataSpec.decode(buf2)
				)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.ComponentShared_AnalyticsDataEntry.decode(buf2)

				local analyticsDataField = analytics_data.AnalyticsDataField.new()

				componentShared.analytics_data[decoded.key or ""] = decoded.value or analyticsDataField
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				componentShared.is_component_filtered = prop_types.BoolProp.decode(buf2)
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				componentShared.accessibility = v.AccessibilityProps.decode(buf2)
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

	return componentShared
end

function ComponentShared:jsonEncode()
	local v2 = {}

	if
		self.component_type ~= nil
		and (
			self.component_type ~= nil and self.component_type ~= 0
			or self.component_type ~= ui_component_type.UiComponentType.fromNumber(0)
		)
	then
		if typeof(self.component_type) == "number" then
			v2.componentType = self.component_type
		else
			v2.componentType = ui_component_type.UiComponentType.toNumber(self.component_type)
		end
	end

	if self.data ~= nil and #self.data > 0 then
		local jsonEncodes = {}
		for _, v3 in self.data do
			table.insert(jsonEncodes, v3:jsonEncode())
		end
		v2.data = jsonEncodes
	end

	if self.analytics_data ~= nil and next(self.analytics_data) ~= nil then
		local analyticsData = {}
		for k, v3 in self.analytics_data do
			analyticsData[k] = v3:jsonEncode()
		end
		v2.analyticsData = analyticsData
	end

	if self.is_component_filtered ~= nil then
		v2.isComponentFiltered = self.is_component_filtered:jsonEncode()
	end

	if self.accessibility ~= nil then
		v2.accessibility = self.accessibility:jsonEncode()
	end

	return v2
end

function ComponentShared:jsonDecode()
	local componentShared = ComponentShared.new()

	if self.component_type ~= nil then
		if typeof(self.component_type) == "number" then
			componentShared.component_type = ui_component_type.UiComponentType.fromNumber(
				self.component_type
			) or self.component_type
		else
			componentShared.component_type = ui_component_type.UiComponentType.fromName(
				self.component_type
			) or self.component_type
		end
	end

	if self.componentType ~= nil then
		if typeof(self.componentType) == "number" then
			componentShared.component_type = ui_component_type.UiComponentType.fromNumber(
				self.componentType
			) or self.componentType
		else
			componentShared.component_type = ui_component_type.UiComponentType.fromName(
				self.componentType
			) or self.componentType
		end
	end

	if self.data ~= nil then
		local jsonDecodes = {}
		for _, v2 in self.data do
			table.insert(
				jsonDecodes,
				hydration_data_spec.HydrationDataSpec.jsonDecode(v2)
			)
		end

		componentShared.data = jsonDecodes
	end

	if self.analytics_data ~= nil then
		local analytics_data2 = {}
		for k, v2 in self.analytics_data do
			analytics_data2[k] = analytics_data.AnalyticsDataField.jsonDecode(v2)
		end

		componentShared.analytics_data = analytics_data2
	end

	if self.analyticsData ~= nil then
		local analytics_data2 = {}
		for k, v2 in self.analyticsData do
			analytics_data2[k] = analytics_data.AnalyticsDataField.jsonDecode(v2)
		end

		componentShared.analytics_data = analytics_data2
	end

	if self.is_component_filtered ~= nil then
		componentShared.is_component_filtered = prop_types.BoolProp.jsonDecode(self.is_component_filtered)
	end

	if self.isComponentFiltered ~= nil then
		componentShared.is_component_filtered = prop_types.BoolProp.jsonDecode(self.isComponentFiltered)
	end

	if self.accessibility ~= nil then
		componentShared.accessibility = v.AccessibilityProps.jsonDecode(self.accessibility)
	end

	return componentShared
end

ComponentShared.descriptor = {
	name = "ComponentShared",
	fullName = "roblox.apppageplatform.shared.v1beta1.ComponentShared",
}

v.ComponentShared = ComponentShared

typeRegistry.default:register(v.ComponentShared)

local ComponentShared_AnalyticsDataEntry = {}
ComponentShared_AnalyticsDataEntry.__index = ComponentShared_AnalyticsDataEntry

function ComponentShared_AnalyticsDataEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, ComponentShared_AnalyticsDataEntry)
end

function ComponentShared_AnalyticsDataEntry:encode(): buffer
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

function ComponentShared_AnalyticsDataEntry.decode(buf: buffer)
	local componentShared_AnalyticsDataEntry = ComponentShared_AnalyticsDataEntry.new()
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
				componentShared_AnalyticsDataEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				componentShared_AnalyticsDataEntry.value = analytics_data.AnalyticsDataField.decode(buf2)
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

	return componentShared_AnalyticsDataEntry
end

function ComponentShared_AnalyticsDataEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function ComponentShared_AnalyticsDataEntry:jsonDecode()
	local componentShared_AnalyticsDataEntry = ComponentShared_AnalyticsDataEntry.new()

	if self.key ~= nil then
		componentShared_AnalyticsDataEntry.key = self.key
	end

	if self.value ~= nil then
		componentShared_AnalyticsDataEntry.value = analytics_data.AnalyticsDataField.jsonDecode(self.value)
	end

	return componentShared_AnalyticsDataEntry
end

ComponentShared_AnalyticsDataEntry.descriptor = {
	name = "ComponentShared_AnalyticsDataEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.AnalyticsDataEntry",
}

v.ComponentShared_AnalyticsDataEntry = ComponentShared_AnalyticsDataEntry

typeRegistry.default:register(v.ComponentShared_AnalyticsDataEntry)

return {
	AccessibilityProps = v.AccessibilityProps,
	ComponentShared = v.ComponentShared,
}