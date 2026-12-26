local function isObjectLike(p): boolean
	return typeof(p) == "table"
end

return { isObjectLike = isObjectLike }