local function isLoggedOutUserId(kind: string?): boolean
	return kind == nil or kind == "" or kind == "-1" or kind == "0"
end

return isLoggedOutUserId