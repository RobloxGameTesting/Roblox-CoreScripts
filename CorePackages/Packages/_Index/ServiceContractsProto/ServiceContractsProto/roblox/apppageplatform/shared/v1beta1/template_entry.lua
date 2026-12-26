local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = {}

local ui_component_schema = require(script.Parent.ui_component_schema)

local TemplateEntry = {}
TemplateEntry.__index = TemplateEntry

function TemplateEntry.new(p)
	return setmetatable({
		template = if p == nil or p.template == nil then nil else p.template,
		roblox_component = (p == nil or p.roblox_component == nil) and "" or p.roblox_component,
	}, TemplateEntry)
end

function TemplateEntry:encode(): buffer
	local source = buffer.create(0)
	local v = 0

	if self.template ~= nil then
		local buf = self.template:encode()
		source, v = proto.writeTag(source, v, 1, proto.wireTypes.lengthDelimited)
		source, v = proto.writeBuffer(source, v, buf, buffer.len(buf))
	end

	if self.roblox_component ~= nil and self.roblox_component ~= "" then
		source, v = proto.writeTag(source, v, 2, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.roblox_component)
	end

	local buf = buffer.create(v)
	buffer.copy(buf, 0, source, 0, v)
	return buf
end

function TemplateEntry.decode(buf: buffer)
	local templateEntry = TemplateEntry.new()
	local v = 0

	while v < buffer.len(buf) do
		local tag, v2
		tag, v2, v = proto.readTag(buf, v)

		if v2 == proto.wireTypes.varint then
			local _, v3 = proto.readVarInt(buf, v)
			v = v3
		elseif v2 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				templateEntry.template = ui_component_schema.UiComponentSchema.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				templateEntry.roblox_component = buffer.tostring(buf2)
			else
				local varInt
				varInt, v = proto.readVarInt(buf, v)

				v += varInt
			end
		elseif v2 == proto.wireTypes.i32 then
			local _, v3 = proto.readFixed32(buf, v)
			v = v3
		elseif v2 == proto.wireTypes.i64 then
			local _, v3 = proto.readFixed64(buf, v)
			v = v3
		else
			error("Unsupported wire type: " .. v2)
		end
	end

	return templateEntry
end

function TemplateEntry:jsonEncode()
	local v = {}

	if self.template ~= nil then
		v.template = self.template:jsonEncode()
	end

	if self.roblox_component ~= nil and self.roblox_component ~= "" then
		v.robloxComponent = self.roblox_component
	end

	return v
end

function TemplateEntry:jsonDecode()
	local templateEntry = TemplateEntry.new()

	if self.template ~= nil then
		templateEntry.template = ui_component_schema.UiComponentSchema.jsonDecode(self.template)
	end

	if self.roblox_component ~= nil then
		templateEntry.roblox_component = self.roblox_component
	end

	if self.robloxComponent ~= nil then
		templateEntry.roblox_component = self.robloxComponent
	end

	return templateEntry
end

TemplateEntry.descriptor = {
	name = "TemplateEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.TemplateEntry",
}

v.TemplateEntry = TemplateEntry

typeRegistry.default:register(v.TemplateEntry)

return { TemplateEntry = v.TemplateEntry }