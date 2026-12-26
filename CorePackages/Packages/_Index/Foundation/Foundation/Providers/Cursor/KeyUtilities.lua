local Foundation = script:FindFirstAncestor("Foundation")

local ColorNamespace = require(Foundation.Enums.ColorNamespace)
local CursorType = require(Foundation.Enums.CursorType)

local Tokens = require(Foundation.Providers.Style.Tokens)
local Types = require(Foundation.Components.Types)

local function encodeKey(p, udim: UDim?, p2: number?, p3: number?, p4) -- 2 equivalent calls inferred from this helper
	local v = udim or UDim.new(0, 0)
	local thicker = p.Stroke.Thicker
	local v2 = p3 or thicker
	local difference = (p2 or p.Size.Size_150) - v2
	local v3 = p4 or ColorNamespace.Color

	return v.Scale .. " " .. v.Offset .. " " .. difference .. " " .. v2 .. " " .. v3
end

local function decodeKey(text)
	local v = if typeof(text) == "string" then string.split(text, " ") else text
	local scale = tonumber(v[1])
	local number = tonumber(v[2])
	local number2 = tonumber(v[3])
	local number3 = tonumber(v[4])
	local entry = v[5]

	local udim = UDim.new(scale, math.max(0, number + number2))

	return udim, number2, number3, entry
end

local function encodeCursorTypeKey(p, p2) -- 2 equivalent calls inferred from this helper
	return p .. " " .. (p2 or ColorNamespace.Color)
end

local function decodeCursorTypeKey(text)
	local v = if typeof(text) == "string" then string.split(text, " ") else text
	local entry = v[1]
	local entry2 = v[2]
	return entry, entry2
end

local function migrateCursorType(data) -- 1 equivalent call inferred from this helper
	local text = tostring(data)
	local text2 = string.gsub(text, text:find("Kind") and "CursorKind%." or "CursorType%.", "")
	return CursorType[text2]
end

local function mapCursorToKey(data, p)
	if typeof(data) == "table" then
		return encodeKey(p, data.radius, data.offset, data.borderWidth) -- inferred equivalent call
	elseif data == nil then
		return encodeKey(p) -- inferred equivalent call
	elseif typeof(data) == "userdata" then
		return encodeCursorTypeKey(migrateCursorType(data)) -- inferred equivalent call
	end
	return encodeCursorTypeKey(data) -- inferred equivalent call
end

return {
	encodeKey = encodeKey,
	decodeKey = decodeKey,
	encodeCursorTypeKey = encodeCursorTypeKey,
	decodeCursorTypeKey = decodeCursorTypeKey,
	mapCursorToKey = mapCursorToKey,
}