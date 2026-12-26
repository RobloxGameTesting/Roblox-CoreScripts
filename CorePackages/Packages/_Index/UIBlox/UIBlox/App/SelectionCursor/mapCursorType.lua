local parent = script.Parent.Parent.Parent.Parent
local Foundation = require(parent.Foundation)
local CursorType = Foundation.Enums.CursorType

local function mapCursorType(p, flag: boolean?)
	local text = tostring(p)
	local text2 = string.gsub(text, flag and "CursorKind%." or "CursorType%.", "")
	return CursorType[text2]
end

return mapCursorType