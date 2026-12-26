local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local hydration_content_type = require(script.Parent.hydration_content_type)

local HydrationDataSpec = {}
HydrationDataSpec.__index = HydrationDataSpec

function HydrationDataSpec.new(data)
	return setmetatable({
		content_type = if data == nil or data.content_type == nil
			then assert(hydration_content_type.HydrationContentType.fromNumber(0), "Enum has no 0 default")
			else data.content_type,
		id_binding = if data == nil or data.id_binding == nil then nil else data.id_binding,
		alias = (data == nil or data.alias == nil) and "" or data.alias,
		client_fetch = data ~= nil and data.client_fetch ~= nil and data.client_fetch,
		required_fields = if data == nil or data.required_fields == nil then {} else data.required_fields,
		required = data ~= nil and data.required ~= nil and data.required,
		client_hints = if data == nil or data.client_hints == nil then {} else data.client_hints,
	}, HydrationDataSpec)
end

function HydrationDataSpec:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if
		self.content_type ~= nil
		and (
			self.content_type ~= nil and self.content_type ~= 0
			or self.content_type ~= hydration_content_type.HydrationContentType.fromNumber(0)
		)
	then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(
			source,
			v2,
			hydration_content_type.HydrationContentType.toNumber(self.content_type)
		)
	end

	if self.id_binding ~= nil then
		local buf = self.id_binding:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.alias ~= nil and self.alias ~= "" then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.alias)
	end

	if self.client_fetch then
		source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, if self.client_fetch then 1 else 0)
	end

	if self.required_fields ~= nil and #self.required_fields > 0 then
		for _, required_field in self.required_fields do
			source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, required_field)
		end
	end

	if self.required then
		source, v2 = proto.writeTag(source, v2, 6, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, if self.required then 1 else 0)
	end

	if self.client_hints ~= nil and #self.client_hints > 0 then
		for _, client_hint in self.client_hints do
			source, v2 = proto.writeTag(source, v2, 7, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, client_hint)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationDataSpec.decode(buf: buffer)
	local hydrationDataSpec = HydrationDataSpec.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local varIntI32
				varIntI32, v2 = proto.readVarIntI32(buf, v2)
				hydrationDataSpec.content_type = hydration_content_type.HydrationContentType.fromNumber(
					varIntI32
				) or varIntI32
			elseif tag == 4 then
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)
				hydrationDataSpec.client_fetch = varInt ~= 0
			elseif tag == 6 then
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)
				hydrationDataSpec.required = varInt ~= 0
			else
				local _, v4 = proto.readVarInt(buf, v2)
				v2 = v4
			end
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationDataSpec.id_binding = v.IdBinding.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationDataSpec.alias = buffer.tostring(buf2)
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				table.insert(hydrationDataSpec.required_fields, buffer.tostring(buf2))
			elseif tag == 7 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				table.insert(hydrationDataSpec.client_hints, buffer.tostring(buf2))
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

	return hydrationDataSpec
end

function HydrationDataSpec:jsonEncode()
	local v2 = {}

	if
		self.content_type ~= nil
		and (
			self.content_type ~= nil and self.content_type ~= 0
			or self.content_type ~= hydration_content_type.HydrationContentType.fromNumber(0)
		)
	then
		if typeof(self.content_type) == "number" then
			v2.contentType = self.content_type
		else
			v2.contentType = hydration_content_type.HydrationContentType.toNumber(self.content_type)
		end
	end

	if self.id_binding ~= nil then
		v2.idBinding = self.id_binding:jsonEncode()
	end

	if self.alias ~= nil and self.alias ~= "" then
		v2.alias = self.alias
	end

	if self.client_fetch then
		v2.clientFetch = self.client_fetch
	end

	if self.required_fields ~= nil and #self.required_fields > 0 then
		local requiredFields = {}
		for _, required_field in self.required_fields do
			table.insert(requiredFields, required_field)
		end
		v2.requiredFields = requiredFields
	end

	if self.required then
		v2.required = self.required
	end

	if self.client_hints ~= nil and #self.client_hints > 0 then
		local clientHints = {}
		for _, client_hint in self.client_hints do
			table.insert(clientHints, client_hint)
		end
		v2.clientHints = clientHints
	end

	return v2
end

function HydrationDataSpec:jsonDecode()
	local hydrationDataSpec = HydrationDataSpec.new()

	if self.content_type ~= nil then
		if typeof(self.content_type) == "number" then
			hydrationDataSpec.content_type = hydration_content_type.HydrationContentType.fromNumber(
				self.content_type
			) or self.content_type
		else
			hydrationDataSpec.content_type = hydration_content_type.HydrationContentType.fromName(
				self.content_type
			) or self.content_type
		end
	end

	if self.contentType ~= nil then
		if typeof(self.contentType) == "number" then
			hydrationDataSpec.content_type = hydration_content_type.HydrationContentType.fromNumber(
				self.contentType
			) or self.contentType
		else
			hydrationDataSpec.content_type = hydration_content_type.HydrationContentType.fromName(
				self.contentType
			) or self.contentType
		end
	end

	if self.id_binding ~= nil then
		hydrationDataSpec.id_binding = v.IdBinding.jsonDecode(self.id_binding)
	end

	if self.idBinding ~= nil then
		hydrationDataSpec.id_binding = v.IdBinding.jsonDecode(self.idBinding)
	end

	if self.alias ~= nil then
		hydrationDataSpec.alias = self.alias
	end

	if self.client_fetch ~= nil then
		hydrationDataSpec.client_fetch = self.client_fetch
	end

	if self.clientFetch ~= nil then
		hydrationDataSpec.client_fetch = self.clientFetch
	end

	if self.required_fields ~= nil then
		local required_fields = {}
		for _, required_field in self.required_fields do
			table.insert(required_fields, required_field)
		end

		hydrationDataSpec.required_fields = required_fields
	end

	if self.requiredFields ~= nil then
		local required_fields = {}
		for _, requiredField in self.requiredFields do
			table.insert(required_fields, requiredField)
		end

		hydrationDataSpec.required_fields = required_fields
	end

	if self.required ~= nil then
		hydrationDataSpec.required = self.required
	end

	if self.client_hints ~= nil then
		local client_hints = {}
		for _, client_hint in self.client_hints do
			table.insert(client_hints, client_hint)
		end

		hydrationDataSpec.client_hints = client_hints
	end

	if self.clientHints ~= nil then
		local client_hints = {}
		for _, clientHint in self.clientHints do
			table.insert(client_hints, clientHint)
		end

		hydrationDataSpec.client_hints = client_hints
	end

	return hydrationDataSpec
end

HydrationDataSpec.descriptor = {
	name = "HydrationDataSpec",
	fullName = "roblox.apppageplatform.shared.v1beta1.HydrationDataSpec",
}

v.HydrationDataSpec = HydrationDataSpec

typeRegistry.default:register(v.HydrationDataSpec)

local IdBinding = {}
IdBinding.__index = IdBinding

function IdBinding.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, IdBinding)
end

function IdBinding:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		elseif self.kind.type == "input_path" then
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeString(source, v2, self.kind.value)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function IdBinding.decode(buf: buffer)
	local idBinding = IdBinding.new()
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
				idBinding.kind = { type = "literal", value = buffer.tostring(buf2) }
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				idBinding.kind = { type = "input_path", value = buffer.tostring(buf2) }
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

	return idBinding
end

function IdBinding:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "literal" then
			v2.literal = self.kind.value
		elseif self.kind.type == "input_path" then
			v2.inputPath = self.kind.value
		end
	end

	return v2
end

function IdBinding.jsonDecode(data)
	local idBinding = IdBinding.new()

	if data.literal ~= nil then
		idBinding.kind = { type = "literal", value = data.literal }
	end

	if data.input_path ~= nil then
		idBinding.kind = { type = "input_path", value = data.input_path }
	end

	if data.inputPath ~= nil then
		idBinding.kind = { type = "input_path", value = data.inputPath }
	end

	return idBinding
end

IdBinding.descriptor = {
	name = "IdBinding",
	fullName = "roblox.apppageplatform.shared.v1beta1.IdBinding",
}

v.IdBinding = IdBinding

typeRegistry.default:register(v.IdBinding)

return {
	HydrationDataSpec = v.HydrationDataSpec,
	IdBinding = v.IdBinding,
}