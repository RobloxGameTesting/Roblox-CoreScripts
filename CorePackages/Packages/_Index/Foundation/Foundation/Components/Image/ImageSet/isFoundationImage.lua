local function isFoundationImage(text: string?): boolean
	return text ~= nil and text ~= "" and text:match("^%w+://.*$") == nil
end

return isFoundationImage