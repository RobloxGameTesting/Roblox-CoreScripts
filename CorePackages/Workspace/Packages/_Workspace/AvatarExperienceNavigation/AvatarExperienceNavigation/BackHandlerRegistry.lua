local list = {}

local function register(callback)
	table.insert(list, callback)

	return function()
		local index = table.find(list, callback)
		if index then
			table.remove(list, index)
		end
	end
end

local function consume(): boolean
	local item = list[#list]
	if not item then
		return false
	end

	item()
	return true
end

return {
	register = register,
	consume = consume,
}