local function combineReactTags(...): string?
	local args = table.pack(...)

	local args2 = {}
	for i = 1, args.n do
		local arg = args[i]
		if arg and arg ~= "" then
			table.insert(args2, arg)
		end
	end

	return if #args2 > 0 then table.concat(args2, " ") else nil
end

return { combineReactTags = combineReactTags }