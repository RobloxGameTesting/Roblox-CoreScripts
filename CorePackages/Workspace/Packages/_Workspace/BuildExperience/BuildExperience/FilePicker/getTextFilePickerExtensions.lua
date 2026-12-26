local list = { "txt", "md" }

local list2 = { "lua", "luau", "toml", "ts", "tsx", "js", "jsx" }

local function getTextFilePickerExtensions(platform)
	if platform == Enum.Platform.Android then
		return table.clone(list)
	end
	return table.move(list2, 1, #list2, #list + 1, table.clone(list))
end

return getTextFilePickerExtensions