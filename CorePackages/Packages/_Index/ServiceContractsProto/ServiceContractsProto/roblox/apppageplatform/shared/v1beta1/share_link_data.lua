local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local prop_types = require(script.Parent.prop_types)

local GenericShareLinkData = {}
GenericShareLinkData.__index = GenericShareLinkData

function GenericShareLinkData.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, GenericShareLinkData)
end

function GenericShareLinkData:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil and self.kind.type == "literal" then
		local buf = self.kind.value:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function GenericShareLinkData.decode(buf: buffer)
	local genericShareLinkData = GenericShareLinkData.new()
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
				genericShareLinkData.kind = {
					type = "literal",
					value = v.GenericShareLinkData_GenericShareLinkLiteralData.decode(buf2),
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

	return genericShareLinkData
end

function GenericShareLinkData:jsonEncode()
	local v2 = {}

	if self.kind ~= nil and self.kind.type == "literal" then
		v2.literal = self.kind.value:jsonEncode()
	end

	return v2
end

function GenericShareLinkData.jsonDecode(value)
	local genericShareLinkData = GenericShareLinkData.new()

	if value.literal ~= nil then
		genericShareLinkData.kind = {
			type = "literal",
			value = v.GenericShareLinkData_GenericShareLinkLiteralData.jsonDecode(value.literal),
		}
	end

	return genericShareLinkData
end

GenericShareLinkData.descriptor = {
	name = "GenericShareLinkData",
	fullName = "roblox.apppageplatform.shared.v1beta1.GenericShareLinkData",
}

v.GenericShareLinkData = GenericShareLinkData

typeRegistry.default:register(v.GenericShareLinkData)

local GenericShareLinkData_GenericShareLinkLiteralData = {}
GenericShareLinkData_GenericShareLinkLiteralData.__index = GenericShareLinkData_GenericShareLinkLiteralData

function GenericShareLinkData_GenericShareLinkLiteralData.new(p)
	return setmetatable({
		url = if p == nil or p.url == nil then nil else p.url,
		share_url_context = if p == nil or p.share_url_context == nil then nil else p.share_url_context,
	}, GenericShareLinkData_GenericShareLinkLiteralData)
end

function GenericShareLinkData_GenericShareLinkLiteralData:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.url ~= nil then
		local buf = self.url:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.share_url_context ~= nil then
		local buf = self.share_url_context:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function GenericShareLinkData_GenericShareLinkLiteralData.decode(buf: buffer)
	local genericShareLinkData_GenericShareLinkLiteralData = GenericShareLinkData_GenericShareLinkLiteralData.new()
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
				genericShareLinkData_GenericShareLinkLiteralData.url = prop_types.StringProp.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				genericShareLinkData_GenericShareLinkLiteralData.share_url_context = prop_types.StringProp.decode(buf2)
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

	return genericShareLinkData_GenericShareLinkLiteralData
end

function GenericShareLinkData_GenericShareLinkLiteralData:jsonEncode()
	local v2 = {}

	if self.url ~= nil then
		v2.url = self.url:jsonEncode()
	end

	if self.share_url_context ~= nil then
		v2.shareUrlContext = self.share_url_context:jsonEncode()
	end

	return v2
end

function GenericShareLinkData_GenericShareLinkLiteralData:jsonDecode()
	local genericShareLinkData_GenericShareLinkLiteralData = GenericShareLinkData_GenericShareLinkLiteralData.new()

	if self.url ~= nil then
		genericShareLinkData_GenericShareLinkLiteralData.url = prop_types.StringProp.jsonDecode(self.url)
	end

	if self.share_url_context ~= nil then
		genericShareLinkData_GenericShareLinkLiteralData.share_url_context = prop_types.StringProp.jsonDecode(self.share_url_context)
	end

	if self.shareUrlContext ~= nil then
		genericShareLinkData_GenericShareLinkLiteralData.share_url_context = prop_types.StringProp.jsonDecode(self.shareUrlContext)
	end

	return genericShareLinkData_GenericShareLinkLiteralData
end

GenericShareLinkData_GenericShareLinkLiteralData.descriptor = {
	name = "GenericShareLinkData_GenericShareLinkLiteralData",
	fullName = "roblox.apppageplatform.shared.v1beta1.GenericShareLinkLiteralData",
}

v.GenericShareLinkData_GenericShareLinkLiteralData = GenericShareLinkData_GenericShareLinkLiteralData

typeRegistry.default:register(v.GenericShareLinkData_GenericShareLinkLiteralData)

local ShareLinkFetchData = {}
ShareLinkFetchData.__index = ShareLinkFetchData

function ShareLinkFetchData.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, ShareLinkFetchData)
end

function ShareLinkFetchData:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil and self.kind.type == "literal" then
		local buf = self.kind.value:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ShareLinkFetchData.decode(buf: buffer)
	local shareLinkFetchData = ShareLinkFetchData.new()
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
				shareLinkFetchData.kind = {
					type = "literal",
					value = v.ShareLinkFetchData_ShareLinkFetchLiteralData.decode(buf2),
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

	return shareLinkFetchData
end

function ShareLinkFetchData:jsonEncode()
	local v2 = {}

	if self.kind ~= nil and self.kind.type == "literal" then
		v2.literal = self.kind.value:jsonEncode()
	end

	return v2
end

function ShareLinkFetchData.jsonDecode(value)
	local shareLinkFetchData = ShareLinkFetchData.new()

	if value.literal ~= nil then
		shareLinkFetchData.kind = {
			type = "literal",
			value = v.ShareLinkFetchData_ShareLinkFetchLiteralData.jsonDecode(value.literal),
		}
	end

	return shareLinkFetchData
end

ShareLinkFetchData.descriptor = {
	name = "ShareLinkFetchData",
	fullName = "roblox.apppageplatform.shared.v1beta1.ShareLinkFetchData",
}

v.ShareLinkFetchData = ShareLinkFetchData

typeRegistry.default:register(v.ShareLinkFetchData)

local ShareLinkFetchData_ShareLinkFetchLiteralData = {}
ShareLinkFetchData_ShareLinkFetchLiteralData.__index = ShareLinkFetchData_ShareLinkFetchLiteralData

function ShareLinkFetchData_ShareLinkFetchLiteralData.new(data)
	return setmetatable({
		share_url_context = if data == nil or data.share_url_context == nil then nil else data.share_url_context,
		link_type = if data == nil or data.link_type == nil then nil else data.link_type,
		link_data = if data == nil or data.link_data == nil then nil else data.link_data,
	}, ShareLinkFetchData_ShareLinkFetchLiteralData)
end

function ShareLinkFetchData_ShareLinkFetchLiteralData:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.share_url_context ~= nil then
		local buf = self.share_url_context:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.link_type ~= nil then
		local buf = self.link_type:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	if self.link_data ~= nil then
		local buf = self.link_data:encode()
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ShareLinkFetchData_ShareLinkFetchLiteralData.decode(buf: buffer)
	local shareLinkFetchData_ShareLinkFetchLiteralData = ShareLinkFetchData_ShareLinkFetchLiteralData.new()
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
				shareLinkFetchData_ShareLinkFetchLiteralData.share_url_context = prop_types.StringProp.decode(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				shareLinkFetchData_ShareLinkFetchLiteralData.link_type = prop_types.StringProp.decode(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				shareLinkFetchData_ShareLinkFetchLiteralData.link_data = v.ShareLinkPayload.decode(buf2)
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

	return shareLinkFetchData_ShareLinkFetchLiteralData
end

function ShareLinkFetchData_ShareLinkFetchLiteralData:jsonEncode()
	local v2 = {}

	if self.share_url_context ~= nil then
		v2.shareUrlContext = self.share_url_context:jsonEncode()
	end

	if self.link_type ~= nil then
		v2.linkType = self.link_type:jsonEncode()
	end

	if self.link_data ~= nil then
		v2.linkData = self.link_data:jsonEncode()
	end

	return v2
end

function ShareLinkFetchData_ShareLinkFetchLiteralData:jsonDecode()
	local shareLinkFetchData_ShareLinkFetchLiteralData = ShareLinkFetchData_ShareLinkFetchLiteralData.new()

	if self.share_url_context ~= nil then
		shareLinkFetchData_ShareLinkFetchLiteralData.share_url_context = prop_types.StringProp.jsonDecode(self.share_url_context)
	end

	if self.shareUrlContext ~= nil then
		shareLinkFetchData_ShareLinkFetchLiteralData.share_url_context = prop_types.StringProp.jsonDecode(self.shareUrlContext)
	end

	if self.link_type ~= nil then
		shareLinkFetchData_ShareLinkFetchLiteralData.link_type = prop_types.StringProp.jsonDecode(self.link_type)
	end

	if self.linkType ~= nil then
		shareLinkFetchData_ShareLinkFetchLiteralData.link_type = prop_types.StringProp.jsonDecode(self.linkType)
	end

	if self.link_data ~= nil then
		shareLinkFetchData_ShareLinkFetchLiteralData.link_data = v.ShareLinkPayload.jsonDecode(self.link_data)
	end

	if self.linkData ~= nil then
		shareLinkFetchData_ShareLinkFetchLiteralData.link_data = v.ShareLinkPayload.jsonDecode(self.linkData)
	end

	return shareLinkFetchData_ShareLinkFetchLiteralData
end

ShareLinkFetchData_ShareLinkFetchLiteralData.descriptor = {
	name = "ShareLinkFetchData_ShareLinkFetchLiteralData",
	fullName = "roblox.apppageplatform.shared.v1beta1.ShareLinkFetchLiteralData",
}

v.ShareLinkFetchData_ShareLinkFetchLiteralData = ShareLinkFetchData_ShareLinkFetchLiteralData

typeRegistry.default:register(v.ShareLinkFetchData_ShareLinkFetchLiteralData)

local ShareLinkPayload = {}
ShareLinkPayload.__index = ShareLinkPayload

function ShareLinkPayload.new(p)
	return setmetatable({
		oneof_prop = if p == nil or p.oneof_prop == nil then nil else p.oneof_prop,
	}, ShareLinkPayload)
end

function ShareLinkPayload:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.oneof_prop ~= nil then
		if self.oneof_prop.type == "experience_share_link_payload" then
			local buf = self.oneof_prop.value:encode()
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "event_share_link_payload" then
			local buf = self.oneof_prop.value:encode()
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.oneof_prop.type == "landing_page_share_link_payload" then
			local buf = self.oneof_prop.value:encode()
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ShareLinkPayload.decode(buf: buffer)
	local shareLinkPayload = ShareLinkPayload.new()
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
				shareLinkPayload.oneof_prop = {
					type = "experience_share_link_payload",
					value = v.ExperienceShareLinkPayload.decode(buf2),
				}
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				shareLinkPayload.oneof_prop = {
					type = "event_share_link_payload",
					value = v.EventShareLinkPayload.decode(buf2),
				}
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				shareLinkPayload.oneof_prop = {
					type = "landing_page_share_link_payload",
					value = v.LandingPageShareLinkPayload.decode(buf2),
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

	return shareLinkPayload
end

function ShareLinkPayload:jsonEncode()
	local v2 = {}

	if self.oneof_prop ~= nil then
		if self.oneof_prop.type == "experience_share_link_payload" then
			v2.experienceShareLinkPayload = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "event_share_link_payload" then
			v2.eventShareLinkPayload = self.oneof_prop.value:jsonEncode()
		elseif self.oneof_prop.type == "landing_page_share_link_payload" then
			v2.landingPageShareLinkPayload = self.oneof_prop.value:jsonEncode()
		end
	end

	return v2
end

function ShareLinkPayload.jsonDecode(data)
	local shareLinkPayload = ShareLinkPayload.new()

	if data.experience_share_link_payload ~= nil then
		shareLinkPayload.oneof_prop = {
			type = "experience_share_link_payload",
			value = v.ExperienceShareLinkPayload.jsonDecode(data.experience_share_link_payload),
		}
	end

	if data.experienceShareLinkPayload ~= nil then
		shareLinkPayload.oneof_prop = {
			type = "experience_share_link_payload",
			value = v.ExperienceShareLinkPayload.jsonDecode(data.experienceShareLinkPayload),
		}
	end

	if data.event_share_link_payload ~= nil then
		shareLinkPayload.oneof_prop = {
			type = "event_share_link_payload",
			value = v.EventShareLinkPayload.jsonDecode(data.event_share_link_payload),
		}
	end

	if data.eventShareLinkPayload ~= nil then
		shareLinkPayload.oneof_prop = {
			type = "event_share_link_payload",
			value = v.EventShareLinkPayload.jsonDecode(data.eventShareLinkPayload),
		}
	end

	if data.landing_page_share_link_payload ~= nil then
		shareLinkPayload.oneof_prop = {
			type = "landing_page_share_link_payload",
			value = v.LandingPageShareLinkPayload.jsonDecode(data.landing_page_share_link_payload),
		}
	end

	if data.landingPageShareLinkPayload ~= nil then
		shareLinkPayload.oneof_prop = {
			type = "landing_page_share_link_payload",
			value = v.LandingPageShareLinkPayload.jsonDecode(data.landingPageShareLinkPayload),
		}
	end

	return shareLinkPayload
end

ShareLinkPayload.descriptor = {
	name = "ShareLinkPayload",
	fullName = "roblox.apppageplatform.shared.v1beta1.ShareLinkPayload",
}

v.ShareLinkPayload = ShareLinkPayload

typeRegistry.default:register(v.ShareLinkPayload)

local ExperienceShareLinkPayload = {}
ExperienceShareLinkPayload.__index = ExperienceShareLinkPayload

function ExperienceShareLinkPayload.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, ExperienceShareLinkPayload)
end

function ExperienceShareLinkPayload:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil and self.kind.type == "literal" then
		local buf = self.kind.value:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ExperienceShareLinkPayload.decode(buf: buffer)
	local experienceShareLinkPayload = ExperienceShareLinkPayload.new()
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
				experienceShareLinkPayload.kind = {
					type = "literal",
					value = v.ExperienceShareLinkPayload_ExperienceShareLinkLiteralPayload.decode(buf2),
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

	return experienceShareLinkPayload
end

function ExperienceShareLinkPayload:jsonEncode()
	local v2 = {}

	if self.kind ~= nil and self.kind.type == "literal" then
		v2.literal = self.kind.value:jsonEncode()
	end

	return v2
end

function ExperienceShareLinkPayload.jsonDecode(value)
	local experienceShareLinkPayload = ExperienceShareLinkPayload.new()

	if value.literal ~= nil then
		experienceShareLinkPayload.kind = {
			type = "literal",
			value = v.ExperienceShareLinkPayload_ExperienceShareLinkLiteralPayload.jsonDecode(value.literal),
		}
	end

	return experienceShareLinkPayload
end

ExperienceShareLinkPayload.descriptor = {
	name = "ExperienceShareLinkPayload",
	fullName = "roblox.apppageplatform.shared.v1beta1.ExperienceShareLinkPayload",
}

v.ExperienceShareLinkPayload = ExperienceShareLinkPayload

typeRegistry.default:register(v.ExperienceShareLinkPayload)

local ExperienceShareLinkPayload_ExperienceShareLinkLiteralPayload = {}
ExperienceShareLinkPayload_ExperienceShareLinkLiteralPayload.__index = ExperienceShareLinkPayload_ExperienceShareLinkLiteralPayload

function ExperienceShareLinkPayload_ExperienceShareLinkLiteralPayload.new(p)
	return setmetatable({
		universe_id = if p == nil or p.universe_id == nil then nil else p.universe_id,
	}, ExperienceShareLinkPayload_ExperienceShareLinkLiteralPayload)
end

function ExperienceShareLinkPayload_ExperienceShareLinkLiteralPayload:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.universe_id ~= nil then
		local buf = self.universe_id:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function ExperienceShareLinkPayload_ExperienceShareLinkLiteralPayload.decode(buf: buffer)
	local experienceShareLinkPayload_ExperienceShareLinkLiteralPayload = ExperienceShareLinkPayload_ExperienceShareLinkLiteralPayload.new()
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
				experienceShareLinkPayload_ExperienceShareLinkLiteralPayload.universe_id = prop_types.StringProp.decode(buf2)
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

	return experienceShareLinkPayload_ExperienceShareLinkLiteralPayload
end

function ExperienceShareLinkPayload_ExperienceShareLinkLiteralPayload:jsonEncode()
	local v2 = {}

	if self.universe_id ~= nil then
		v2.universeId = self.universe_id:jsonEncode()
	end

	return v2
end

function ExperienceShareLinkPayload_ExperienceShareLinkLiteralPayload:jsonDecode()
	local experienceShareLinkPayload_ExperienceShareLinkLiteralPayload = ExperienceShareLinkPayload_ExperienceShareLinkLiteralPayload.new()

	if self.universe_id ~= nil then
		experienceShareLinkPayload_ExperienceShareLinkLiteralPayload.universe_id = prop_types.StringProp.jsonDecode(self.universe_id)
	end

	if self.universeId ~= nil then
		experienceShareLinkPayload_ExperienceShareLinkLiteralPayload.universe_id = prop_types.StringProp.jsonDecode(self.universeId)
	end

	return experienceShareLinkPayload_ExperienceShareLinkLiteralPayload
end

ExperienceShareLinkPayload_ExperienceShareLinkLiteralPayload.descriptor = {
	name = "ExperienceShareLinkPayload_ExperienceShareLinkLiteralPayload",
	fullName = "roblox.apppageplatform.shared.v1beta1.ExperienceShareLinkLiteralPayload",
}

v.ExperienceShareLinkPayload_ExperienceShareLinkLiteralPayload = ExperienceShareLinkPayload_ExperienceShareLinkLiteralPayload

typeRegistry.default:register(v.ExperienceShareLinkPayload_ExperienceShareLinkLiteralPayload)

local EventShareLinkPayload = {}
EventShareLinkPayload.__index = EventShareLinkPayload

function EventShareLinkPayload.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, EventShareLinkPayload)
end

function EventShareLinkPayload:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil and self.kind.type == "literal" then
		local buf = self.kind.value:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function EventShareLinkPayload.decode(buf: buffer)
	local eventShareLinkPayload = EventShareLinkPayload.new()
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
				eventShareLinkPayload.kind = {
					type = "literal",
					value = v.EventShareLinkPayload_EventShareLinkLiteralPayload.decode(buf2),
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

	return eventShareLinkPayload
end

function EventShareLinkPayload:jsonEncode()
	local v2 = {}

	if self.kind ~= nil and self.kind.type == "literal" then
		v2.literal = self.kind.value:jsonEncode()
	end

	return v2
end

function EventShareLinkPayload.jsonDecode(value)
	local eventShareLinkPayload = EventShareLinkPayload.new()

	if value.literal ~= nil then
		eventShareLinkPayload.kind = {
			type = "literal",
			value = v.EventShareLinkPayload_EventShareLinkLiteralPayload.jsonDecode(value.literal),
		}
	end

	return eventShareLinkPayload
end

EventShareLinkPayload.descriptor = {
	name = "EventShareLinkPayload",
	fullName = "roblox.apppageplatform.shared.v1beta1.EventShareLinkPayload",
}

v.EventShareLinkPayload = EventShareLinkPayload

typeRegistry.default:register(v.EventShareLinkPayload)

local EventShareLinkPayload_EventShareLinkLiteralPayload = {}
EventShareLinkPayload_EventShareLinkLiteralPayload.__index = EventShareLinkPayload_EventShareLinkLiteralPayload

function EventShareLinkPayload_EventShareLinkLiteralPayload.new(p)
	return setmetatable({
		event_id = if p == nil or p.event_id == nil then nil else p.event_id,
	}, EventShareLinkPayload_EventShareLinkLiteralPayload)
end

function EventShareLinkPayload_EventShareLinkLiteralPayload:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.event_id ~= nil then
		local buf = self.event_id:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function EventShareLinkPayload_EventShareLinkLiteralPayload.decode(buf: buffer)
	local eventShareLinkPayload_EventShareLinkLiteralPayload = EventShareLinkPayload_EventShareLinkLiteralPayload.new()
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
				eventShareLinkPayload_EventShareLinkLiteralPayload.event_id = prop_types.StringProp.decode(buf2)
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

	return eventShareLinkPayload_EventShareLinkLiteralPayload
end

function EventShareLinkPayload_EventShareLinkLiteralPayload:jsonEncode()
	local v2 = {}

	if self.event_id ~= nil then
		v2.eventId = self.event_id:jsonEncode()
	end

	return v2
end

function EventShareLinkPayload_EventShareLinkLiteralPayload:jsonDecode()
	local eventShareLinkPayload_EventShareLinkLiteralPayload = EventShareLinkPayload_EventShareLinkLiteralPayload.new()

	if self.event_id ~= nil then
		eventShareLinkPayload_EventShareLinkLiteralPayload.event_id = prop_types.StringProp.jsonDecode(self.event_id)
	end

	if self.eventId ~= nil then
		eventShareLinkPayload_EventShareLinkLiteralPayload.event_id = prop_types.StringProp.jsonDecode(self.eventId)
	end

	return eventShareLinkPayload_EventShareLinkLiteralPayload
end

EventShareLinkPayload_EventShareLinkLiteralPayload.descriptor = {
	name = "EventShareLinkPayload_EventShareLinkLiteralPayload",
	fullName = "roblox.apppageplatform.shared.v1beta1.EventShareLinkLiteralPayload",
}

v.EventShareLinkPayload_EventShareLinkLiteralPayload = EventShareLinkPayload_EventShareLinkLiteralPayload

typeRegistry.default:register(v.EventShareLinkPayload_EventShareLinkLiteralPayload)

local LandingPageShareLinkPayload = {}
LandingPageShareLinkPayload.__index = LandingPageShareLinkPayload

function LandingPageShareLinkPayload.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, LandingPageShareLinkPayload)
end

function LandingPageShareLinkPayload:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil and self.kind.type == "literal" then
		local buf = self.kind.value:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function LandingPageShareLinkPayload.decode(buf: buffer)
	local landingPageShareLinkPayload = LandingPageShareLinkPayload.new()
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
				landingPageShareLinkPayload.kind = {
					type = "literal",
					value = v.LandingPageShareLinkPayload_LandingPageShareLinkLiteralPayload.decode(buf2),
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

	return landingPageShareLinkPayload
end

function LandingPageShareLinkPayload:jsonEncode()
	local v2 = {}

	if self.kind ~= nil and self.kind.type == "literal" then
		v2.literal = self.kind.value:jsonEncode()
	end

	return v2
end

function LandingPageShareLinkPayload.jsonDecode(value)
	local landingPageShareLinkPayload = LandingPageShareLinkPayload.new()

	if value.literal ~= nil then
		landingPageShareLinkPayload.kind = {
			type = "literal",
			value = v.LandingPageShareLinkPayload_LandingPageShareLinkLiteralPayload.jsonDecode(
				value.literal
			),
		}
	end

	return landingPageShareLinkPayload
end

LandingPageShareLinkPayload.descriptor = {
	name = "LandingPageShareLinkPayload",
	fullName = "roblox.apppageplatform.shared.v1beta1.LandingPageShareLinkPayload",
}

v.LandingPageShareLinkPayload = LandingPageShareLinkPayload

typeRegistry.default:register(v.LandingPageShareLinkPayload)

local LandingPageShareLinkPayload_LandingPageShareLinkLiteralPayload = {}
LandingPageShareLinkPayload_LandingPageShareLinkLiteralPayload.__index = LandingPageShareLinkPayload_LandingPageShareLinkLiteralPayload

function LandingPageShareLinkPayload_LandingPageShareLinkLiteralPayload.new(p)
	return setmetatable({
		page = if p == nil or p.page == nil then nil else p.page,
	}, LandingPageShareLinkPayload_LandingPageShareLinkLiteralPayload)
end

function LandingPageShareLinkPayload_LandingPageShareLinkLiteralPayload:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.page ~= nil then
		local buf = self.page:encode()
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function LandingPageShareLinkPayload_LandingPageShareLinkLiteralPayload.decode(buf: buffer)
	local landingPageShareLinkPayload_LandingPageShareLinkLiteralPayload = LandingPageShareLinkPayload_LandingPageShareLinkLiteralPayload.new()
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
				landingPageShareLinkPayload_LandingPageShareLinkLiteralPayload.page = prop_types.StringProp.decode(buf2)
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

	return landingPageShareLinkPayload_LandingPageShareLinkLiteralPayload
end

function LandingPageShareLinkPayload_LandingPageShareLinkLiteralPayload:jsonEncode()
	local v2 = {}

	if self.page ~= nil then
		v2.page = self.page:jsonEncode()
	end

	return v2
end

function LandingPageShareLinkPayload_LandingPageShareLinkLiteralPayload:jsonDecode()
	local landingPageShareLinkPayload_LandingPageShareLinkLiteralPayload = LandingPageShareLinkPayload_LandingPageShareLinkLiteralPayload.new()

	if self.page ~= nil then
		landingPageShareLinkPayload_LandingPageShareLinkLiteralPayload.page = prop_types.StringProp.jsonDecode(self.page)
	end

	return landingPageShareLinkPayload_LandingPageShareLinkLiteralPayload
end

LandingPageShareLinkPayload_LandingPageShareLinkLiteralPayload.descriptor = {
	name = "LandingPageShareLinkPayload_LandingPageShareLinkLiteralPayload",
	fullName = "roblox.apppageplatform.shared.v1beta1.LandingPageShareLinkLiteralPayload",
}

v.LandingPageShareLinkPayload_LandingPageShareLinkLiteralPayload = LandingPageShareLinkPayload_LandingPageShareLinkLiteralPayload

typeRegistry.default:register(v.LandingPageShareLinkPayload_LandingPageShareLinkLiteralPayload)

return {
	GenericShareLinkData = v.GenericShareLinkData,
	GenericShareLinkData_GenericShareLinkLiteralData = v.GenericShareLinkData_GenericShareLinkLiteralData,
	ShareLinkFetchData = v.ShareLinkFetchData,
	ShareLinkFetchData_ShareLinkFetchLiteralData = v.ShareLinkFetchData_ShareLinkFetchLiteralData,
	ShareLinkPayload = v.ShareLinkPayload,
	ExperienceShareLinkPayload = v.ExperienceShareLinkPayload,
	ExperienceShareLinkPayload_ExperienceShareLinkLiteralPayload = v.ExperienceShareLinkPayload_ExperienceShareLinkLiteralPayload,
	EventShareLinkPayload = v.EventShareLinkPayload,
	EventShareLinkPayload_EventShareLinkLiteralPayload = v.EventShareLinkPayload_EventShareLinkLiteralPayload,
	LandingPageShareLinkPayload = v.LandingPageShareLinkPayload,
	LandingPageShareLinkPayload_LandingPageShareLinkLiteralPayload = v.LandingPageShareLinkPayload_LandingPageShareLinkLiteralPayload,
}