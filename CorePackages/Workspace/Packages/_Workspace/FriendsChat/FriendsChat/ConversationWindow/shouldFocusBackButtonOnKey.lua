local set = {
	[Enum.KeyCode.Up] = true,
	[Enum.KeyCode.DPadUp] = true,
}

local function shouldFocusBackButtonOnKey(key, key2: boolean, kind: string?): boolean
	if not set[key] then
		return false
	end
	if not key2 then
		return false
	end
	return kind == nil or kind == ""
end

return shouldFocusBackButtonOnKey