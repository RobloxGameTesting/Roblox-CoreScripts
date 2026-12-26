local function truncateWithEllipsis(text: string, p: number): string
	local result = utf8.offset(text, p + 1)
	return if result ~= nil and result <= #text then string.sub(text, 1, result - 1) .. "…" else text
end

return truncateWithEllipsis