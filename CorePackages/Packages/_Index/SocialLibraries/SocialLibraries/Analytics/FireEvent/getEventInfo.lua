local Types = require(script.Parent.Types)

return function(dict)
	return function(key)
		local entry = dict[key]
		assert(entry, "Invalid eventName used: " .. tostring(key) .. " called")

		return entry
	end
end