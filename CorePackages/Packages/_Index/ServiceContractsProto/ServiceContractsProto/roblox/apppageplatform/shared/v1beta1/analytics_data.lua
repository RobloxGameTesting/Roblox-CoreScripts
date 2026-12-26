local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local prop_condition = require(script.Parent.prop_condition)

local AnalyticsDataField = {}
AnalyticsDataField.__index = AnalyticsDataField

function AnalyticsDataField.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, AnalyticsDataField)
end

function AnalyticsDataField:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "conditional" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function AnalyticsDataField.decode(buf: buffer)
	local analyticsDataField = AnalyticsDataField.new()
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
				analyticsDataField.kind = { type = "binding_path", value = buffer.tostring(buf2) }
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				analyticsDataField.kind = { type = "literal", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				analyticsDataField.kind = {
					type = "conditional",
					value = v.AnalyticsDataField_ConditionalOptions.decode(buf2),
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

	return analyticsDataField
end

function AnalyticsDataField:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		elseif self.kind.type == "literal" then
			v2.literal = self.kind.value
		elseif self.kind.type == "conditional" then
			v2.conditional = self.kind.value:jsonEncode()
		end
	end

	return v2
end

function AnalyticsDataField.jsonDecode(data)
	local analyticsDataField = AnalyticsDataField.new()

	if data.binding_path ~= nil then
		analyticsDataField.kind = { type = "binding_path", value = data.binding_path }
	end

	if data.bindingPath ~= nil then
		analyticsDataField.kind = { type = "binding_path", value = data.bindingPath }
	end

	if data.literal ~= nil then
		analyticsDataField.kind = { type = "literal", value = data.literal }
	end

	if data.conditional ~= nil then
		analyticsDataField.kind = {
			type = "conditional",
			value = v.AnalyticsDataField_ConditionalOptions.jsonDecode(data.conditional),
		}
	end

	return analyticsDataField
end

AnalyticsDataField.descriptor = {
	name = "AnalyticsDataField",
	fullName = "roblox.apppageplatform.shared.v1beta1.AnalyticsDataField",
}

v.AnalyticsDataField = AnalyticsDataField

typeRegistry.default:register(v.AnalyticsDataField)

local AnalyticsDataField_ConditionalOption = {}
AnalyticsDataField_ConditionalOption.__index = AnalyticsDataField_ConditionalOption

function AnalyticsDataField_ConditionalOption.new(p)
	return setmetatable({
		condition = if p == nil or p.condition == nil then nil else p.condition,
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, AnalyticsDataField_ConditionalOption)
end

function AnalyticsDataField_ConditionalOption:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.condition ~= nil then
		local buf = self.condition:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "binding_path" then
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function AnalyticsDataField_ConditionalOption.decode(buf: buffer)
	local analyticsDataField_ConditionalOption = AnalyticsDataField_ConditionalOption.new()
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
				analyticsDataField_ConditionalOption.condition = prop_condition.PropCondition.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				analyticsDataField_ConditionalOption.kind = { type = "literal", value = buffer.tostring(buf2) }
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				analyticsDataField_ConditionalOption.kind = { type = "binding_path", value = buffer.tostring(buf2) }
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

	return analyticsDataField_ConditionalOption
end

function AnalyticsDataField_ConditionalOption:jsonEncode()
	local v2 = {}

	if self.condition ~= nil then
		v2.condition = self.condition:jsonEncode()
	end

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value
		elseif self.kind.type == "binding_path" then
			v2.bindingPath = self.kind.value
		end
	end

	return v2
end

function AnalyticsDataField_ConditionalOption:jsonDecode()
	local analyticsDataField_ConditionalOption = AnalyticsDataField_ConditionalOption.new()

	if self.condition ~= nil then
		analyticsDataField_ConditionalOption.condition = prop_condition.PropCondition.jsonDecode(self.condition)
	end

	if self.literal ~= nil then
		analyticsDataField_ConditionalOption.kind = { type = "literal", value = self.literal }
	end

	if self.binding_path ~= nil then
		analyticsDataField_ConditionalOption.kind = { type = "binding_path", value = self.binding_path }
	end

	if self.bindingPath ~= nil then
		analyticsDataField_ConditionalOption.kind = { type = "binding_path", value = self.bindingPath }
	end

	return analyticsDataField_ConditionalOption
end

AnalyticsDataField_ConditionalOption.descriptor = {
	name = "AnalyticsDataField_ConditionalOption",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOption",
}

v.AnalyticsDataField_ConditionalOption = AnalyticsDataField_ConditionalOption

typeRegistry.default:register(v.AnalyticsDataField_ConditionalOption)

local AnalyticsDataField_ConditionalOptions = {}
AnalyticsDataField_ConditionalOptions.__index = AnalyticsDataField_ConditionalOptions

function AnalyticsDataField_ConditionalOptions.new(p)
	return setmetatable({
		options = if p == nil or p.options == nil then {} else p.options,
	}, AnalyticsDataField_ConditionalOptions)
end

function AnalyticsDataField_ConditionalOptions:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.options ~= nil and #self.options > 0 then
		for _, option in self.options do
			local buf = option:encode()
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function AnalyticsDataField_ConditionalOptions.decode(buf: buffer)
	local analyticsDataField_ConditionalOptions = AnalyticsDataField_ConditionalOptions.new()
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
					analyticsDataField_ConditionalOptions.options,
					v.AnalyticsDataField_ConditionalOption.decode(buf2)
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

	return analyticsDataField_ConditionalOptions
end

function AnalyticsDataField_ConditionalOptions:jsonEncode()
	local v2 = {}

	if self.options ~= nil and #self.options > 0 then
		local options = {}
		for _, option in self.options do
			table.insert(options, option:jsonEncode())
		end
		v2.options = options
	end

	return v2
end

function AnalyticsDataField_ConditionalOptions:jsonDecode()
	local analyticsDataField_ConditionalOptions = AnalyticsDataField_ConditionalOptions.new()

	if self.options ~= nil then
		local options = {}
		for _, option in self.options do
			table.insert(options, v.AnalyticsDataField_ConditionalOption.jsonDecode(option))
		end

		analyticsDataField_ConditionalOptions.options = options
	end

	return analyticsDataField_ConditionalOptions
end

AnalyticsDataField_ConditionalOptions.descriptor = {
	name = "AnalyticsDataField_ConditionalOptions",
	fullName = "roblox.apppageplatform.shared.v1beta1.ConditionalOptions",
}

v.AnalyticsDataField_ConditionalOptions = AnalyticsDataField_ConditionalOptions

typeRegistry.default:register(v.AnalyticsDataField_ConditionalOptions)

return {
	AnalyticsDataField = v.AnalyticsDataField,
	AnalyticsDataField_ConditionalOption = v.AnalyticsDataField_ConditionalOption,
	AnalyticsDataField_ConditionalOptions = v.AnalyticsDataField_ConditionalOptions,
}