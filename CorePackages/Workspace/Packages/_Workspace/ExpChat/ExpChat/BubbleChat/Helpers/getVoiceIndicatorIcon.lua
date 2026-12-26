return function(callback, kind, p, p2)
	if callback then
		if kind == "Muted" or kind == "LOCAL_MUTED" then
			return callback("Muted", p2)
		elseif kind == "Connecting" then
			return callback("Connecting", p2)
		elseif kind == "Inactive" then
			return callback("Unmuted0", p2)
		elseif kind == "Talking" then
			local v = math.floor(0.5 + 5 * p) * 20
			return callback("Unmuted" .. tostring(v), p2)
		end
		return callback("Error", p2)
	end

	return ""
end