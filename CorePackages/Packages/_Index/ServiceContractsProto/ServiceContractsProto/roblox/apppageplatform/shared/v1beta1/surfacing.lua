local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local Surfacing = {}
Surfacing.__index = Surfacing

function Surfacing.new(p)
	return setmetatable({
		kind = if p == nil or p.kind == nil then nil else p.kind,
	}, Surfacing)
end

function Surfacing:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.kind ~= nil then
		if self.kind.type == "peek_view" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		elseif self.kind.type == "full_page" then
			local buf = self.kind.value:encode()
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function Surfacing.decode(buf: buffer)
	local surfacing = Surfacing.new()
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
				surfacing.kind = { type = "peek_view", value = v.PeekView.decode(buf2) }
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				surfacing.kind = { type = "full_page", value = v.FullPage.decode(buf2) }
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

	return surfacing
end

function Surfacing:jsonEncode()
	local v2 = {}

	if self.kind ~= nil then
		if self.kind.type == "peek_view" then
			v2.peekView = self.kind.value:jsonEncode()
		elseif self.kind.type == "full_page" then
			v2.fullPage = self.kind.value:jsonEncode()
		end
	end

	return v2
end

function Surfacing.jsonDecode(data)
	local surfacing = Surfacing.new()

	if data.peek_view ~= nil then
		surfacing.kind = { type = "peek_view", value = v.PeekView.jsonDecode(data.peek_view) }
	end

	if data.peekView ~= nil then
		surfacing.kind = { type = "peek_view", value = v.PeekView.jsonDecode(data.peekView) }
	end

	if data.full_page ~= nil then
		surfacing.kind = { type = "full_page", value = v.FullPage.jsonDecode(data.full_page) }
	end

	if data.fullPage ~= nil then
		surfacing.kind = { type = "full_page", value = v.FullPage.jsonDecode(data.fullPage) }
	end

	return surfacing
end

Surfacing.descriptor = {
	name = "Surfacing",
	fullName = "roblox.apppageplatform.shared.v1beta1.Surfacing",
}

v.Surfacing = Surfacing

typeRegistry.default:register(v.Surfacing)

local PeekView = {}
PeekView.__index = PeekView

function PeekView.new(p)
	return setmetatable({
		height_offset = if p == nil or p.height_offset == nil then nil else p.height_offset,
	}, PeekView)
end

function PeekView:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.height_offset ~= nil then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.height_offset)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function PeekView.decode(buf: buffer)
	local peekView = PeekView.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local height_offset
				height_offset, v2 = proto.readVarIntI32(buf, v2)
				peekView.height_offset = height_offset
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

	return peekView
end

function PeekView:jsonEncode()
	local v2 = {}

	if self.height_offset ~= nil then
		v2.heightOffset = self.height_offset
	end

	return v2
end

function PeekView:jsonDecode()
	local peekView = PeekView.new()

	if self.height_offset ~= nil then
		peekView.height_offset = self.height_offset
	end

	if self.heightOffset ~= nil then
		peekView.height_offset = self.heightOffset
	end

	return peekView
end

PeekView.descriptor = {
	name = "PeekView",
	fullName = "roblox.apppageplatform.shared.v1beta1.PeekView",
}

v.PeekView = PeekView

typeRegistry.default:register(v.PeekView)

local FullPage = {}
FullPage.__index = FullPage

function FullPage.new(data)
	return setmetatable({
		content_top_padding = if data == nil or data.content_top_padding == nil then nil else data.content_top_padding,
		cover_bottom_navigation =
			if data == nil or data.cover_bottom_navigation == nil then nil else data.cover_bottom_navigation,
		force_dark_mode = if data == nil or data.force_dark_mode == nil then nil else data.force_dark_mode,
	}, FullPage)
end

function FullPage:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.content_top_padding ~= nil then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, self.content_top_padding)
	end

	if self.cover_bottom_navigation ~= nil then
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, if self.cover_bottom_navigation then 1 else 0)
	end

	if self.force_dark_mode ~= nil then
		source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.varint)
		source, v2 = proto.writeVarInt(source, v2, if self.force_dark_mode then 1 else 0)
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function FullPage.decode(buf: buffer)
	local fullPage = FullPage.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			if tag == 1 then
				local content_top_padding
				content_top_padding, v2 = proto.readVarIntI32(buf, v2)
				fullPage.content_top_padding = content_top_padding
			elseif tag == 2 then
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)
				fullPage.cover_bottom_navigation = varInt ~= 0
			elseif tag == 3 then
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)
				fullPage.force_dark_mode = varInt ~= 0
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

	return fullPage
end

function FullPage:jsonEncode()
	local v2 = {}

	if self.content_top_padding ~= nil then
		v2.contentTopPadding = self.content_top_padding
	end

	if self.cover_bottom_navigation ~= nil then
		v2.coverBottomNavigation = self.cover_bottom_navigation
	end

	if self.force_dark_mode ~= nil then
		v2.forceDarkMode = self.force_dark_mode
	end

	return v2
end

function FullPage:jsonDecode()
	local fullPage = FullPage.new()

	if self.content_top_padding ~= nil then
		fullPage.content_top_padding = self.content_top_padding
	end

	if self.contentTopPadding ~= nil then
		fullPage.content_top_padding = self.contentTopPadding
	end

	if self.cover_bottom_navigation ~= nil then
		fullPage.cover_bottom_navigation = self.cover_bottom_navigation
	end

	if self.coverBottomNavigation ~= nil then
		fullPage.cover_bottom_navigation = self.coverBottomNavigation
	end

	if self.force_dark_mode ~= nil then
		fullPage.force_dark_mode = self.force_dark_mode
	end

	if self.forceDarkMode ~= nil then
		fullPage.force_dark_mode = self.forceDarkMode
	end

	return fullPage
end

FullPage.descriptor = {
	name = "FullPage",
	fullName = "roblox.apppageplatform.shared.v1beta1.FullPage",
}

v.FullPage = FullPage

typeRegistry.default:register(v.FullPage)

return {
	Surfacing = v.Surfacing,
	PeekView = v.PeekView,
	FullPage = v.FullPage,
}