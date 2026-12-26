local function userIdExists(path: string): boolean
	return path ~= nil and path ~= "" and tonumber(path) > 0
end

return userIdExists