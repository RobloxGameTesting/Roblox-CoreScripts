local UserInputService = game:GetService("UserInputService")

local EnterReturnNewline = {}

local function defaultIsKeyDown(keyCode): boolean
	return UserInputService:IsKeyDown(keyCode)
end

function EnterReturnNewline.isPlainReturnHeld(callback)
	local fn = if callback ~= nil then callback else defaultIsKeyDown
	if fn(Enum.KeyCode.LeftShift) or fn(Enum.KeyCode.RightShift) then
		return false
	end
	return fn(Enum.KeyCode.Return) or fn(Enum.KeyCode.KeypadEnter)
end

function EnterReturnNewline.findInsertedNewline(text: string, text2: string, p: number?)
	if #text2 ~= #text + 1 then
		return nil
	end
	local function removingAt(i: number): boolean -- 1 equivalent call inferred from this helper
		return string.sub(text2, i, i) == "\n" and string.sub(text2, 1, i - 1) .. string.sub(text2, i + 1) == text
	end
	if p ~= nil and p > 1 and removingAt(p - 1) then -- inferred equivalent call
		return p - 1
	end
	local pos = 1
	while pos <= #text and string.byte(text, pos) == string.byte(text2, pos) do
		pos += 1
	end
	if string.sub(text2, pos, pos) ~= "\n" then
		return nil
	end
	if string.sub(text2, pos + 1) ~= string.sub(text, pos) then
		return nil
	end
	return pos
end

return EnterReturnNewline