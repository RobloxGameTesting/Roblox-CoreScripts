local set = {}

return function(key: string, callback)
	if set[key] then
		return
	end
	set[key] = true
	callback()
end