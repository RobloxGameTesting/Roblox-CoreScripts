return function(dict, dict2, key): boolean
	if dict and dict2 and key and key ~= "" and dict[key] and dict2[key] and dict[key] == dict2[key] then
		return true
	end
	return false
end