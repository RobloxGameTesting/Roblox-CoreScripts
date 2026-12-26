return function(p)
	if p ~= nil and p.errors ~= nil and p.errors[1] and p.errors[1].fieldData then
		return p.errors[1].fieldData
	end
	return ""
end