local utf8Range = require(script.Parent.utf8Range)

local function byteIndexAt(text: string, p: number) -- 1 equivalent call inferred from this helper
	if utf8.len(text) == nil then
		return nil
	end
	return utf8.offset(text, p)
end

local function characterIndexAt(text: string, cursorPosition: number) -- 1 equivalent call inferred from this helper
	if cursorPosition < 1 then
		return nil
	end
	local result = utf8.len(string.sub(text, 1, cursorPosition - 1))
	if result == nil then
		return nil
	end
	return result + 1
end

local function readCursor(p)
	return characterIndexAt(p.Text, p.CursorPosition) -- inferred equivalent call
end

local function placeCursor(guiObject, p: number) -- 1 equivalent call inferred from this helper
	local cursorPosition = byteIndexAt(guiObject.Text, p) -- inferred equivalent call
	if cursorPosition ~= nil then
		guiObject.CursorPosition = cursorPosition
	end
end

local function splice(guiObject, p: number, p2: number, p3: string)
	local text, v = utf8Range.splice(guiObject.Text, p, p2, p3)
	if text == nil or v == nil then
		return false, nil
	end
	guiObject.Text = text
	placeCursor(guiObject, v) -- inferred equivalent call
	return true, v
end

return {
	readCursor = readCursor,
	placeCursor = placeCursor,
	splice = splice,
}