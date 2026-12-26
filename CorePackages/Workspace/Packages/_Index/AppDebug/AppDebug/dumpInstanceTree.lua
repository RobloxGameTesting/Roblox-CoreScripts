local function dumpProperty(instance, option: string): string? -- 1 equivalent call inferred from this helper
	local success, result = pcall(function()
		return instance[option]
	end)
	return if success then tostring(result) else nil
end

local function dumpInstance(instance, options)
	local name = instance.Name
	local flag = false
	local options2 = options or {}
	for _, option in options2 do
		local result = dumpProperty(instance, option) -- inferred equivalent call
		if result then
			if flag then
				name ..= ", "
			else
				flag = true
				name ..= "   ("
			end

			name ..= option .. "=" .. result
		end
	end

	if flag then
		name ..= ")"
	end

	return name .. "\n"
end

local function dumpInstanceTree(instance, options, p: string)
	if instance == nil then
		return p .. "[nil Instance]\n"
	elseif instance.Name == nil then
		return p .. "[Invalid Instance]\n"
	end
	local text = p .. dumpInstance(instance, options)

	for _, child in instance:GetChildren() do
		text ..= dumpInstanceTree(child, options, p .. "   ")
	end
	return text
end

return function(instance, options)
	return dumpInstanceTree(instance, options, "")
end