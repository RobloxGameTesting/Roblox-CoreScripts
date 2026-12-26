local Types = require(script.Parent.Parent.Types)

return function(dict)
	return function(key, p)
		local entry = dict[key]
		assert(entry, "Invalid eventName used: " .. tostring(key) .. " called")

		return entry, p
	end
end